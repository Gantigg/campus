from rest_framework import generics, serializers, status
import hashlib
import logging
import re
import secrets
import smtplib
from datetime import timedelta

from django.contrib.auth import get_user_model
from django.contrib.auth import password_validation
from django.core.cache import cache
from django.core.exceptions import ValidationError as DjangoValidationError
from django.core.mail import send_mail
from django.db import transaction
from rest_framework.exceptions import PermissionDenied
from django.db.models import Q, Value
from django.db.models.functions import Concat
from django.utils import timezone
from rest_framework.permissions import AllowAny, IsAuthenticated
from rest_framework.parsers import FormParser, JSONParser, MultiPartParser
from rest_framework.response import Response
from rest_framework.views import APIView
from rest_framework_simplejwt.views import TokenObtainPairView, TokenRefreshView
from anymail.exceptions import AnymailError

from config.media_storage import MEDIA_STORAGE_ERRORS, MediaStorageUnavailable
from .models import (
    EmailVerification,
    PasswordReset,
    PRESENCE_TIMEOUT,
    StudentProfile,
    TuitionBalance,
)
from .payment_serializers import TuitionBalanceSerializer
from .school_info import SchoolInfoUnavailable, answer_school_question
from .serializers import (
    LoginSerializer,
    PasswordResetConfirmSerializer,
    PasswordResetRequestSerializer,
    RegisterSerializer,
    StudentDirectorySerializer,
    UserProfileSerializer,
)

User = get_user_model()
logger = logging.getLogger(__name__)
EMAIL_DELIVERY_ERRORS = (
    OSError,
    smtplib.SMTPException,
    ValueError,
    AnymailError,
)


class RegisterView(generics.CreateAPIView):
    serializer_class = RegisterSerializer
    permission_classes = [AllowAny]

    def perform_create(self, serializer):
        user = serializer.save()
        self._send_verification(user)

    def _send_verification(self, user):
        code = f'{secrets.randbelow(1_000_000):06d}'
        verification, _ = EmailVerification.objects.update_or_create(
            user=user,
            defaults={
                'code_hash': hashlib.sha256(code.encode()).hexdigest(),
                'expires_at': timezone.now() + timedelta(minutes=10),
                'attempts': 0,
            },
        )
        try:
            send_mail(
                subject='Campus Hub баталгаажуулах код',
                message=(
                    f'Campus Hub-д бүртгүүлэх баталгаажуулах код: {code}\n'
                    'Энэ код 10 минутын дараа хүчингүй болно.'
                ),
                from_email=None,
                recipient_list=[user.email],
                fail_silently=False,
            )
        except EMAIL_DELIVERY_ERRORS:
            logger.exception(
                'Verification email delivery failed for user id %s',
                user.pk,
            )
            raise

    def _retry_pending_registration(self, request, serializer):
        errors = serializer.errors
        if set(errors) != {'student_code', 'email'}:
            return None

        student_code = str(request.data.get('student_code', '')).strip()
        email = str(request.data.get('email', '')).strip().lower()
        user = User.objects.filter(
            username__iexact=student_code,
            email__iexact=email,
            is_active=False,
        ).first()
        password = str(request.data.get('password', ''))
        if (
            user is None
            or not password
            or password != request.data.get('confirm_password')
            or not user.check_password(password)
        ):
            return None

        try:
            self._send_verification(user)
        except EMAIL_DELIVERY_ERRORS:
            return Response(
                {
                    'detail': (
                        'Баталгаажуулах имэйл илгээж чадсангүй. '
                        'Дараа дахин оролдоно уу.'
                    )
                },
                status=status.HTTP_503_SERVICE_UNAVAILABLE,
            )
        return Response(
            {
                'email': user.email,
                'verification_required': True,
            },
            status=status.HTTP_200_OK,
        )

    @transaction.atomic
    def create(self, request, *args, **kwargs):
        serializer = self.get_serializer(data=request.data)
        if not serializer.is_valid():
            retry_response = self._retry_pending_registration(
                request,
                serializer,
            )
            if retry_response is not None:
                return retry_response
            raise serializers.ValidationError(serializer.errors)
        try:
            self.perform_create(serializer)
        except EMAIL_DELIVERY_ERRORS:
            return Response(
                {
                    'detail': (
                        'Баталгаажуулах имэйл илгээж чадсангүй. '
                        'Дараа дахин оролдоно уу.'
                    )
                },
                status=status.HTTP_503_SERVICE_UNAVAILABLE,
            )
        headers = self.get_success_headers(serializer.data)
        data = serializer.data
        data['verification_required'] = True
        data['email'] = serializer.validated_data['email']
        return Response(data, status=status.HTTP_201_CREATED, headers=headers)


class VerifyEmailView(APIView):
    permission_classes = [AllowAny]

    def post(self, request):
        email = str(request.data.get('email', '')).strip().lower()
        code = str(request.data.get('code', '')).strip()
        if not re.fullmatch(r'\d{6}', code):
            return Response(
                {'detail': 'Баталгаажуулах код 6 тооноос бүрдэнэ.'},
                status=status.HTTP_400_BAD_REQUEST,
            )
        user = None
        if email:
            user = User.objects.filter(email__iexact=email).first()
        if user is None:
            return Response(
                {'detail': 'Баталгаажуулах хэрэглэгч олдсонгүй.'},
                status=status.HTTP_404_NOT_FOUND,
            )
        try:
            verification = user.email_verification
        except EmailVerification.DoesNotExist:
            return Response(
                {'detail': 'Баталгаажуулах код олдсонгүй.'},
                status=status.HTTP_400_BAD_REQUEST,
            )
        if verification.is_expired():
            return Response(
                {'detail': 'Баталгаажуулах кодын хугацаа дууссан.'},
                status=status.HTTP_400_BAD_REQUEST,
            )
        if verification.attempts >= 5:
            return Response(
                {'detail': 'Хэт олон буруу оролдлого. Код дахин хүснэ үү.'},
                status=status.HTTP_429_TOO_MANY_REQUESTS,
            )
        code_hash = hashlib.sha256(code.encode()).hexdigest()
        if code_hash != verification.code_hash:
            verification.attempts += 1
            verification.save(update_fields=['attempts'])
            return Response(
                {'detail': 'Баталгаажуулах код буруу байна.'},
                status=status.HTTP_400_BAD_REQUEST,
            )
        user.is_active = True
        user.save(update_fields=['is_active'])
        verification.delete()
        return Response({'detail': 'Имэйл амжилттай баталгаажлаа.'})


class ResendVerificationView(APIView):
    permission_classes = [AllowAny]

    def post(self, request):
        email = str(request.data.get('email', '')).strip().lower()
        user = User.objects.filter(email__iexact=email).first()
        if user is None:
            return Response(
                {'detail': 'Хэрэглэгч олдсонгүй.'},
                status=status.HTTP_404_NOT_FOUND,
            )
        if user.is_active:
            return Response(
                {'detail': 'Имэйл аль хэдийн баталгаажсан байна.'},
                status=status.HTTP_400_BAD_REQUEST,
            )
        try:
            RegisterView()._send_verification(user)
        except (OSError, smtplib.SMTPException, ValueError):
            return Response(
                {
                    'detail': (
                        'Баталгаажуулах имэйл илгээж чадсангүй. '
                        'Имэйл үйлчилгээний тохиргоог шалгана уу.'
                    )
                },
                status=status.HTTP_503_SERVICE_UNAVAILABLE,
            )
        return Response({'detail': 'Шинэ баталгаажуулах код илгээлээ.'})


class PasswordResetRequestView(APIView):
    permission_classes = [AllowAny]

    def post(self, request):
        serializer = PasswordResetRequestSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        email = serializer.validated_data['email'].strip().lower()
        request_key = (
            'password-reset-request:'
            + hashlib.sha256(email.encode()).hexdigest()
        )
        if not cache.add(request_key, True, timeout=60):
            return Response(
                {'detail': 'Дахин код хүсэхээсээ өмнө нэг минут хүлээнэ үү.'},
                status=status.HTTP_429_TOO_MANY_REQUESTS,
            )

        user = User.objects.filter(email__iexact=email, is_active=True).first()
        if user is None:
            return Response(
                {
                    'detail': (
                        'Хэрэв энэ имэйл бүртгэлтэй бол баталгаажуулах код '
                        'илгээгдэнэ.'
                    )
                },
                status=status.HTTP_200_OK,
            )

        code = f'{secrets.randbelow(1_000_000):06d}'
        reset, _ = PasswordReset.objects.update_or_create(
            user=user,
            defaults={
                'code_hash': hashlib.sha256(code.encode()).hexdigest(),
                'expires_at': timezone.now() + timedelta(minutes=10),
                'attempts': 0,
            },
        )
        try:
            send_mail(
                subject='Campus Hub нууц үг сэргээх код',
                message=(
                    f'Нууц үг сэргээх баталгаажуулах код: {code}\n'
                    'Энэ код 10 минутын дараа хүчингүй болно.'
                ),
                from_email=None,
                recipient_list=[user.email],
                fail_silently=False,
            )
        except EMAIL_DELIVERY_ERRORS:
            logger.exception(
                'Password reset email delivery failed for user id %s',
                user.pk,
            )
            reset.delete()
            cache.delete(request_key)
            return Response(
                {
                    'detail': (
                        'Код илгээж чадсангүй. Имэйл тохиргоог шалгаад '
                        'дахин оролдоно уу.'
                    )
                },
                status=status.HTTP_503_SERVICE_UNAVAILABLE,
            )
        return Response(
            {
                'detail': (
                    'Хэрэв энэ имэйл бүртгэлтэй бол баталгаажуулах код '
                    'илгээгдэнэ.'
                )
            },
            status=status.HTTP_200_OK,
        )


class PasswordResetConfirmView(APIView):
    permission_classes = [AllowAny]

    def post(self, request):
        serializer = PasswordResetConfirmSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        email = serializer.validated_data['email'].strip().lower()
        code = serializer.validated_data['code']
        new_password = serializer.validated_data['new_password']
        user = User.objects.filter(email__iexact=email, is_active=True).first()
        if user is None:
            return Response(
                {'detail': 'Код буруу эсвэл хугацаа дууссан байна.'},
                status=status.HTTP_400_BAD_REQUEST,
            )
        try:
            reset = PasswordReset.objects.get(user=user)
        except PasswordReset.DoesNotExist:
            return Response(
                {'detail': 'Код буруу эсвэл хугацаа дууссан байна.'},
                status=status.HTTP_400_BAD_REQUEST,
            )
        if reset.is_expired():
            reset.delete()
            return Response(
                {'detail': 'Кодын хугацаа дууссан. Шинэ код хүснэ үү.'},
                status=status.HTTP_400_BAD_REQUEST,
            )
        if reset.attempts >= 5:
            return Response(
                {'detail': 'Хэт олон оролдлого. Шинэ код хүснэ үү.'},
                status=status.HTTP_429_TOO_MANY_REQUESTS,
            )
        code_hash = hashlib.sha256(code.encode()).hexdigest()
        if code_hash != reset.code_hash:
            reset.attempts += 1
            reset.save(update_fields=['attempts'])
            return Response(
                {'detail': 'Код буруу байна.'},
                status=status.HTTP_400_BAD_REQUEST,
            )
        if not (
            any(char.isupper() for char in new_password)
            and any(char.islower() for char in new_password)
            and any(char.isdigit() for char in new_password)
        ):
            return Response(
                {
                    'detail': (
                        'Нууц үг том, жижиг англи үсэг болон тоо '
                        'агуулсан байх ёстой.'
                    )
                },
                status=status.HTTP_400_BAD_REQUEST,
            )
        try:
            password_validation.validate_password(new_password, user)
        except DjangoValidationError as error:
            return Response(
                {'detail': error.messages},
                status=status.HTTP_400_BAD_REQUEST,
            )

        with transaction.atomic():
            user.set_password(new_password)
            user.save(update_fields=['password'])
            reset.delete()
        return Response({'detail': 'Нууц үг амжилттай шинэчлэгдлээ.'})


class LoginView(TokenObtainPairView):
    serializer_class = LoginSerializer
    permission_classes = [AllowAny]


class MeView(APIView):
    permission_classes = [IsAuthenticated]
    parser_classes = [JSONParser, MultiPartParser, FormParser]

    def get(self, request):
        serializer = UserProfileSerializer(
            request.user,
            context={'request': request},
        )
        return Response(serializer.data)

    def patch(self, request):
        profile = request.user.student_profile
        image = request.data.get('image')
        if image is not None:
            profile.image = image
        profile_fields = []
        for field, max_length in (
            ('department', 100),
            ('course', 20),
            ('bio', 500),
        ):
            if field in request.data:
                value = request.data[field]
                if not isinstance(value, str) or len(value) > max_length:
                    raise serializers.ValidationError(
                        {
                            field: (
                                f'{max_length} тэмдэгтээс уртгүй текст '
                                'оруулна уу.'
                            )
                        }
                    )
                setattr(profile, field, value.strip())
                profile_fields.append(field)

        user_fields = []
        for field in ('first_name', 'last_name'):
            if field in request.data:
                value = request.data[field]
                if not isinstance(value, str) or len(value) > 150:
                    raise serializers.ValidationError(
                        {field: '150 тэмдэгтээс уртгүй текст оруулна уу.'}
                    )
                setattr(request.user, field, value.strip())
                user_fields.append(field)

        if image is not None:
            profile_fields.append('image')
        try:
            with transaction.atomic():
                if profile_fields:
                    profile.save(update_fields=profile_fields)
                if user_fields:
                    request.user.save(update_fields=user_fields)
        except MEDIA_STORAGE_ERRORS as error:
            logger.exception('Student profile image upload failed')
            raise MediaStorageUnavailable(error) from error
        serializer = UserProfileSerializer(
            request.user,
            context={'request': request},
        )
        return Response(serializer.data)


class PresenceView(APIView):
    permission_classes = [IsAuthenticated]

    def post(self, request):
        now = timezone.now()
        StudentProfile.objects.filter(user=request.user).update(last_seen=now)
        online_profiles = StudentProfile.objects.select_related('user').filter(
            last_seen__gte=now - PRESENCE_TIMEOUT,
        )
        online_codes = [
            profile.student_code or profile.user.username
            for profile in online_profiles
        ]
        return Response({'online_codes': online_codes})


class StudentSearchView(generics.ListAPIView):
    serializer_class = StudentDirectorySerializer
    permission_classes = [IsAuthenticated]

    def get_queryset(self):
        students = StudentProfile.objects.select_related('user').filter(
            user__is_active=True,
        ).exclude(user=self.request.user)
        search = self.request.query_params.get('search', '').strip()
        if search:
            students = students.annotate(
                full_name=Concat(
                    'user__last_name',
                    Value(' '),
                    'user__first_name',
                ),
                reverse_full_name=Concat(
                    'user__first_name',
                    Value(' '),
                    'user__last_name',
                ),
            ).filter(
                Q(student_code__icontains=search)
                | Q(user__first_name__icontains=search)
                | Q(user__last_name__icontains=search)
                | Q(full_name__icontains=search)
                | Q(reverse_full_name__icontains=search)
                | Q(department__icontains=search)
                | Q(course__icontains=search)
            )
        return students.order_by('-user__date_joined', 'student_code')[:50]


class MyTuitionBalancesView(generics.ListAPIView):
    serializer_class = TuitionBalanceSerializer
    permission_classes = [IsAuthenticated]

    def get_queryset(self):
        try:
            profile = self.request.user.student_profile
        except StudentProfile.DoesNotExist:
            raise PermissionDenied('Оюутны профайл олдсонгүй.')
        return TuitionBalance.objects.filter(profile=profile)


class SchoolInfoView(APIView):
    permission_classes = [AllowAny]

    def get(self, request):
        question = request.query_params.get('q', '').strip()
        if not question or len(question) > 200:
            return Response(
                {'detail': 'Асуултаа 1-200 тэмдэгтээр оруулна уу.'},
                status=status.HTTP_400_BAD_REQUEST,
            )
        try:
            return Response(answer_school_question(question))
        except SchoolInfoUnavailable:
            return Response(
                {
                    'detail': (
                        'Мандах Их Сургуулийн сайтаас мэдээлэл татах боломжгүй байна. '
                        'https://mandakh.edu.mn сайтаас шалгана уу.'
                    )
                },
                status=status.HTTP_503_SERVICE_UNAVAILABLE,
            )


class RefreshView(TokenRefreshView):
    permission_classes = [AllowAny]
