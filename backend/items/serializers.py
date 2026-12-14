
from rest_framework import serializers
from django.contrib.auth import get_user_model
from accounts.models import StudentProfile

from .models import (
    ChatMessage,
    Item,
    Category,
    Notification,
    Post,
    PostComment,
    Suggestion,
)

User = get_user_model()


class CategorySerializer(serializers.ModelSerializer):
    class Meta:
        model = Category
        fields = '__all__'
        extra_kwargs = {
            'name': {'label': 'Ангиллын нэр'}
        }


class ItemSerializer(serializers.ModelSerializer):
    category_name = serializers.CharField(
        source='category.name',
        read_only=True,
        label='Ангилал'
    )
    owner_code = serializers.SerializerMethodField()
    owner_department = serializers.SerializerMethodField()
    owner_course = serializers.SerializerMethodField()
    owner_image = serializers.SerializerMethodField()
    is_favorite = serializers.SerializerMethodField()

    class Meta:
        model = Item
        fields = '__all__'
        extra_kwargs = {
            'title': {'label': 'Зарын гарчиг'},
            'description': {'label': 'Дэлгэрэнгүй тайлбар'},
            'price': {'label': 'Үнэ'},
            'location': {'label': 'Байршил'},
            'phone': {'label': 'Утасны дугаар'},
            'image': {'label': 'Зарын зураг'},
            'category': {'label': 'Ангилал'}
        }
        read_only_fields = ('owner',)

    def _owner_profile(self, item):
        if item.owner is None:
            return None
        try:
            return item.owner.student_profile
        except StudentProfile.DoesNotExist:
            return None

    def get_owner_code(self, item):
        if item.owner is None:
            return None
        profile = self._owner_profile(item)
        return profile.student_code if profile else item.owner.username

    def get_owner_department(self, item):
        profile = self._owner_profile(item)
        return profile.department if profile else ''

    def get_owner_course(self, item):
        profile = self._owner_profile(item)
        return profile.course if profile else ''

    def get_owner_image(self, item):
        profile = self._owner_profile(item)
        if profile is None or not profile.image:
            return None
        image_url = profile.image.url
        request = self.context.get('request')
        return request.build_absolute_uri(image_url) if request else image_url

    def get_is_favorite(self, item):
        request = self.context.get('request')
        if request is None or not request.user.is_authenticated:
            return False
        favorites = getattr(item, 'request_user_favorites', None)
        if favorites is not None:
            return bool(favorites)
        return item.favorites.filter(user=request.user).exists()


class PostCommentSerializer(serializers.ModelSerializer):
    author_name = serializers.SerializerMethodField()
    author_code = serializers.CharField(source='author.username', read_only=True)

    class Meta:
        model = PostComment
        fields = ('id', 'author_name', 'author_code', 'text', 'created_at')
        read_only_fields = ('id', 'author_name', 'author_code', 'created_at')

    def get_author_name(self, comment):
        user = comment.author
        return f'{user.last_name} {user.first_name}'.strip() or user.username


class PostSerializer(serializers.ModelSerializer):
    author_name = serializers.SerializerMethodField()
    author_code = serializers.SerializerMethodField()
    author_image = serializers.SerializerMethodField()
    department = serializers.SerializerMethodField()
    course = serializers.SerializerMethodField()
    like_count = serializers.SerializerMethodField()
    liked_by_me = serializers.SerializerMethodField()
    comments = PostCommentSerializer(many=True, read_only=True)

    class Meta:
        model = Post
        fields = (
            'id',
            'text',
            'category',
            'image',
            'author_name',
            'author_code',
            'author_image',
            'department',
            'course',
            'created_at',
            'like_count',
            'liked_by_me',
            'comments',
        )
        read_only_fields = (
            'id',
            'author_name',
            'author_code',
            'author_image',
            'department',
            'course',
            'created_at',
        )

    def _student_profile(self, post):
        try:
            return post.author.student_profile
        except StudentProfile.DoesNotExist:
            return None

    def get_author_name(self, post):
        full_name = f'{post.author.last_name} {post.author.first_name}'.strip()
        return full_name or post.author.username

    def get_author_code(self, post):
        profile = self._student_profile(post)
        return (profile.student_code or post.author.username) if profile else post.author.username

    def get_author_image(self, post):
        profile = self._student_profile(post)
        if profile is None or not profile.image:
            return None
        image_url = profile.image.url
        request = self.context.get('request')
        return request.build_absolute_uri(image_url) if request else image_url

    def get_department(self, post):
        profile = self._student_profile(post)
        return profile.department if profile else ''

    def get_course(self, post):
        profile = self._student_profile(post)
        return profile.course if profile else ''

    def get_liked_by_me(self, post):
        request = self.context.get('request')
        return (
            request is not None
            and request.user.is_authenticated
            and post.likes.filter(user=request.user).exists()
        )

    def get_like_count(self, post):
        return post.likes.count()

    def create(self, validated_data):
        return Post.objects.create(
            author=self.context['request'].user,
            **validated_data,
        )


class SuggestionSerializer(serializers.ModelSerializer):
    class Meta:
        model = Suggestion
        fields = ('id', 'text', 'created_at')
        read_only_fields = ('id', 'created_at')


class ChatMessageSerializer(serializers.ModelSerializer):
    sender_code = serializers.CharField(source='sender.username', read_only=True)
    recipient_code = serializers.SlugRelatedField(
        source='recipient',
        slug_field='username',
        queryset=User.objects.filter(is_active=True),
    )
    sender_name = serializers.SerializerMethodField()
    recipient_name = serializers.SerializerMethodField()

    class Meta:
        model = ChatMessage
        fields = (
            'id',
            'sender_code',
            'sender_name',
            'recipient_code',
            'recipient_name',
            'text',
            'created_at',
        )
        read_only_fields = (
            'id',
            'sender_code',
            'sender_name',
            'recipient_name',
            'created_at',
        )

    def get_sender_name(self, message):
        user = message.sender
        return f'{user.last_name} {user.first_name}'.strip() or user.username

    def get_recipient_name(self, message):
        user = message.recipient
        return f'{user.last_name} {user.first_name}'.strip() or user.username

    def validate(self, attrs):
        if attrs['recipient'] == self.context['request'].user:
            raise serializers.ValidationError(
                {'recipient_code': 'Өөртөө мессеж илгээх боломжгүй.'}
            )
        return attrs


class NotificationSerializer(serializers.ModelSerializer):
    actor_code = serializers.CharField(source='actor.username', read_only=True)
    actor_name = serializers.SerializerMethodField()
    actor_image = serializers.SerializerMethodField()
    post_id = serializers.IntegerField(read_only=True)
    post_image = serializers.SerializerMethodField()
    is_read = serializers.SerializerMethodField()

    class Meta:
        model = Notification
        fields = (
            'id',
            'kind',
            'text',
            'actor_code',
            'actor_name',
            'actor_image',
            'post_id',
            'post_image',
            'created_at',
            'is_read',
        )

    def get_actor_name(self, notification):
        user = notification.actor
        return f'{user.last_name} {user.first_name}'.strip() or user.username

    def get_actor_image(self, notification):
        try:
            image = notification.actor.student_profile.image
        except StudentProfile.DoesNotExist:
            return None
        if not image:
            return None
        request = self.context.get('request')
        return request.build_absolute_uri(image.url) if request else image.url

    def get_post_image(self, notification):
        if notification.post is None or not notification.post.image:
            return None
        request = self.context.get('request')
        image_url = notification.post.image.url
        return request.build_absolute_uri(image_url) if request else image_url

    def get_is_read(self, notification):
        return notification.read_at is not None
