from io import BytesIO
from tempfile import TemporaryDirectory
from unittest.mock import patch

from cloudinary.exceptions import Error as CloudinaryError
from django.contrib.auth import get_user_model
from django.core.files.uploadedfile import SimpleUploadedFile
from django.test import override_settings
from PIL import Image
from rest_framework import status
from rest_framework.test import APITestCase

from .models import (
    Category,
    ChatMessage,
    Item,
    ItemFavorite,
    Notification,
    Post,
    PostComment,
    PostLike,
    Suggestion,
)
from accounts.models import StudentProfile


class ItemApiTests(APITestCase):
    def setUp(self):
        self.category = Category.objects.get(name='Ном')
        user_model = get_user_model()
        self.user = user_model.objects.create_user(
            username='LISTING-OWNER',
            password='test-password',
            first_name='Зарын',
            last_name='Эзэн',
        )
        StudentProfile.objects.create(
            user=self.user,
            student_code='LISTING-OWNER',
            phone_number='99112233',
            course='2-р курс',
            department='Програм хангамж',
        )

    def test_seeded_items_and_categories_are_available(self):
        categories_response = self.client.get('/api/categories/')
        items_response = self.client.get('/api/items/')

        self.assertEqual(categories_response.status_code, status.HTTP_200_OK)
        self.assertEqual(items_response.status_code, status.HTTP_200_OK)
        self.assertGreaterEqual(len(categories_response.data), 6)
        self.assertGreaterEqual(len(items_response.data), 4)

    def test_flutter_listing_fields_can_create_an_item(self):
        self.client.force_authenticate(user=self.user)
        response = self.client.post(
            '/api/items/',
            {
                'title': 'Тест ном',
                'description': 'Сайн хадгалсан',
                'price': '15000',
                'kind': Item.Kind.SELL,
                'owner_name': 'Тест Оюутан',
                'category': self.category.id,
            },
            format='json',
        )

        self.assertEqual(response.status_code, status.HTTP_201_CREATED)
        item = Item.objects.get(pk=response.data['id'])
        self.assertEqual(item.title, 'Тест ном')
        self.assertEqual(item.location, '')
        self.assertEqual(item.phone, '')
        self.assertEqual(item.owner_name, 'Зарын Эзэн')
        self.assertEqual(item.owner, self.user)

    def test_flutter_can_upload_listing_image(self):
        self.client.force_authenticate(user=self.user)
        image_buffer = BytesIO()
        Image.new('RGB', (1, 1), color='white').save(image_buffer, format='PNG')
        image_bytes = image_buffer.getvalue()
        with TemporaryDirectory() as media_root:
            with override_settings(MEDIA_ROOT=media_root):
                response = self.client.post(
                    '/api/items/',
                    {
                        'title': 'Зурагтай зар',
                        'price': '1000',
                        'kind': Item.Kind.SELL,
                        'owner_name': 'Тест Оюутан',
                        'category': self.category.id,
                        'image': SimpleUploadedFile(
                            'listing.png', image_bytes, content_type='image/png'
                        ),
                    },
                    format='multipart',
                )

        self.assertEqual(response.status_code, status.HTTP_201_CREATED, response.data)
        item = Item.objects.get(pk=response.data['id'])
        self.assertTrue(item.image)

    def test_owner_can_upload_listing_image_after_creation(self):
        item = Item.objects.create(
            title='Эхлээд зураггүй хадгалсан зар',
            owner=self.user,
            owner_name='Зарын эзэн',
        )
        self.client.force_authenticate(user=self.user)
        image_buffer = BytesIO()
        Image.new('RGB', (1, 1), color='green').save(
            image_buffer,
            format='PNG',
        )

        with TemporaryDirectory() as media_root:
            with override_settings(MEDIA_ROOT=media_root):
                response = self.client.patch(
                    f'/api/items/{item.pk}/',
                    {
                        'image': SimpleUploadedFile(
                            'listing.png',
                            image_buffer.getvalue(),
                            content_type='image/png',
                        ),
                    },
                    format='multipart',
                )

        self.assertEqual(response.status_code, status.HTTP_200_OK, response.data)
        item.refresh_from_db()
        self.assertTrue(item.image)

    def test_cloudinary_failure_returns_a_clear_listing_image_error(self):
        item = Item.objects.create(
            title='Зураг upload-ын алдааны тест',
            owner=self.user,
            owner_name='Зарын эзэн',
        )
        self.client.force_authenticate(user=self.user)
        image_buffer = BytesIO()
        Image.new('RGB', (1, 1), color='green').save(
            image_buffer,
            format='PNG',
        )

        with patch(
            'items.views.ItemSerializer.save',
            side_effect=CloudinaryError('authentication failed'),
        ):
            response = self.client.patch(
                f'/api/items/{item.pk}/',
                {
                    'image': SimpleUploadedFile(
                        'listing.png',
                        image_buffer.getvalue(),
                        content_type='image/png',
                    ),
                },
                format='multipart',
            )

        self.assertEqual(
            response.status_code,
            status.HTTP_503_SERVICE_UNAVAILABLE,
        )
        self.assertIn('Cloudinary API эрх', response.data['detail'])

    def test_listing_includes_owner_profile_image(self):
        image_buffer = BytesIO()
        Image.new('RGB', (1, 1), color='blue').save(image_buffer, format='PNG')
        item_image = SimpleUploadedFile(
            'profile.png',
            image_buffer.getvalue(),
            content_type='image/png',
        )

        with TemporaryDirectory() as media_root:
            with override_settings(MEDIA_ROOT=media_root):
                self.user.student_profile.image.save(
                    'profile.png',
                    item_image,
                    save=True,
                )
                item = Item.objects.create(
                    title='Зурагтай эзний зар',
                    owner=self.user,
                    owner_name='Зарын эзэн',
                )
                response = self.client.get(f'/api/items/{item.pk}/')

        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertTrue(response.data['owner_image'].endswith(
            '/media/profiles/profile.png'
        ))

    def test_only_listing_owner_can_delete_it(self):
        item = Item.objects.create(
            title='Эзний зар',
            owner=self.user,
            owner_name='Эзэн',
        )
        other_user = get_user_model().objects.create_user(
            username='OTHER-STUDENT',
            password='test-password',
        )
        self.client.force_authenticate(user=other_user)
        forbidden = self.client.delete(f'/api/items/{item.id}/')
        self.assertEqual(forbidden.status_code, status.HTTP_403_FORBIDDEN)

        self.client.force_authenticate(user=self.user)
        deleted = self.client.delete(f'/api/items/{item.id}/')
        self.assertEqual(deleted.status_code, status.HTTP_204_NO_CONTENT)

    def test_listing_favorites_persist_for_the_authenticated_student(self):
        item = Item.objects.create(
            title='Хадгалсан ном',
            owner=self.user,
            owner_name='Эзэн',
        )
        student = get_user_model().objects.create_user(
            username='FAVORITE-STUDENT',
            password='test-password',
        )
        self.client.force_authenticate(user=student)

        saved = self.client.post(f'/api/items/{item.id}/favorite/')
        listed = self.client.get('/api/items/')
        unsaved = self.client.post(f'/api/items/{item.id}/favorite/')

        self.assertEqual(saved.status_code, status.HTTP_200_OK)
        self.assertTrue(saved.data['is_favorite'])
        self.assertTrue(
            next(
                result for result in listed.data
                if result['id'] == item.id
            )['is_favorite']
        )
        self.assertFalse(unsaved.data['is_favorite'])
        self.assertFalse(
            ItemFavorite.objects.filter(item=item, user=student).exists()
        )

    @override_settings(DEBUG=True)
    def test_local_admin_login_page_loads(self):
        response = self.client.get('/admin/login/', HTTP_HOST='127.0.0.1')
        self.assertEqual(response.status_code, status.HTTP_200_OK)


class PostApiTests(APITestCase):
    def setUp(self):
        user_model = get_user_model()
        self.user = user_model.objects.create_user(
            username='STU24001',
            password='test-password',
            first_name='Оюутан',
            last_name='Тест',
        )
        StudentProfile.objects.create(
            user=self.user,
            student_code='STU24001',
            phone_number='99112233',
            course='2-р курс',
            department='Програм хангамж',
        )

    def test_posts_are_publicly_listed_with_author_profile(self):
        self.client.force_authenticate(user=self.user)
        create_response = self.client.post(
            '/api/posts/',
            {'text': 'Хамт бэлдье', 'category': 'Шалгалт'},
            format='json',
        )

        self.assertEqual(
            create_response.status_code,
            status.HTTP_201_CREATED,
            create_response.data,
        )
        post = Post.objects.get(pk=create_response.data['id'])
        self.assertEqual(post.author, self.user)

        self.client.force_authenticate(user=None)
        list_response = self.client.get('/api/posts/')
        self.assertEqual(list_response.status_code, status.HTTP_200_OK)
        self.assertEqual(list_response.data[0]['text'], 'Хамт бэлдье')
        self.assertEqual(list_response.data[0]['author_name'], 'Тест Оюутан')
        self.assertEqual(list_response.data[0]['author_code'], 'STU24001')

    def test_posts_include_author_profile_image(self):
        image_buffer = BytesIO()
        Image.new('RGB', (1, 1), color='blue').save(image_buffer, format='PNG')
        profile_image = SimpleUploadedFile(
            'profile.png',
            image_buffer.getvalue(),
            content_type='image/png',
        )

        with TemporaryDirectory() as media_root:
            with override_settings(MEDIA_ROOT=media_root):
                self.user.student_profile.image.save(
                    'profile.png',
                    profile_image,
                    save=True,
                )
                self.client.force_authenticate(user=self.user)
                response = self.client.post(
                    '/api/posts/',
                    {'text': 'Зурагтай зохиогч', 'category': 'Асуулт'},
                    format='json',
                )

        self.assertEqual(response.status_code, status.HTTP_201_CREATED)
        self.assertTrue(response.data['author_image'].endswith(
            '/media/profiles/profile.png'
        ))

    def test_creating_post_requires_authentication(self):
        response = self.client.post(
            '/api/posts/',
            {'text': 'Нэвтрэхгүй пост', 'category': 'Асуулт'},
            format='json',
        )

        self.assertEqual(response.status_code, status.HTTP_401_UNAUTHORIZED)

    def test_posts_save_uploaded_images(self):
        image_buffer = BytesIO()
        Image.new('RGB', (1, 1), color='blue').save(image_buffer, format='PNG')
        image_bytes = image_buffer.getvalue()
        with TemporaryDirectory() as media_root:
            with override_settings(MEDIA_ROOT=media_root):
                self.client.force_authenticate(user=self.user)
                response = self.client.post(
                    '/api/posts/',
                    {
                        'text': 'Зурагтай нийтлэл',
                        'category': 'Материал',
                        'image': SimpleUploadedFile(
                            'post.png', image_bytes, content_type='image/png'
                        ),
                    },
                    format='multipart',
                )

        self.assertEqual(response.status_code, status.HTTP_201_CREATED)
        post = Post.objects.get(pk=response.data['id'])
        self.assertTrue(post.image)
        self.assertTrue(response.data['image'].endswith(post.image.name))

    def test_authenticated_users_can_exchange_persistent_messages(self):
        recipient = get_user_model().objects.create_user(
            username='STU24002',
            password='test-password',
            first_name='Нөгөө',
            last_name='Оюутан',
        )
        StudentProfile.objects.create(
            user=recipient,
            student_code='STU24002',
            phone_number='99114455',
            course='3-р курс',
            department='Мэдээллийн систем',
        )
        self.client.force_authenticate(user=self.user)
        response = self.client.post(
            '/api/messages/',
            {
                'recipient_code': 'STU24002',
                'text': 'Сайн уу',
            },
            format='json',
        )

        self.assertEqual(response.status_code, status.HTTP_201_CREATED)
        self.assertEqual(response.data['sender_code'], 'STU24001')
        self.assertEqual(response.data['recipient_code'], 'STU24002')
        self.assertEqual(
            ChatMessage.objects.get(pk=response.data['id']).text,
            'Сайн уу',
        )
        self.assertTrue(
            Notification.objects.filter(
                recipient=recipient,
                actor=self.user,
                kind=Notification.Kind.MESSAGE,
            ).exists()
        )
        self.assertEqual(
            self.client.get('/api/messages/?with=STU24002').data[0]['text'],
            'Сайн уу',
        )
        self.assertEqual(
            self.client.get('/api/messages/conversations/').data[0][
                'student_code'
            ],
            'STU24002',
        )

        newer = self.client.post(
            '/api/messages/',
            {
                'recipient_code': 'STU24002',
                'text': 'Дараагийн мессеж',
            },
            format='json',
        )
        first_message = ChatMessage.objects.get(pk=response.data['id'])
        ChatMessage.objects.filter(
            pk__in=[response.data['id'], newer.data['id']]
        ).update(created_at=first_message.created_at)
        conversation = self.client.get('/api/messages/conversations/')
        self.assertEqual(
            conversation.data[0]['last_message'],
            'Дараагийн мессеж',
        )

        self.client.force_authenticate(user=recipient)
        incoming = self.client.get('/api/messages/?with=STU24001')
        self.assertEqual(incoming.status_code, status.HTTP_200_OK)
        self.assertEqual(incoming.data[0]['text'], 'Сайн уу')

    def test_post_likes_and_comments_notify_the_author(self):
        self.client.force_authenticate(user=self.user)
        created_post = self.client.post(
            '/api/posts/',
            {'text': 'Бэлтгэлийн пост', 'category': 'Шалгалт'},
            format='json',
        )
        post = Post.objects.get(pk=created_post.data['id'])
        other = get_user_model().objects.create_user(
            username='STU24002',
            password='test-password',
            first_name='Нөгөө',
            last_name='Оюутан',
        )
        self.client.force_authenticate(user=other)

        liked = self.client.post(f'/api/posts/{post.id}/like/', {}, format='json')
        unliked = self.client.post(
            f'/api/posts/{post.id}/like/',
            {},
            format='json',
        )
        reliked = self.client.post(
            f'/api/posts/{post.id}/like/',
            {},
            format='json',
        )
        commented = self.client.post(
            f'/api/posts/{post.id}/comments/',
            {'text': 'Сайн байна'},
            format='json',
        )

        self.assertEqual(liked.status_code, status.HTTP_200_OK)
        self.assertTrue(liked.data['liked'])
        self.assertFalse(unliked.data['liked'])
        self.assertTrue(reliked.data['liked'])
        self.assertEqual(commented.status_code, status.HTTP_201_CREATED)
        self.assertEqual(PostLike.objects.filter(post=post, user=other).count(), 1)
        self.assertEqual(
            PostComment.objects.get(pk=commented.data['id']).text,
            'Сайн байна',
        )
        reloaded_posts = self.client.get('/api/posts/')
        reloaded_post = next(
            result for result in reloaded_posts.data
            if result['id'] == post.id
        )
        self.assertEqual(reloaded_post['like_count'], 1)
        self.assertTrue(reloaded_post['liked_by_me'])
        self.assertEqual(reloaded_post['comments'][0]['text'], 'Сайн байна')
        self.assertEqual(
            Notification.objects.filter(recipient=self.user).count(),
            2,
        )

        notifications = self.client.get('/api/notifications/')
        self.assertEqual(notifications.status_code, status.HTTP_200_OK)
        self.assertEqual(notifications.data, [])

        self.client.force_authenticate(user=self.user)
        notifications = self.client.get('/api/notifications/')
        self.assertEqual(len(notifications.data), 2)
        self.assertTrue(all(notice['is_read'] is False
                            for notice in notifications.data))
        self.assertIn('actor_image', notifications.data[0])
        self.assertIn('post_image', notifications.data[0])
        marked = self.client.post('/api/notifications/mark_read/')
        self.assertEqual(marked.status_code, status.HTTP_204_NO_CONTENT)
        self.assertEqual(
            self.client.get('/api/notifications/').data[0]['is_read'],
            True,
        )

    def test_liking_own_post_does_not_notify_self(self):
        self.client.force_authenticate(user=self.user)
        created_post = self.client.post(
            '/api/posts/',
            {'text': 'Өөрийн пост', 'category': 'Асуулт'},
            format='json',
        )

        response = self.client.post(
            f"/api/posts/{created_post.data['id']}/like/",
            {},
            format='json',
        )

        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertFalse(Notification.objects.exists())


class SuggestionApiTests(APITestCase):
    def setUp(self):
        self.user = get_user_model().objects.create_user(
            username='STU24003',
            password='test-password',
        )

    def test_authenticated_suggestion_is_saved_and_publicly_listed(self):
        self.client.force_authenticate(user=self.user)
        create_response = self.client.post(
            '/api/suggestions/',
            {'text': 'Лабораторийн цагаа нэмэгдүүлнэ үү.'},
            format='json',
        )

        self.assertEqual(
            create_response.status_code,
            status.HTTP_201_CREATED,
            create_response.data,
        )
        suggestion = Suggestion.objects.get(pk=create_response.data['id'])
        self.assertEqual(suggestion.text, 'Лабораторийн цагаа нэмэгдүүлнэ үү.')
        self.assertFalse(hasattr(suggestion, 'author'))

        self.client.force_authenticate(user=None)
        list_response = self.client.get('/api/suggestions/')
        self.assertEqual(list_response.status_code, status.HTTP_200_OK)
        self.assertEqual(
            list_response.data[0]['text'],
            'Лабораторийн цагаа нэмэгдүүлнэ үү.',
        )

    def test_creating_suggestion_requires_authentication(self):
        response = self.client.post(
            '/api/suggestions/',
            {'text': 'Нэвтрэхгүй санал'},
            format='json',
        )

        self.assertEqual(response.status_code, status.HTTP_401_UNAUTHORIZED)
