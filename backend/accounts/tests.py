import hashlib
from io import BytesIO
import smtplib
from tempfile import TemporaryDirectory
from unittest.mock import MagicMock, patch

from cloudinary.exceptions import Error as CloudinaryError
from django.contrib.auth import get_user_model
from django.core.cache import cache
from django.core.files.uploadedfile import SimpleUploadedFile
from django.test import override_settings
from django.utils import timezone
from rest_framework import status
from rest_framework.test import APITestCase
from PIL import Image

from .models import (
    EmailVerification,
    PasswordReset,
    StudentProfile,
    TuitionBalance,
)
from .school_info import answer_school_question


@override_settings(EMAIL_BACKEND='django.core.mail.backends.locmem.EmailBackend')
class StudentAuthApiTests(APITestCase):
    def setUp(self):
        cache.clear()
        self.register_url = '/api/auth/register/'
        self.login_url = '/api/auth/login/'
        self.me_url = '/api/auth/me/'
        self.password_reset_request_url = '/api/auth/password-reset/request/'
        self.password_reset_confirm_url = '/api/auth/password-reset/confirm/'
        self.registration_data = {
            'last_name': 'Бат',
            'first_name': 'Оюутан',
            'student_code': 'IS24D001',
            'phone_number': '99112233',
            'course': '2-р курс',
            'department': 'Програм хангамж',
            'email': 'student@example.com',
            'password': 'SafeCampus!2401',
            'confirm_password': 'SafeCampus!2401',
        }

    def create_active_user(self):
        user = get_user_model().objects.create_user(
            username='IS24D001',
            email='student@example.com',
            password='SafeCampus!2401',
            is_active=True,
        )
        StudentProfile.objects.create(
            user=user,
            student_code='IS24D001',
            phone_number='99112233',
        )
        return user

    @patch('accounts.views.send_mail')
    @patch('accounts.views.secrets.randbelow', return_value=123456)
    def test_password_reset_request_emails_hashed_expiring_code(
        self,
        random_code,
        send_mail_mock,
    ):
        self.create_active_user()

        response = self.client.post(
            self.password_reset_request_url,
            {'email': 'STUDENT@EXAMPLE.COM'},
            format='json',
        )

        self.assertEqual(response.status_code, status.HTTP_200_OK)
        reset = PasswordReset.objects.get(user__username='IS24D001')
        self.assertEqual(
            reset.code_hash,
            hashlib.sha256(b'123456').hexdigest(),
        )
        self.assertGreater(reset.expires_at, timezone.now())
        self.assertIn('123456', send_mail_mock.call_args.kwargs['message'])
        self.assertEqual(
            send_mail_mock.call_args.kwargs['recipient_list'],
            ['student@example.com'],
        )

    @patch('accounts.views.send_mail')
    @patch('accounts.views.secrets.randbelow', return_value=654321)
    def test_password_reset_confirm_changes_password_and_consumes_code(
        self,
        random_code,
        send_mail_mock,
    ):
        user = self.create_active_user()
        self.client.post(
            self.password_reset_request_url,
            {'email': user.email},
            format='json',
        )

        response = self.client.post(
            self.password_reset_confirm_url,
            {
                'email': user.email,
                'code': '654321',
                'new_password': 'NewSafe!2402',
                'confirm_password': 'NewSafe!2402',
            },
            format='json',
        )

        self.assertEqual(response.status_code, status.HTTP_200_OK)
        user.refresh_from_db()
        self.assertTrue(user.check_password('NewSafe!2402'))
        self.assertFalse(PasswordReset.objects.filter(user=user).exists())

    @patch('accounts.views.send_mail')
    @patch('accounts.views.secrets.randbelow', return_value=123456)
    def test_password_reset_rejects_wrong_code_after_five_attempts(
        self,
        random_code,
        send_mail_mock,
    ):
        user = self.create_active_user()
        self.client.post(
            self.password_reset_request_url,
            {'email': user.email},
            format='json',
        )

        for attempt in range(5):
            with self.subTest(attempt=attempt + 1):
                response = self.client.post(
                    self.password_reset_confirm_url,
                    {
                        'email': user.email,
                        'code': '000000',
                        'new_password': 'NewSafe!2402',
                        'confirm_password': 'NewSafe!2402',
                    },
                    format='json',
                )
                self.assertEqual(
                    response.status_code,
                    status.HTTP_400_BAD_REQUEST,
                )

        locked_response = self.client.post(
            self.password_reset_confirm_url,
            {
                'email': user.email,
                'code': '123456',
                'new_password': 'NewSafe!2402',
                'confirm_password': 'NewSafe!2402',
            },
            format='json',
        )
        self.assertEqual(
            locked_response.status_code,
            status.HTTP_429_TOO_MANY_REQUESTS,
        )

    def test_password_reset_request_does_not_reveal_unknown_emails(self):
        response = self.client.post(
            self.password_reset_request_url,
            {'email': 'unknown@example.com'},
            format='json',
        )

        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertIn('detail', response.data)
        self.assertFalse(PasswordReset.objects.exists())

    def activate_registered_user(self, student_code):
        user = get_user_model().objects.get(username=student_code)
        user.is_active = True
        user.save(update_fields=['is_active'])
        EmailVerification.objects.filter(user=user).delete()

    def test_registration_creates_django_user_and_student_profile(self):
        response = self.client.post(
            self.register_url,
            self.registration_data,
            format='json',
        )

        self.assertEqual(response.status_code, status.HTTP_201_CREATED)
        self.assertEqual(response.data['student_code'], 'IS24D001')
        self.assertEqual(response.data['course'], '2-р курс')
        profile = StudentProfile.objects.get(student_code='IS24D001')
        self.assertEqual(profile.user.username, 'IS24D001')
        self.assertTrue(profile.user.check_password('SafeCampus!2401'))

    def test_duplicate_student_code_is_rejected(self):
        self.client.post(
            self.register_url,
            self.registration_data,
            format='json',
        )
        duplicate = {
            **self.registration_data,
            'email': 'another@example.com',
            'student_code': 'is24d001',
        }

        response = self.client.post(
            self.register_url,
            duplicate,
            format='json',
        )

        self.assertEqual(response.status_code, status.HTTP_400_BAD_REQUEST)
        self.assertIn('student_code', response.data)

    @patch('accounts.views.send_mail')
    @patch('accounts.views.secrets.randbelow', return_value=123456)
    def test_email_verification_activates_user(
        self,
        randbelow,
        send_mail,
    ):
        registration = self.client.post(
            self.register_url,
            self.registration_data,
            format='json',
        )
        self.assertEqual(registration.status_code, status.HTTP_201_CREATED)
        user = get_user_model().objects.get(username='IS24D001')
        self.assertFalse(user.is_active)

        verification = self.client.post(
            '/api/auth/verify-email/',
            {'email': 'STUDENT@EXAMPLE.COM', 'code': '123456'},
            format='json',
        )

        self.assertEqual(verification.status_code, status.HTTP_200_OK)
        user.refresh_from_db()
        self.assertTrue(user.is_active)
        self.assertFalse(EmailVerification.objects.filter(user=user).exists())
        send_mail.assert_called_once()

    @patch('accounts.views.send_mail')
    def test_unverified_user_cannot_login(self, send_mail):
        self.client.post(
            self.register_url,
            self.registration_data,
            format='json',
        )
        response = self.client.post(
            self.login_url,
            {
                'username': 'IS24D001',
                'password': self.registration_data['password'],
            },
            format='json',
        )
        self.assertEqual(response.status_code, status.HTTP_401_UNAUTHORIZED)

    @patch(
        'accounts.views.send_mail',
        side_effect=smtplib.SMTPAuthenticationError(535, b'auth failed'),
    )
    def test_failed_email_delivery_keeps_pending_account_for_resend(
        self,
        send_mail,
    ):
        response = self.client.post(
            self.register_url,
            self.registration_data,
            format='json',
        )

        self.assertEqual(
            response.status_code,
            status.HTTP_503_SERVICE_UNAVAILABLE,
        )
        user = get_user_model().objects.get(username='IS24D001')
        self.assertFalse(user.is_active)
        self.assertTrue(
            EmailVerification.objects.filter(user=user).exists(),
        )

        with patch('accounts.views.send_mail') as retry_mail:
            retry = self.client.post(
                self.register_url,
                self.registration_data,
                format='json',
            )
        self.assertEqual(retry.status_code, status.HTTP_200_OK)
        retry_mail.assert_called_once()

        with patch('accounts.views.send_mail') as resend_mail:
            resend = self.client.post(
                '/api/auth/resend-verification/',
                {'email': user.email},
                format='json',
            )

        self.assertEqual(resend.status_code, status.HTTP_200_OK)
        resend_mail.assert_called_once()

    @patch(
        'accounts.views.send_mail',
        side_effect=smtplib.SMTPAuthenticationError(535, b'auth failed'),
    )
    def test_failed_resend_returns_clean_service_unavailable(
        self,
        send_mail,
    ):
        self.client.post(
            self.register_url,
            self.registration_data,
            format='json',
        )
        self.activate_registered_user('IS24D001')
        user = get_user_model().objects.get(username='IS24D001')
        user.is_active = False
        user.save(update_fields=['is_active'])

        with patch(
            'accounts.views.send_mail',
            side_effect=smtplib.SMTPAuthenticationError(
                535,
                b'auth failed',
            ),
        ):
            response = self.client.post(
                '/api/auth/resend-verification/',
                {'email': user.email},
                format='json',
            )

        self.assertEqual(
            response.status_code,
            status.HTTP_503_SERVICE_UNAVAILABLE,
        )
        self.assertIn('detail', response.data)

    def test_duplicate_email_is_rejected_case_insensitively(self):
        self.client.post(
            self.register_url,
            self.registration_data,
            format='json',
        )
        duplicate = {
            **self.registration_data,
            'student_code': 'IS24D099',
            'email': 'STUDENT@EXAMPLE.COM',
        }

        response = self.client.post(
            self.register_url,
            duplicate,
            format='json',
        )

        self.assertEqual(response.status_code, status.HTTP_400_BAD_REQUEST)
        self.assertIn('email', response.data)

    def test_student_code_and_email_are_normalized_on_registration(self):
        registration = {
            **self.registration_data,
            'student_code': 'is24d010',
            'email': '  MixedCase@Example.COM  ',
        }

        response = self.client.post(
            self.register_url,
            registration,
            format='json',
        )

        self.assertEqual(response.status_code, status.HTTP_201_CREATED)
        profile = StudentProfile.objects.get(student_code='IS24D010')
        self.assertEqual(profile.user.email, 'mixedcase@example.com')
        self.assertEqual(profile.user.username, 'IS24D010')

    def test_registration_requires_student_code_mask(self):
        registration = {
            **self.registration_data,
            'student_code': 'STU24001',
        }

        response = self.client.post(
            self.register_url,
            registration,
            format='json',
        )

        self.assertEqual(response.status_code, status.HTTP_400_BAD_REQUEST)
        self.assertIn('student_code', response.data)

    def test_registration_requires_exactly_eight_phone_digits(self):
        for phone in ('9911223', '9911223A', '991122330'):
            with self.subTest(phone=phone):
                registration = {
                    **self.registration_data,
                    'student_code': f'IS24D{phone[-3:]}' if phone[-3:].isdigit() else 'IS24D002',
                    'phone_number': phone,
                }
                response = self.client.post(
                    self.register_url,
                    registration,
                    format='json',
                )
                self.assertEqual(
                    response.status_code,
                    status.HTTP_400_BAD_REQUEST,
                )
                self.assertIn('phone_number', response.data)

    def test_registration_rejects_short_password(self):
        registration = {
            **self.registration_data,
            'password': 'Aa1sho',
            'confirm_password': 'Aa1sho',
        }

        response = self.client.post(
            self.register_url,
            registration,
            format='json',
        )

        self.assertEqual(response.status_code, status.HTTP_400_BAD_REQUEST)
        self.assertIn('password', response.data)

    def test_registration_requires_mixed_case_and_a_digit(self):
        registration = {
            **self.registration_data,
            'password': 'alllowercase1',
            'confirm_password': 'alllowercase1',
        }

        response = self.client.post(
            self.register_url,
            registration,
            format='json',
        )

        self.assertEqual(response.status_code, status.HTTP_400_BAD_REQUEST)
        self.assertIn('password', response.data)

    def test_registration_requires_matching_confirmation(self):
        registration = {
            **self.registration_data,
            'confirm_password': 'DifferentPass123',
        }

        response = self.client.post(
            self.register_url,
            registration,
            format='json',
        )

        self.assertEqual(response.status_code, status.HTTP_400_BAD_REQUEST)
        self.assertIn('confirm_password', response.data)

    def test_registration_requires_confirmation(self):
        registration = {
            key: value
            for key, value in self.registration_data.items()
            if key != 'confirm_password'
        }

        response = self.client.post(
            self.register_url,
            registration,
            format='json',
        )

        self.assertEqual(response.status_code, status.HTTP_400_BAD_REQUEST)
        self.assertIn('confirm_password', response.data)

    def test_student_code_login_returns_tokens_and_me_profile(self):
        self.client.post(
            self.register_url,
            self.registration_data,
            format='json',
        )
        self.activate_registered_user('IS24D001')
        response = self.client.post(
            self.login_url,
            {
                'username': 'is24d001',
                'password': self.registration_data['password'],
            },
            format='json',
        )

        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertIn('access', response.data)
        self.assertIn('refresh', response.data)
        profile_response = self.client.get(
            self.me_url,
            HTTP_AUTHORIZATION=f"Bearer {response.data['access']}",
        )
        self.assertEqual(profile_response.status_code, status.HTTP_200_OK)
        self.assertEqual(profile_response.data['student_code'], 'IS24D001')
        self.assertEqual(profile_response.data['department'], 'Програм хангамж')

    def test_invalid_login_is_rejected(self):
        response = self.client.post(
            self.login_url,
            {'username': 'IS24D001', 'password': 'wrong-password'},
            format='json',
        )

        self.assertEqual(response.status_code, status.HTTP_401_UNAUTHORIZED)

    def test_student_can_only_read_their_own_tuition_balances(self):
        user_model = get_user_model()
        student = user_model.objects.create_user(
            username='STU24002',
            password='SafeCampus!2402',
        )
        profile = StudentProfile.objects.create(
            user=student,
            student_code='STU24002',
            phone_number='99112244',
        )
        other = user_model.objects.create_user(
            username='STU24003',
            password='SafeCampus!2403',
        )
        other_profile = StudentProfile.objects.create(
            user=other,
            student_code='STU24003',
            phone_number='99112255',
        )
        own_balance = TuitionBalance.objects.create(
            profile=profile,
            academic_year='2026-2027',
            semester=TuitionBalance.Semester.FIRST,
            total_amount='2500000',
            paid_amount='1000000',
            due_date='2026-09-01',
        )
        TuitionBalance.objects.create(
            profile=other_profile,
            academic_year='2026-2027',
            semester=TuitionBalance.Semester.FIRST,
            total_amount='3000000',
            paid_amount='0',
        )

        self.client.force_authenticate(user=student)
        response = self.client.get('/api/auth/payments/me/')

        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertEqual(len(response.data), 1)
        self.assertEqual(response.data[0]['id'], own_balance.id)
        self.assertEqual(response.data[0]['remaining_amount'], '1500000.00')

    def test_tuition_balances_require_authentication(self):
        response = self.client.get('/api/auth/payments/me/')

        self.assertEqual(response.status_code, status.HTTP_401_UNAUTHORIZED)

    def test_student_without_a_profile_cannot_read_tuition_balances(self):
        user = get_user_model().objects.create_user(
            username='staff-without-profile',
            password='SafeCampus!2404',
        )
        self.client.force_authenticate(user=user)

        response = self.client.get('/api/auth/payments/me/')

        self.assertEqual(response.status_code, status.HTTP_403_FORBIDDEN)

    @patch('accounts.views.answer_school_question')
    def test_school_info_uses_official_site_answer(self, answer_school_question):
        answer_school_question.return_value = {
            'answer': 'Албан ёсны мэдээлэл.',
            'source_url': 'https://mandakh.edu.mn/usuult-hariult',
            'source_title': 'Элсэгчдэд зориулсан асуулт, хариулт',
        }

        response = self.client.get(
            '/api/auth/school-info/',
            {'q': 'Сургалтын төлбөр хэд вэ?'},
        )

        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertEqual(response.data['answer'], 'Албан ёсны мэдээлэл.')
        self.assertTrue(response.data['source_url'].startswith('https://mandakh.edu.mn/'))
        answer_school_question.assert_called_once_with('Сургалтын төлбөр хэд вэ?')

    def test_school_info_requires_a_short_question(self):
        response = self.client.get('/api/auth/school-info/')

        self.assertEqual(response.status_code, status.HTTP_400_BAD_REQUEST)

    @patch('accounts.school_info.urlopen')
    def test_school_info_extracts_an_answer_from_official_html(self, urlopen):
        response = MagicMock()
        response.geturl.return_value = 'https://mandakh.edu.mn/usuult-hariult'
        response.headers.get_content_type.return_value = 'text/html'
        response.headers.get_content_charset.return_value = 'utf-8'
        response.read.return_value = (
            '<html><body><nav>Navigation only</nav>'
            '<p><strong>Сургалтын төлбөр хэд вэ?</strong></p>'
            '<p>Төлбөр хөтөлбөр бүрээр өөр байна.</p>'
            '</body></html>'
        ).encode()
        response.__enter__.return_value = response
        urlopen.return_value = response
        cache.delete('mandakh-school-page:/usuult-hariult')

        result = answer_school_question('Сургалтын төлбөр хэд вэ?')

        self.assertIn('Төлбөр хөтөлбөр бүрээр өөр байна.', result['answer'])
        self.assertNotIn('<html>', result['answer'])
        self.assertEqual(
            result['source_url'],
            'https://mandakh.edu.mn/usuult-hariult',
        )
        cache.delete('mandakh-school-page:/usuult-hariult')

    @patch('accounts.school_info.urlopen')
    def test_school_contact_answer_includes_the_matching_phone(self, urlopen):
        response = MagicMock()
        response.geturl.return_value = 'https://mandakh.edu.mn/holboo-barih'
        response.headers.get_content_type.return_value = 'text/html'
        response.headers.get_content_charset.return_value = 'utf-8'
        response.read.return_value = (
            '<html><body><h3>Сургалтын алба</h3>'
            '<p>Утас:</p><p>(+976) 7018-5949</p></body></html>'
        ).encode()
        response.__enter__.return_value = response
        urlopen.return_value = response
        cache.delete('mandakh-school-page:/holboo-barih')

        result = answer_school_question('Сургалтын албаны утас хэд вэ?')

        self.assertIn('7018-5949', result['answer'])
        self.assertEqual(
            result['source_url'],
            'https://mandakh.edu.mn/holboo-barih',
        )
        cache.delete('mandakh-school-page:/holboo-barih')

    def test_authenticated_student_can_save_profile_image(self):
        registration = self.client.post(
            self.register_url,
            self.registration_data,
            format='json',
        )
        user = get_user_model().objects.get(username='IS24D001')
        image_buffer = BytesIO()
        Image.new('RGB', (1, 1), color='red').save(image_buffer, format='PNG')

        with TemporaryDirectory() as media_root:
            with override_settings(MEDIA_ROOT=media_root):
                self.client.force_authenticate(user=user)
                response = self.client.patch(
                    self.me_url,
                    {
                        'image': SimpleUploadedFile(
                            'profile.png',
                            image_buffer.getvalue(),
                            content_type='image/png',
                        ),
                    },
                    format='multipart',
                )

        self.assertEqual(registration.status_code, status.HTTP_201_CREATED)
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertTrue(StudentProfile.objects.get(user=user).image)
        self.assertIn('/media/profiles/', response.data['image'])

    def test_cloudinary_failure_returns_a_clear_profile_image_error(self):
        user = self.create_active_user()
        image_buffer = BytesIO()
        Image.new('RGB', (1, 1), color='red').save(image_buffer, format='PNG')
        self.client.force_authenticate(user=user)

        with patch.dict(
            'os.environ',
            {'CLOUDINARY_URL': 'cloudinary://test-key:test-secret@test-cloud'},
        ):
            with patch(
                'accounts.views.StudentProfile.save',
                side_effect=CloudinaryError(
                    'invalid test-secret for test-key',
                ),
            ):
                response = self.client.patch(
                    self.me_url,
                    {
                        'image': SimpleUploadedFile(
                            'profile.png',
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
        self.assertIn('[hidden]', response.data['detail'])
        self.assertNotIn('test-secret', response.data['detail'])
        self.assertNotIn('test-key', response.data['detail'])

    def test_authenticated_student_can_update_profile_details(self):
        self.client.post(
            self.register_url,
            self.registration_data,
            format='json',
        )
        user = get_user_model().objects.get(username='IS24D001')
        self.client.force_authenticate(user=user)

        response = self.client.patch(
            self.me_url,
            {
                'first_name': 'Оюутан',
                'last_name': 'Шинэ',
                'course': '3-р курс',
                'department': 'Санхүү, банк',
                'bio': 'Шинэ мэдээлэл',
            },
            format='json',
        )

        self.assertEqual(response.status_code, status.HTTP_200_OK)
        user.refresh_from_db()
        profile = StudentProfile.objects.get(user=user)
        self.assertEqual(user.first_name, 'Оюутан')
        self.assertEqual(user.last_name, 'Шинэ')
        self.assertEqual(profile.course, '3-р курс')
        self.assertEqual(profile.department, 'Санхүү, банк')
        self.assertEqual(profile.bio, 'Шинэ мэдээлэл')
        self.assertEqual(response.data['bio'], 'Шинэ мэдээлэл')

    def test_presence_heartbeat_returns_active_student_codes(self):
        self.client.post(
            self.register_url,
            self.registration_data,
            format='json',
        )
        user = get_user_model().objects.get(username='IS24D001')
        self.client.force_authenticate(user=user)

        response = self.client.post('/api/auth/presence/', {}, format='json')

        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertIn('IS24D001', response.data['online_codes'])
        self.assertIsNotNone(StudentProfile.objects.get(user=user).last_seen)

    def test_authenticated_student_can_find_newly_registered_students(self):
        self.client.post(
            self.register_url,
            self.registration_data,
            format='json',
        )
        self.activate_registered_user('IS24D001')
        new_student_data = {
            **self.registration_data,
            'last_name': 'Blue',
            'first_name': 'Sky',
            'student_code': 'IS24D002',
            'email': 'sky@example.com',
        }
        self.client.post(
            self.register_url,
            new_student_data,
            format='json',
        )
        self.activate_registered_user('IS24D002')
        current_user = get_user_model().objects.get(username='IS24D001')
        self.client.force_authenticate(user=current_user)

        response = self.client.get('/api/auth/students/?search=Sky%20Blue')

        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertEqual(len(response.data), 1)
        self.assertEqual(response.data[0]['student_code'], 'IS24D002')
        self.assertEqual(response.data[0]['name'], 'Blue Sky')
        self.assertIn('is_online', response.data[0])
        self.assertNotIn('email', response.data[0])
        self.assertNotIn('phone_number', response.data[0])
