import logging

from django.contrib.auth import get_user_model
from django.db.models import Prefetch, Q
from django.utils import timezone
from rest_framework import mixins, status, viewsets
from rest_framework.decorators import action
from rest_framework.exceptions import NotFound, ValidationError
from rest_framework.permissions import (
    SAFE_METHODS,
    AllowAny,
    BasePermission,
    IsAuthenticated,
    IsAuthenticatedOrReadOnly,
)
from rest_framework.response import Response

from accounts.models import StudentProfile
from config.media_storage import MEDIA_STORAGE_ERRORS, MediaStorageUnavailable

from .models import (
    ChatMessage,
    Item,
    ItemFavorite,
    Category,
    Notification,
    Post,
    PostComment,
    PostLike,
    Suggestion,
)
from .serializers import (
    ChatMessageSerializer,
    ItemSerializer,
    CategorySerializer,
    NotificationSerializer,
    PostSerializer,
    PostCommentSerializer,
    SuggestionSerializer,
)

User = get_user_model()
logger = logging.getLogger(__name__)


class IsOwnerOrReadOnly(BasePermission):
    def has_object_permission(self, request, view, obj):
        return request.method in SAFE_METHODS or obj.owner_id == request.user.id


class IsPostAuthorOrAdmin(BasePermission):
    def has_object_permission(self, request, view, obj):
        return request.user.is_superuser or obj.author_id == request.user.id


class ItemViewSet(viewsets.ModelViewSet):
    permission_classes = [IsAuthenticatedOrReadOnly, IsOwnerOrReadOnly]
    queryset = Item.objects.all().order_by('-created_at')
    serializer_class = ItemSerializer

    def get_permissions(self):
        if self.action == 'favorite':
            return [IsAuthenticated()]
        return super().get_permissions()

    def get_queryset(self):
        items = Item.objects.select_related('category', 'owner').all()
        if self.request.user.is_authenticated:
            items = items.prefetch_related(
                Prefetch(
                    'favorites',
                    queryset=ItemFavorite.objects.filter(user=self.request.user),
                    to_attr='request_user_favorites',
                ),
            )

        # Зарны нэр болон тайлбараар хайх
        search = self.request.query_params.get('search')
        if search:
            items = items.filter(
                Q(title__icontains=search) |
                Q(description__icontains=search)
            )

        # Ангиллаар шүүх
        category = self.request.query_params.get('category')
        if category:
            items = items.filter(category_id=category)

        # Байршлаар шүүх
        location = self.request.query_params.get('location')
        if location:
            items = items.filter(location__icontains=location)

        kind = self.request.query_params.get('kind')
        if kind:
            items = items.filter(kind=kind)

        # Үнийн доод хязгаар
        min_price = self.request.query_params.get('min_price')
        if min_price:
            items = items.filter(price__gte=min_price)

        # Үнийн дээд хязгаар
        max_price = self.request.query_params.get('max_price')
        if max_price:
            items = items.filter(price__lte=max_price)

        # Үнээр эрэмбэлэх
        ordering = self.request.query_params.get('ordering')

        if ordering == 'price_asc':
            items = items.order_by('price')
        elif ordering == 'price_desc':
            items = items.order_by('-price')
        else:
            items = items.order_by('-created_at')

        return items

    def perform_create(self, serializer):
        user = self.request.user
        serializer.save(
            owner=user,
            owner_name=user.get_full_name().strip() or user.username,
        )

    def perform_update(self, serializer):
        try:
            serializer.save()
        except MEDIA_STORAGE_ERRORS as error:
            logger.exception('Marketplace item image upload failed')
            raise MediaStorageUnavailable(error) from error

    @action(detail=True, methods=['post'])
    def favorite(self, request, pk=None):
        item = self.get_object()
        favorite, created = ItemFavorite.objects.get_or_create(
            item=item,
            user=request.user,
        )
        if not created:
            favorite.delete()
        return Response({'is_favorite': created})


class CategoryViewSet(viewsets.ModelViewSet):
    permission_classes = [AllowAny]
    queryset = Category.objects.all()
    serializer_class = CategorySerializer


class PostViewSet(
    mixins.CreateModelMixin,
    mixins.ListModelMixin,
    mixins.UpdateModelMixin,
    mixins.DestroyModelMixin,
    viewsets.GenericViewSet,
):
    queryset = Post.objects.select_related(
        'author',
        'author__student_profile',
    ).prefetch_related(
        'likes',
        'comments__author',
    ).order_by('-created_at')
    serializer_class = PostSerializer

    def get_permissions(self):
        if self.action in ('create', 'like') or (
            self.action == 'comments' and self.request.method == 'POST'
        ):
            return [IsAuthenticated()]
        if self.action in ('update', 'partial_update', 'destroy'):
            return [IsAuthenticated(), IsPostAuthorOrAdmin()]
        return [AllowAny()]

    @action(detail=True, methods=['post'])
    def like(self, request, pk=None):
        post = self.get_object()
        like, created = PostLike.objects.get_or_create(
            post=post,
            user=request.user,
        )
        if created:
            if post.author_id != request.user.id:
                Notification.objects.get_or_create(
                    recipient=post.author,
                    actor=request.user,
                    kind=Notification.Kind.LIKE,
                    post=post,
                    defaults={
                        'text': 'Таны нийтлэлд дуртай гэж тэмдэглэлээ.',
                    },
                )
        else:
            like.delete()
        return Response({
            'liked': created,
            'like_count': post.likes.count(),
        })

    @action(detail=True, methods=['get', 'post'])
    def comments(self, request, pk=None):
        post = self.get_object()
        if request.method == 'GET':
            comments = PostCommentSerializer(
                post.comments.select_related('author').all(),
                many=True,
                context={'request': request},
            )
            return Response(comments.data)

        serializer = PostCommentSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        comment = serializer.save(post=post, author=request.user)
        if post.author_id != request.user.id:
            Notification.objects.create(
                recipient=post.author,
                actor=request.user,
                kind=Notification.Kind.COMMENT,
                text='Таны нийтлэлд сэтгэгдэл бичлээ.',
                post=post,
            )
        return Response(
            PostCommentSerializer(comment).data,
            status=status.HTTP_201_CREATED,
        )


class SuggestionViewSet(
    mixins.CreateModelMixin,
    mixins.ListModelMixin,
    viewsets.GenericViewSet,
):
    queryset = Suggestion.objects.all()
    serializer_class = SuggestionSerializer

    def get_permissions(self):
        if self.action == 'create':
            return [IsAuthenticated()]
        return [AllowAny()]


class ChatMessageViewSet(
    mixins.CreateModelMixin,
    mixins.ListModelMixin,
    viewsets.GenericViewSet,
):
    serializer_class = ChatMessageSerializer
    permission_classes = [IsAuthenticated]

    def get_queryset(self):
        other_code = self.request.query_params.get('with')
        if not other_code:
            raise ValidationError({'with': 'Оюутны код шаардлагатай.'})
        other = User.objects.filter(
            username__iexact=other_code,
            is_active=True,
        ).first()
        if other is None:
            raise NotFound('Оюутан олдсонгүй.')
        user = self.request.user
        return ChatMessage.objects.filter(
            Q(sender=user, recipient=other) |
            Q(sender=other, recipient=user)
        ).select_related('sender', 'recipient').order_by('created_at', 'id')

    def perform_create(self, serializer):
        message = serializer.save(sender=self.request.user)
        Notification.objects.create(
            recipient=message.recipient,
            actor=message.sender,
            kind=Notification.Kind.MESSAGE,
            text=message.text[:255],
        )

    @action(detail=False, methods=['get'])
    def conversations(self, request):
        messages = ChatMessage.objects.filter(
            Q(sender=request.user) | Q(recipient=request.user)
        ).select_related(
            'sender',
            'recipient',
            'sender__student_profile',
            'recipient__student_profile',
        ).order_by('-created_at', '-id')

        conversations = []
        seen_user_ids = set()
        for message in messages:
            other = (
                message.recipient
                if message.sender_id == request.user.id
                else message.sender
            )
            if other.id in seen_user_ids:
                continue
            seen_user_ids.add(other.id)
            try:
                profile = other.student_profile
            except StudentProfile.DoesNotExist:
                profile = None
            name = f'{other.last_name} {other.first_name}'.strip()
            image_url = (
                request.build_absolute_uri(profile.image.url)
                if profile and profile.image
                else None
            )
            conversations.append({
                'student_code': (
                    profile.student_code if profile else other.username
                ),
                'name': name or other.username,
                'department': profile.department if profile else '',
                'course': profile.course if profile else '',
                'image': image_url,
                'last_message': message.text,
                'created_at': message.created_at,
            })

        return Response(conversations, status=status.HTTP_200_OK)


class NotificationViewSet(
    mixins.ListModelMixin,
    viewsets.GenericViewSet,
):
    serializer_class = NotificationSerializer
    permission_classes = [IsAuthenticated]

    def get_queryset(self):
        return Notification.objects.filter(
            recipient=self.request.user,
        ).select_related(
            'actor',
            'actor__student_profile',
            'post',
        )[:100]

    @action(detail=False, methods=['post'])
    def mark_read(self, request):
        Notification.objects.filter(
            recipient=request.user,
            read_at__isnull=True,
        ).update(read_at=timezone.now())
        return Response(status=status.HTTP_204_NO_CONTENT)
