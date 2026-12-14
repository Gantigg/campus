from rest_framework import generics, serializers, status
import hashlib
import logging
import re
import secrets
import smtplib
from datetime import timedelta

from django.contrib.auth import get_user_model
from django.core.mail import send_mail
from django.db import transaction
from rest_framework.exceptions import PermissionDenied
from django.db.models import Q, Value
from django.db.models.functions import Concat
from django.utils import timezone
from rest_framework.permissions import AllowAny, IsAuthenticated
from rest_framework.parsers import FormParser, MultiPartParser
from rest_framework.response import Response
from rest_framework.views import APIView
from rest_framework_simplejwt.views import TokenObtainPairView, TokenRefreshView

from .models import (
    EmailVerification,
    PRESENCE_TIMEOUT,
    StudentProfile,
    TuitionBalance,
)
from .payment_serializers import TuitionBalanceSerializer
from .school_info import SchoolInfoUnavailable, answer_school_question
from .serializers import (
    LoginSerializer,
    RegisterSerializer,
    StudentDirectorySerializer,
    UserProfileSerializer,
)

User = get_user_model()
logger = logging.getLogger(__name__)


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
        except (OSError, smtplib.SMTPException, ValueError):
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
        except (OSError, smtplib.SMTPException, ValueError):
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
        except (OSError, smtplib.SMTPException, ValueError):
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
                        'Gmail SMTP тохиргоог шалгана уу.'
                    )
                },
                status=status.HTTP_503_SERVICE_UNAVAILABLE,
            )
        return Response({'detail': 'Шинэ баталгаажуулах код илгээлээ.'})


class LoginView(TokenObtainPairView):
    serializer_class = LoginSerializer
    permission_classes = [AllowAny]


class MeView(APIView):
    permission_classes = [IsAuthenticated]
    parser_classes = [MultiPartParser, FormParser]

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
            profile.save(update_fields=['image'])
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
