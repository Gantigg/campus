import os
from urllib.parse import unquote, urlsplit

from cloudinary.exceptions import Error as CloudinaryError
from django.core.exceptions import ImproperlyConfigured
from requests.exceptions import RequestException
from rest_framework import status
from rest_framework.exceptions import APIException


MEDIA_STORAGE_ERRORS = (
    CloudinaryError,
    ImproperlyConfigured,
    RequestException,
    OSError,
    ValueError,
)


def _redact_media_secrets(message):
    secrets = {
        os.environ.get(name, '')
        for name in (
            'CLOUDINARY_URL',
            'CLOUDINARY_CLOUD_NAME',
            'CLOUDINARY_API_KEY',
            'CLOUDINARY_API_SECRET',
        )
    }
    cloudinary_url = os.environ.get('CLOUDINARY_URL')
    if cloudinary_url:
        credentials = urlsplit(cloudinary_url)
        secrets.update(
            value
            for value in (credentials.username, credentials.password)
            if value
        )
        secrets.update(
            unquote(value)
            for value in (credentials.username, credentials.password)
            if value
        )
    for secret in secrets:
        if secret:
            message = message.replace(secret, '[hidden]')
    return message[:200]


class MediaStorageUnavailable(APIException):
    status_code = status.HTTP_503_SERVICE_UNAVAILABLE
    default_code = 'media_storage_unavailable'

    def __init__(self, error):
        if isinstance(error, CloudinaryError):
            provider_error = _redact_media_secrets(str(error).strip())
            detail = (
                'Cloudinary API эрх, хэрэглээний хязгаар эсвэл upload '
                'тохиргоог шалгана уу.'
                + (f' Алдаа: {provider_error}' if provider_error else '')
            )
        elif isinstance(error, RequestException):
            detail = (
                'Cloudinary сервертэй холболт амжилтгүй боллоо: '
                f'{_redact_media_secrets(str(error))}'
            )
        else:
            detail = 'Cloudinary тохиргоо болон media хадгалалтыг шалгана уу.'
        super().__init__(f'Зураг хадгалж чадсангүй. {detail}')
