from datetime import timedelta

from django.conf import settings
from django.db import models
from django.db.models import F, Q
from django.utils import timezone

PRESENCE_TIMEOUT = timedelta(seconds=75)


class EmailVerification(models.Model):
    user = models.OneToOneField(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='email_verification',
    )
    code_hash = models.CharField(max_length=64)
    expires_at = models.DateTimeField()
    attempts = models.PositiveSmallIntegerField(default=0)
    created_at = models.DateTimeField(auto_now_add=True)

    def is_expired(self):
        return timezone.now() >= self.expires_at


class PasswordReset(models.Model):
    user = models.OneToOneField(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='password_reset',
    )
    code_hash = models.CharField(max_length=64)
    expires_at = models.DateTimeField()
    attempts = models.PositiveSmallIntegerField(default=0)
    created_at = models.DateTimeField(auto_now_add=True)

    def is_expired(self):
        return timezone.now() >= self.expires_at


class StudentProfile(models.Model):
    class Role(models.TextChoices):
        STUDENT = 'student', 'Оюутан'
        TEACHER = 'teacher', 'Багш'
        OFFICE = 'office', 'Сургалтын алба'
        ADMIN = 'admin', 'Админ'

    user = models.OneToOneField(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='student_profile',
    )
    student_code = models.CharField(max_length=30, unique=True, null=True, blank=True)
    phone_number = models.CharField(max_length=20, blank=True)
    course = models.CharField(max_length=20, blank=True)
    department = models.CharField(max_length=100, blank=True)
    bio = models.TextField(blank=True, max_length=500)
    role = models.CharField(max_length=20, choices=Role.choices, default=Role.STUDENT)
    image = models.ImageField(upload_to='profiles/', blank=True, null=True)
    last_seen = models.DateTimeField(blank=True, null=True)

    @property
    def is_online(self):
        return (
            self.last_seen is not None
            and self.last_seen >= timezone.now() - PRESENCE_TIMEOUT
        )

    def __str__(self):
        return self.student_code or f'{self.user.get_full_name()} ({self.get_role_display()})'


class TuitionBalance(models.Model):
    class Semester(models.TextChoices):
        FIRST = '1', '1-р улирал'
        SECOND = '2', '2-р улирал'
        SUMMER = 'summer', 'Зуны улирал'

    profile = models.ForeignKey(
        StudentProfile,
        on_delete=models.CASCADE,
        related_name='tuition_balances',
    )
    academic_year = models.CharField(max_length=9)
    semester = models.CharField(max_length=10, choices=Semester.choices)
    total_amount = models.DecimalField(max_digits=12, decimal_places=2)
    paid_amount = models.DecimalField(
        max_digits=12,
        decimal_places=2,
        default=0,
    )
    due_date = models.DateField(null=True, blank=True)
    note = models.CharField(max_length=300, blank=True)
    updated_at = models.DateTimeField(auto_now=True)
    updated_by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        null=True,
        blank=True,
        on_delete=models.SET_NULL,
        related_name='updated_tuition_balances',
    )

    class Meta:
        ordering = ('-academic_year', 'semester')
        constraints = [
            models.UniqueConstraint(
                fields=('profile', 'academic_year', 'semester'),
                name='unique_student_tuition_period',
            ),
            models.CheckConstraint(
                condition=Q(total_amount__gte=0) & Q(paid_amount__gte=0),
                name='tuition_amounts_non_negative',
            ),
            models.CheckConstraint(
                condition=Q(paid_amount__lte=F('total_amount')),
                name='tuition_paid_not_over_total',
            ),
        ]

    @property
    def remaining_amount(self):
        return self.total_amount - self.paid_amount

    def __str__(self):
        return (
            f'{self.profile.student_code} · '
            f'{self.academic_year} · {self.semester}'
        )