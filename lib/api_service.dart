import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

class ApiException implements Exception {
  final String message;
  const ApiException(this.message);

  @override
  String toString() => message;
}

class ApiService {
  static const _configuredBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
  );
  static const _timeout = Duration(seconds: 90);
  final http.Client _client;
  String? _accessToken;
  String? _refreshToken;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  String get _baseUrl {
    if (_configuredBaseUrl.isNotEmpty) return _configuredBaseUrl;
    return 'https://campus-hub-api-unpm.onrender.com/api';
  }

  Uri _endpoint(String path, [Map<String, String>? query]) {
    final base = _baseUrl.endsWith('/') ? _baseUrl : '$_baseUrl/';
    return Uri.parse(base).resolve('$path/').replace(queryParameters: query);
  }

  Map<String, String> get _headers => {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        if (_accessToken != null) 'Authorization': 'Bearer $_accessToken',
      };

  Future<void> registerStudent({
    required String lastName,
    required String firstName,
    required String studentCode,
    required String phoneNumber,
    required String email,
    required String password,
    required String confirmPassword,
    required String course,
    required String department,
  }) async {
    final response = await _client
        .post(
          _endpoint('auth/register'),
          headers: _headers,
          body: jsonEncode({
            'last_name': lastName,
            'first_name': firstName,
            'student_code': studentCode,
            'phone_number': phoneNumber,
            'email': email,
            'password': password,
            'confirm_password': confirmPassword,
            'course': course,
            'department': department,
          }),
        )
        .timeout(_timeout);
    _decodeResponse(response);
  }

  Future<void> verifyEmail({
    required String email,
    required String code,
  }) async {
    final response = await _client
        .post(
          _endpoint('auth/verify-email'),
          headers: _headers,
          body: jsonEncode({'email': email, 'code': code}),
        )
        .timeout(_timeout);
    _decodeResponse(response);
  }

  Future<void> resendVerificationEmail({required String email}) async {
    final response = await _client
        .post(
          _endpoint('auth/resend-verification'),
          headers: _headers,
          body: jsonEncode({'email': email}),
        )
        .timeout(_timeout);
    _decodeResponse(response);
  }

  Future<void> requestPasswordReset({required String email}) async {
    final response = await _client
        .post(
          _endpoint('auth/password-reset/request'),
          headers: _headers,
          body: jsonEncode({'email': email}),
        )
        .timeout(_timeout);
    _decodeResponse(response);
  }

  Future<void> confirmPasswordReset({
    required String email,
    required String code,
    required String newPassword,
    required String confirmPassword,
  }) async {
    final response = await _client
        .post(
          _endpoint('auth/password-reset/confirm'),
          headers: _headers,
          body: jsonEncode({
            'email': email,
            'code': code,
            'new_password': newPassword,
            'confirm_password': confirmPassword,
          }),
        )
        .timeout(_timeout);
    _decodeResponse(response);
  }

  Future<Map<String, dynamic>> login({
    required String studentCode,
    required String password,
  }) async {
    final tokenResponse = await _client
        .post(
          _endpoint('auth/login'),
          headers: _headers,
          body: jsonEncode({
            'username': studentCode,
            'password': password,
          }),
        )
        .timeout(_timeout);
    final tokens = _decodeResponse(tokenResponse);
    if (tokens is! Map<String, dynamic> ||
        tokens['access'] is! String ||
        tokens['refresh'] is! String) {
      throw const ApiException('Серверээс нэвтрэх токен буруу ирлээ.');
    }

    _accessToken = tokens['access'] as String;
    _refreshToken = tokens['refresh'] as String;
    var profileResponse = await _client
        .get(
          _endpoint('auth/me'),
          headers: _headers,
        )
        .timeout(_timeout);

    if (profileResponse.statusCode == 401 && await _refreshAccessToken()) {
      profileResponse = await _client
          .get(
            _endpoint('auth/me'),
            headers: _headers,
          )
          .timeout(_timeout);
    }

    final profile = _decodeResponse(profileResponse);
    if (profile is! Map<String, dynamic>) {
      throw const ApiException('Хэрэглэгчийн мэдээллийн формат буруу байна.');
    }
    return profile;
  }

  Future<bool> _refreshAccessToken() async {
    final refreshToken = _refreshToken;
    if (refreshToken == null) return false;

    final response = await _client
        .post(
          _endpoint('auth/token/refresh'),
          headers: const {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({'refresh': refreshToken}),
        )
        .timeout(_timeout);
    if (response.statusCode != 200) return false;

    final tokens = _decodeResponse(response);
    if (tokens is! Map<String, dynamic> || tokens['access'] is! String) {
      throw const ApiException('Серверээс шинэ токен буруу ирлээ.');
    }
    _accessToken = tokens['access'] as String;
    if (tokens['refresh'] is String) {
      _refreshToken = tokens['refresh'] as String;
    }
    return true;
  }

  void clearSession() {
    _accessToken = null;
    _refreshToken = null;
  }

  Future<List<Map<String, dynamic>>> fetchCategories() async {
    final response =
        await _client.get(_endpoint('categories')).timeout(_timeout);
    final data = _decodeResponse(response);
    if (data is! List) {
      throw const ApiException('Ангиллын өгөгдөл буруу форматтай байна.');
    }
    return data.cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> fetchItems() async {
    final response = await _authenticatedGet(_endpoint('items'));
    final data = _decodeResponse(response);
    final results = data is List
        ? data
        : data is Map<String, dynamic>
            ? data['results']
            : null;
    if (results is! List) {
      throw const ApiException('Зарын өгөгдөл буруу форматтай байна.');
    }
    return results.cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> fetchMyTuitionBalances() async {
    var response = await _client
        .get(_endpoint('auth/payments/me'), headers: _headers)
        .timeout(_timeout);
    if (response.statusCode == 401 && await _refreshAccessToken()) {
      response = await _client
          .get(_endpoint('auth/payments/me'), headers: _headers)
          .timeout(_timeout);
    }
    final data = _decodeResponse(response);
    if (data is! List || data.any((item) => item is! Map<String, dynamic>)) {
      throw const ApiException('Төлбөрийн мэдээллийн формат буруу байна.');
    }
    return data.cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> toggleItemFavorite(int itemId) async {
    final response = await _authenticatedPost(
      _endpoint('items/$itemId/favorite'),
      const {},
    );
    final data = _decodeResponse(response);
    if (data is! Map<String, dynamic> || data['is_favorite'] is! bool) {
      throw const ApiException('Хадгалсан зарын хариу буруу форматтай байна.');
    }
    return data;
  }

  Future<List<Map<String, dynamic>>> fetchPosts() async {
    final response = await _authenticatedGet(_endpoint('posts'));
    final data = _decodeResponse(response);
    final results = data is List
        ? data
        : data is Map<String, dynamic>
            ? data['results']
            : null;
    if (results is! List) {
      throw const ApiException('Самбарын нийтлэлийн формат буруу байна.');
    }
    return results.cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> fetchSuggestions() async {
    final response = await _authenticatedGet(_endpoint('suggestions'));
    final data = _decodeResponse(response);
    final results = data is List
        ? data
        : data is Map<String, dynamic>
            ? data['results']
            : null;
    if (results is! List) {
      throw const ApiException('Саналын өгөгдлийн формат буруу байна.');
    }
    return results.cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> createSuggestion(String text) async {
    final response = await _authenticatedPost(
      _endpoint('suggestions'),
      {'text': text},
    );
    final data = _decodeResponse(response);
    if (data is! Map<String, dynamic>) {
      throw const ApiException('Санал хадгалсан хариу буруу форматтай байна.');
    }
    return data;
  }

  Future<Map<String, dynamic>> togglePostLike(int postId) async {
    final response = await _authenticatedPost(
      _endpoint('posts/$postId/like'),
      const {},
    );
    final data = _decodeResponse(response);
    if (data is! Map<String, dynamic>) {
      throw const ApiException('Like-ийн хариу буруу форматтай байна.');
    }
    return data;
  }

  Future<Map<String, dynamic>> addPostComment({
    required int postId,
    required String text,
  }) async {
    final response = await _authenticatedPost(
      _endpoint('posts/$postId/comments'),
      {'text': text},
    );
    final data = _decodeResponse(response);
    if (data is! Map<String, dynamic>) {
      throw const ApiException('Сэтгэгдлийн хариу буруу форматтай байна.');
    }
    return data;
  }

  Future<List<Map<String, dynamic>>> fetchNotifications() async {
    final response = await _authenticatedGet(_endpoint('notifications'));
    final data = _decodeResponse(response);
    final results = data is List
        ? data
        : data is Map<String, dynamic>
            ? data['results']
            : null;
    if (results is! List) {
      throw const ApiException('Мэдэгдлийн формат буруу байна.');
    }
    return results.cast<Map<String, dynamic>>();
  }

  Future<Set<String>> sendPresenceHeartbeat() async {
    final response = await _authenticatedPost(
      _endpoint('auth/presence'),
      const {},
    );
    final data = _decodeResponse(response);
    if (data is! Map<String, dynamic> || data['online_codes'] is! List) {
      throw const ApiException('Идэвхийн төлөвийн формат буруу байна.');
    }
    return (data['online_codes'] as List).whereType<String>().toSet();
  }

  Future<List<Map<String, dynamic>>> searchStudents(String query) async {
    final response = await _authenticatedGet(
      _endpoint('auth/students', {'search': query}),
    );
    final data = _decodeResponse(response);
    if (data is! List) {
      throw const ApiException('Оюутны хайлтын үр дүн буруу форматтай байна.');
    }
    return data.cast<Map<String, dynamic>>();
  }

  Future<Map<String, String>> fetchSchoolInfo(String question) async {
    final response = await _client
        .get(
          _endpoint('auth/school-info', {'q': question}),
          headers: _headers,
        )
        .timeout(_timeout);
    final data = _decodeResponse(response);
    if (data is! Map<String, dynamic> ||
        data['answer'] is! String ||
        data['source_url'] is! String) {
      throw const ApiException('Сургуулийн мэдээллийн формат буруу байна.');
    }
    return {
      'answer': data['answer'] as String,
      'source_url': data['source_url'] as String,
    };
  }

  Future<void> markNotificationsRead() async {
    final response = await _authenticatedPost(
      _endpoint('notifications/mark_read'),
      const {},
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      _decodeResponse(response);
    }
  }

  Future<Map<String, dynamic>> createPost({
    required String text,
    required String category,
    Uint8List? image,
  }) async {
    final response = await _sendMultipart(() {
      final request = _authenticatedMultipart('posts');
      request.fields.addAll({'text': text, 'category': category});
      if (image != null) {
        request.files.add(
          http.MultipartFile.fromBytes('image', image, filename: 'post.jpg'),
        );
      }
      return request;
    });
    final data = _decodeResponse(response);
    if (data is! Map<String, dynamic>) {
      throw const ApiException('Шинэ нийтлэлийн хариу буруу форматтай байна.');
    }
    return data;
  }

  Future<Map<String, dynamic>> updatePost({
    required int postId,
    required String text,
  }) async {
    final response = await _authenticatedPatch(
      _endpoint('posts/$postId'),
      {'text': text},
    );
    final data = _decodeResponse(response);
    if (data is! Map<String, dynamic>) {
      throw const ApiException('Зассан постын хариу буруу форматтай байна.');
    }
    return data;
  }

  Future<void> deletePost(int postId) async {
    final response = await _authenticatedDelete(_endpoint('posts/$postId'));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      _decodeResponse(response);
    }
  }

  Future<List<Map<String, dynamic>>> fetchConversations() async {
    final response =
        await _authenticatedGet(_endpoint('messages/conversations'));
    final data = _decodeResponse(response);
    if (data is! List) {
      throw const ApiException('Чатын жагсаалтын формат буруу байна.');
    }
    return data.cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> fetchMessages(String otherCode) async {
    final response = await _authenticatedGet(
      _endpoint('messages', {'with': otherCode}),
    );
    final data = _decodeResponse(response);
    if (data is! List) {
      throw const ApiException('Мессежийн формат буруу байна.');
    }
    return data.cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> sendMessage({
    required String recipientCode,
    required String text,
  }) async {
    final response = await _authenticatedPost(
      _endpoint('messages'),
      {'recipient_code': recipientCode, 'text': text},
    );
    final data = _decodeResponse(response);
    if (data is! Map<String, dynamic>) {
      throw const ApiException('Мессежийн хариу буруу форматтай байна.');
    }
    return data;
  }

  Future<Map<String, dynamic>> updateProfileImage(Uint8List image) async {
    final response = await _sendMultipart(() {
      final request = _authenticatedMultipart('auth/me', method: 'PATCH');
      request.files.add(
        http.MultipartFile.fromBytes('image', image, filename: 'profile.jpg'),
      );
      return request;
    });
    final data = _decodeResponse(response);
    if (data is! Map<String, dynamic>) {
      throw const ApiException('Профайлын зураг хадгалсан хариу буруу байна.');
    }
    return data;
  }

  Future<Map<String, dynamic>> updateProfile({
    required String firstName,
    required String lastName,
    required String department,
    required String course,
    required String bio,
    Uint8List? image,
  }) async {
    final response = await _sendMultipart(() {
      final request = _authenticatedMultipart('auth/me', method: 'PATCH');
      request.fields.addAll({
        'first_name': firstName,
        'last_name': lastName,
        'department': department,
        'course': course,
        'bio': bio,
      });
      if (image != null && image.isNotEmpty) {
        request.files.add(
          http.MultipartFile.fromBytes(
            'image',
            image,
            filename: 'profile.jpg',
          ),
        );
      }
      return request;
    });
    final data = _decodeResponse(response);
    if (data is! Map<String, dynamic>) {
      throw const ApiException(
          'Профайлын мэдээлэл хадгалсан хариу буруу байна.');
    }
    return data;
  }

  Future<Map<String, dynamic>> createItem({
    required String title,
    required String description,
    required String price,
    required String kind,
    required String ownerName,
    required int categoryId,
  }) async {
    final response = await _authenticatedPost(
      _endpoint('items'),
      {
        'title': title,
        'description': description,
        'price': price,
        'kind': kind,
        'owner_name': ownerName,
        'category': '$categoryId',
        'location': '',
        'phone': '',
      },
    );
    final data = _decodeResponse(response);
    if (data is! Map<String, dynamic>) {
      throw const ApiException('Шинэ зарын хариу буруу форматтай байна.');
    }
    return data;
  }

  Future<String?> tryUploadItemImage(int itemId, Uint8List image) async {
    try {
      final response = await _sendMultipart(() {
        final request = _authenticatedMultipart(
          'items/$itemId',
          method: 'PATCH',
        );
        request.files.add(
          http.MultipartFile.fromBytes(
            'image',
            image,
            filename: 'listing.jpg',
          ),
        );
        return request;
      });
      final data = _decodeResponse(response);
      if (data is! Map<String, dynamic>) {
        return 'Зургийн серверийн хариу буруу форматтай байна.';
      }
      return null;
    } on ApiException catch (error) {
      return error.message;
    } on TimeoutException {
      return 'Зураг илгээх хугацаа дууслаа.';
    } on http.ClientException {
      return 'Зураг илгээх үед сүлжээний алдаа гарлаа.';
    }
  }

  http.MultipartRequest _authenticatedMultipart(
    String path, {
    String method = 'POST',
  }) {
    final request = http.MultipartRequest(method, _endpoint(path));
    request.headers.addAll({
      'Accept': 'application/json',
      if (_accessToken != null) 'Authorization': 'Bearer $_accessToken',
    });
    return request;
  }

  Future<http.Response> _sendMultipart(
    http.MultipartRequest Function() createRequest,
  ) async {
    var streamed = await _client.send(createRequest()).timeout(_timeout);
    var response = await http.Response.fromStream(streamed);
    if (response.statusCode == 401 && await _refreshAccessToken()) {
      streamed = await _client.send(createRequest()).timeout(_timeout);
      response = await http.Response.fromStream(streamed);
    }
    return response;
  }

  Future<http.Response> _authenticatedGet(Uri uri) async {
    var response = await _client.get(uri, headers: _headers).timeout(_timeout);
    if (response.statusCode == 401 && await _refreshAccessToken()) {
      response = await _client.get(uri, headers: _headers).timeout(_timeout);
    }
    return response;
  }

  Future<http.Response> _authenticatedPost(
    Uri uri,
    Map<String, String> body,
  ) async {
    var response = await _client
        .post(uri, headers: _headers, body: jsonEncode(body))
        .timeout(_timeout);
    if (response.statusCode == 401 && await _refreshAccessToken()) {
      response = await _client
          .post(uri, headers: _headers, body: jsonEncode(body))
          .timeout(_timeout);
    }
    return response;
  }

  Future<http.Response> _authenticatedPatch(
    Uri uri,
    Map<String, dynamic> body,
  ) async {
    var response = await _client
        .patch(uri, headers: _headers, body: jsonEncode(body))
        .timeout(_timeout);
    if (response.statusCode == 401 && await _refreshAccessToken()) {
      response = await _client
          .patch(uri, headers: _headers, body: jsonEncode(body))
          .timeout(_timeout);
    }
    return response;
  }

  Future<void> deleteItem(int id) async {
    final response = await _authenticatedDelete(_endpoint('items/$id'));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      _decodeResponse(response);
    }
  }

  Future<http.Response> _authenticatedDelete(Uri uri) async {
    var response =
        await _client.delete(uri, headers: _headers).timeout(_timeout);
    if (response.statusCode == 401 && await _refreshAccessToken()) {
      response = await _client.delete(uri, headers: _headers).timeout(_timeout);
    }
    return response;
  }

  dynamic _decodeResponse(http.Response response) {
    dynamic data;
    if (response.body.isNotEmpty) {
      try {
        data = jsonDecode(utf8.decode(response.bodyBytes));
      } on FormatException {
        data = response.body;
      }
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final contentType = response.headers['content-type']?.toLowerCase() ?? '';
      final isHtmlError = contentType.contains('text/html') ||
          data is String &&
              RegExp(
                r'^\s*<(?:!doctype\s+html|html\b)',
                caseSensitive: false,
              ).hasMatch(data);
      if (isHtmlError) {
        throw ApiException(
          'Серверт түр хугацаанд алдаа гарлаа '
          '(HTTP ${response.statusCode}). Дараа дахин оролдоно уу.',
        );
      }
      if (data is Map<String, dynamic>) {
        final detail = data['detail'];
        if (detail is String && detail.trim().isNotEmpty) {
          throw ApiException(detail.trim());
        }

        final fieldLabels = <String, String>{
          'student_code': 'Оюутны код',
          'email': 'Имэйл',
          'phone_number': 'Утасны дугаар',
          'password': 'Нууц үг',
          'confirm_password': 'Нууц үг давтах',
          'non_field_errors': 'Бүртгэл',
          'detail': 'Алдаа',
        };
        final messages = <String>[];
        data.forEach((field, value) {
          final label = fieldLabels[field] ?? field;
          if (value is List) {
            for (final item in value) {
              if (item is String && item.trim().isNotEmpty) {
                messages.add('$label: ${item.trim()}');
              }
            }
          } else if (value is String && value.trim().isNotEmpty) {
            messages.add('$label: ${value.trim()}');
          }
        });
        if (messages.isNotEmpty) {
          throw ApiException(messages.join('\n'));
        }
      }
      if (response.statusCode == 401) {
        throw const ApiException(
          'Оюутны код, имэйл эсвэл нууц үг буруу байна.',
        );
      }
      throw ApiException(
        'Серверт түр хугацаанд алдаа гарлаа '
        '(HTTP ${response.statusCode}). Дараа дахин оролдоно уу.',
      );
    }
    return data;
  }
}
