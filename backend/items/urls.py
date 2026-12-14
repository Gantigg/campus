
from rest_framework.routers import DefaultRouter
from .views import (
    ChatMessageViewSet,
    ItemViewSet,
    CategoryViewSet,
    NotificationViewSet,
    PostViewSet,
    SuggestionViewSet,
)

router = DefaultRouter()

router.register('items', ItemViewSet)
router.register('categories', CategoryViewSet)
router.register('posts', PostViewSet, basename='post')
router.register('suggestions', SuggestionViewSet, basename='suggestion')
router.register('messages', ChatMessageViewSet, basename='message')
router.register('notifications', NotificationViewSet, basename='notification')

urlpatterns = router.urls
