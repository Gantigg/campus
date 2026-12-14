from django.urls import path

from .views import (
    LoginView,
    MeView,
    MyTuitionBalancesView,
    PasswordResetConfirmView,
    PasswordResetRequestView,
    PresenceView,
    RefreshView,
    RegisterView,
    SchoolInfoView,
    StudentSearchView,
    VerifyEmailView,
    ResendVerificationView,
)

urlpatterns = [
    path('register/', RegisterView.as_view(), name='auth-register'),
    path('verify-email/', VerifyEmailView.as_view(), name='auth-verify-email'),
    path(
        'resend-verification/',
        ResendVerificationView.as_view(),
        name='auth-resend-verification',
    ),
    path(
        'password-reset/request/',
        PasswordResetRequestView.as_view(),
        name='auth-password-reset-request',
    ),
    path(
        'password-reset/confirm/',
        PasswordResetConfirmView.as_view(),
        name='auth-password-reset-confirm',
    ),
    path('login/', LoginView.as_view(), name='auth-login'),
    path('token/refresh/', RefreshView.as_view(), name='auth-token-refresh'),
    path('me/', MeView.as_view(), name='auth-me'),
    path('presence/', PresenceView.as_view(), name='auth-presence'),
    path('students/', StudentSearchView.as_view(), name='auth-students'),
    path(
        'payments/me/',
        MyTuitionBalancesView.as_view(),
        name='my-tuition-balances',
    ),
    path('school-info/', SchoolInfoView.as_view(), name='school-info'),
]
