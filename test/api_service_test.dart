import 'dart:convert';
import 'dart:typed_data';

import 'package:campus_hub/api_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('login gets the authenticated student profile', () async {
    final requests = <http.Request>[];
    final client = MockClient((request) async {
      requests.add(request);
      if (request.url.path.endsWith('/api/auth/login/')) {
        return http.Response(
          jsonEncode({'access': 'access-token', 'refresh': 'refresh-token'}),
          200,
                );
      }
      if (request.url.path.endsWith('/api/auth/me/')) {
        return http.Response.bytes(
          utf8.encode(
            jsonEncode({
              'student_code': 'STU24001',
              'first_name': 'Оюутан',
              'last_name': 'Бат',
              'department': 'Програм хангамж',
            }),
          ),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      return http.Response('Not found', 404);
    });
    final service = ApiService(client: client);

    final profile = await service.login(
      studentCode: 'STU24001',
      password: 'SafeCampus!2401',
    );

    expect(profile['student_code'], 'STU24001');
    expect(jsonDecode(requests.first.body)['username'], 'STU24001');
    expect(requests.last.headers['authorization'], 'Bearer access-token');
  });

  test('registration sends student profile fields to Campus API', () async {
    late http.Request request;
    final client = MockClient((incoming) async {
      request = incoming;
      return http.Response(jsonEncode({'id': 1}), 201);
    });
    final service = ApiService(client: client);

    await service.registerStudent(
      lastName: 'Бат',
      firstName: 'Оюутан',
      studentCode: 'STU24001',
      phoneNumber: '99112233',
      email: 'student@example.com',
      password: 'SafeCampus!2401',
      confirmPassword: 'SafeCampus!2401',
      course: '2-р курс',
      department: 'Програм хангамж',
    );

    final body = jsonDecode(request.body) as Map<String, dynamic>;
    expect(request.url.origin, 'https://campus-hub-api-unpm.onrender.com');
    expect(request.url.path, endsWith('/api/auth/register/'));
    expect(body['student_code'], 'STU24001');
    expect(body['phone_number'], '99112233');
    expect(body['confirm_password'], 'SafeCampus!2401');
    expect(body['course'], '2-р курс');
    expect(body['department'], 'Програм хангамж');
  });

  test('email verification sends the 6-digit code', () async {
    late http.Request request;
    final client = MockClient((incoming) async {
      request = incoming;
      return http.Response.bytes(
        utf8.encode(
          jsonEncode({'detail': 'Имэйл амжилттай баталгаажлаа.'}),
        ),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });
    final service = ApiService(client: client);

    await service.verifyEmail(
      email: 'student@example.com',
      code: '123456',
    );

    expect(request.url.path, endsWith('/api/auth/verify-email/'));
    expect(
      jsonDecode(request.body),
      {'email': 'student@example.com', 'code': '123456'},
    );
  });

  test('resending verification email uses the auth endpoint', () async {
    late http.Request request;
    final client = MockClient((incoming) async {
      request = incoming;
      return http.Response.bytes(
        utf8.encode(
          jsonEncode({'detail': 'Шинэ баталгаажуулах код илгээлээ.'}),
        ),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });
    final service = ApiService(client: client);

    await service.resendVerificationEmail(email: 'student@example.com');

    expect(
      request.url.path,
      endsWith('/api/auth/resend-verification/'),
    );
  });

  test('registration validation errors are shown as clean field messages',
      () async {
    final client = MockClient((request) async {
      return http.Response(
        jsonEncode({
          'student_code': ['Энэ оюутны код бүртгэлтэй байна.'],
          'confirm_password': ['Нууц үг таарахгүй байна.'],
        }),
        400,
        headers: {'content-type': 'application/json'},
      );
    });
    final service = ApiService(client: client);

    await expectLater(
      service.registerStudent(
        lastName: 'Бат',
        firstName: 'Оюутан',
        studentCode: 'STU24001',
        phoneNumber: '99112233',
        email: 'student@example.com',
        password: 'SafeCampus!2401',
        confirmPassword: 'DifferentPass123',
        course: '2-р курс',
        department: 'Програм хангамж',
      ),
      throwsA(
        isA<ApiException>().having(
          (error) => error.message,
          'message',
          'Оюутны код: Энэ оюутны код бүртгэлтэй байна.\n'
              'Нууц үг давтах: Нууц үг таарахгүй байна.',
        ),
      ),
    );
  });

  test('invalid login shows a clean authentication message', () async {
    final client = MockClient((request) async {
      return http.Response(
        jsonEncode({
          'detail': 'Оюутны код, имэйл эсвэл нууц үг буруу байна.',
        }),
        401,
        headers: {'content-type': 'application/json'},
      );
    });

    await expectLater(
      ApiService(client: client).login(
        studentCode: 'STU24001',
        password: 'wrong-password',
      ),
      throwsA(
        isA<ApiException>().having(
          (error) => error.message,
          'message',
          'Оюутны код, имэйл эсвэл нууц үг буруу байна.',
        ),
      ),
    );
  });

  test('creating a post sends it to the API with the login token', () async {
    final requests = <http.Request>[];
    final client = MockClient((request) async {
      requests.add(request);
      if (request.url.path.endsWith('/api/auth/login/')) {
        return http.Response(
          jsonEncode({'access': 'access-token', 'refresh': 'refresh-token'}),
          200,
        );
      }
      if (request.url.path.endsWith('/api/auth/me/')) {
        return http.Response.bytes(
          utf8.encode(
            jsonEncode({
              'student_code': 'STU24001',
              'first_name': 'Оюутан',
              'last_name': 'Бат',
            }),
          ),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      if (request.url.path.endsWith('/api/posts/')) {
        return http.Response.bytes(
          utf8.encode(
            jsonEncode({
              'id': 7,
              'text': 'Хамт бэлдье',
              'category': 'Шалгалт',
            }),
          ),
          201,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      return http.Response('Not found', 404);
    });
    final service = ApiService(client: client);
    await service.login(
      studentCode: 'STU24001',
      password: 'SafeCampus!2401',
    );
    final post = await service.createPost(
      text: 'Хамт бэлдье',
      category: 'Шалгалт',
    );

    final request = requests.last;
    expect(post['id'], 7);
    expect(request.url.path, endsWith('/api/posts/'));
    expect(request.headers['authorization'], 'Bearer access-token');
    expect(request.headers['content-type'], startsWith('multipart/form-data'));
    expect(request.body, contains('Хамт бэлдье'));
    expect(request.body, contains('Шалгалт'));
  });

  test('chat messages are sent and fetched with authentication', () async {
    final requests = <http.Request>[];
    final client = MockClient((request) async {
      requests.add(request);
      if (request.url.path.endsWith('/api/auth/login/')) {
        return http.Response(
          jsonEncode({'access': 'access-token', 'refresh': 'refresh-token'}),
          200,
        );
      }
      if (request.method == 'GET' &&
          request.url.path.endsWith('/api/auth/me/')) {
        return http.Response.bytes(
          utf8.encode(
            jsonEncode({
              'student_code': 'STU24001',
              'first_name': 'Оюутан',
              'last_name': 'Бат',
            }),
          ),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      if (request.method == 'POST' &&
          request.url.path.endsWith('/api/messages/')) {
        return http.Response.bytes(
          utf8.encode(
            jsonEncode({
              'id': 1,
              'sender_code': 'STU24001',
              'recipient_code': 'STU24002',
              'text': 'Сайн уу',
            }),
          ),
          201,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      if (request.url.path.endsWith('/api/messages/conversations/')) {
        return http.Response.bytes(
          utf8.encode(
            jsonEncode([
              {
                'student_code': 'STU24002',
                'name': 'Нөгөө Оюутан',
                'last_message': 'Сайн уу',
              },
            ]),
          ),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      if (request.url.path.endsWith('/api/messages/')) {
        return http.Response.bytes(utf8.encode('[]'), 200);
      }
      return http.Response('Not found', 404);
    });
    final service = ApiService(client: client);
    await service.login(
      studentCode: 'STU24001',
      password: 'SafeCampus!2401',
    );

    final sent = await service.sendMessage(
      recipientCode: 'STU24002',
      text: 'Сайн уу',
    );
    final conversations = await service.fetchConversations();
    final messages = await service.fetchMessages('STU24002');

    expect(sent['id'], 1);
    expect(conversations.single['student_code'], 'STU24002');
    expect(messages, isEmpty);
    final messageRequest = requests.firstWhere(
      (request) =>
          request.method == 'POST' &&
          request.url.path.endsWith('/api/messages/'),
    );
    expect(messageRequest.headers['authorization'], 'Bearer access-token');
    expect(
      jsonDecode(messageRequest.body)['recipient_code'],
      'STU24002',
    );
    expect(
      requests.last.url.queryParameters['with'],
      'STU24002',
    );
  });

  test('profile image uploads use the authenticated multipart endpoint',
      () async {
    final requests = <http.Request>[];
    final client = MockClient((request) async {
      requests.add(request);
      if (request.url.path.endsWith('/api/auth/login/')) {
        return http.Response(
          jsonEncode({'access': 'access-token', 'refresh': 'refresh-token'}),
          200,
        );
      }
      if (request.method == 'GET' &&
          request.url.path.endsWith('/api/auth/me/')) {
        return http.Response(
          jsonEncode({'student_code': 'STU24001'}),
          200,
        );
      }
      if (request.method == 'PATCH' &&
          request.url.path.endsWith('/api/auth/me/')) {
        return http.Response(
          jsonEncode({
            'student_code': 'STU24001',
            'image': 'http://127.0.0.1:8000/media/profiles/profile.png',
          }),
          200,
        );
      }
      return http.Response('Not found', 404);
    });
    final service = ApiService(client: client);
    await service.login(
      studentCode: 'STU24001',
      password: 'SafeCampus!2401',
    );

    final profile =
        await service.updateProfileImage(Uint8List.fromList([1, 2]));
    final request = requests.last;

    expect(request.method, 'PATCH');
    expect(request.url.path, endsWith('/api/auth/me/'));
    expect(request.headers['authorization'], 'Bearer access-token');
    expect(request.body, contains('profile.jpg'));
    expect(profile['image'], contains('/media/profiles/'));
  });

  test('profile details save through the authenticated endpoint', () async {
    final requests = <http.Request>[];
    final client = MockClient((request) async {
      requests.add(request);
      if (request.url.path.endsWith('/api/auth/login/')) {
        return http.Response(
          jsonEncode({'access': 'access-token', 'refresh': 'refresh-token'}),
          200,
        );
      }
      if (request.method == 'GET' &&
          request.url.path.endsWith('/api/auth/me/')) {
        return http.Response(
          jsonEncode({'student_code': 'STU24001'}),
          200,
        );
      }
      if (request.method == 'PATCH' &&
          request.url.path.endsWith('/api/auth/me/')) {
        return http.Response(
          jsonEncode({'bio': 'About me'}),
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      return http.Response('Not found', 404);
    });
    final service = ApiService(client: client);
    await service.login(
      studentCode: 'STU24001',
      password: 'SafeCampus!2401',
    );

    await service.updateProfile(
      firstName: 'Оюутан',
      lastName: 'Шинэ',
      department: 'Санхүү, банк',
      course: '3-р курс',
      bio: 'About me',
      image: Uint8List.fromList([1, 2, 3]),
    );

    final request = requests.last;
    expect(request.method, 'PATCH');
    expect(request.url.path, endsWith('/api/auth/me/'));
    expect(request.headers['authorization'], 'Bearer access-token');
    expect(request.body, contains('name="first_name"'));
    expect(request.body, contains('Оюутан'));
    expect(request.body, contains('name="last_name"'));
    expect(request.body, contains('name="department"'));
    expect(request.body, contains('Санхүү, банк'));
    expect(request.body, contains('name="course"'));
    expect(request.body, contains('3-р курс'));
    expect(request.body, contains('name="bio"'));
    expect(request.body, contains('About me'));
    expect(request.body, contains('filename="profile.jpg"'));
  });

  test('listing is created before its optional image is uploaded', () async {
    final requests = <http.Request>[];
    final client = MockClient((request) async {
      requests.add(request);
      if (request.url.path.endsWith('/api/auth/login/')) {
        return http.Response(
          jsonEncode({'access': 'access-token', 'refresh': 'refresh-token'}),
          200,
    );
      }
      if (request.method == 'GET' &&
          request.url.path.endsWith('/api/auth/me/')) {
        return http.Response(
          jsonEncode({'student_code': 'STU24001'}),
          200,
        );
      }
      if (request.method == 'POST' &&
          request.url.path.endsWith('/api/items/')) {
        return http.Response(
          jsonEncode({'id': 42, 'title': 'Test book'}),
          201,
        );
      }
      if (request.method == 'PATCH' &&
          request.url.path.endsWith('/api/items/42/')) {
        return http.Response(
          jsonEncode({'id': 42, 'image': '/media/items/listing.jpg'}),
          200,
        );
      }
      return http.Response('Not found', 404);
    });
    final service = ApiService(client: client);
    await service.login(
      studentCode: 'STU24001',
      password: 'SafeCampus!2401',
    );

    await service.createItem(
      title: 'Test book',
      description: 'Good condition',
      price: '12000',
      kind: 'sell',
      ownerName: 'Test student',
      categoryId: 1,
    );

    final createRequest = requests.lastWhere(
      (request) => request.method == 'POST' &&
          request.url.path.endsWith('/api/items/'),
    );
    expect(createRequest.method, 'POST');
    expect(createRequest.url.path, endsWith('/api/items/'));
    expect(createRequest.headers['authorization'], 'Bearer access-token');
    expect(
      jsonDecode(createRequest.body),
      {
        'title': 'Test book',
        'description': 'Good condition',
        'price': '12000',
        'kind': 'sell',
        'owner_name': 'Test student',
        'category': '1',
        'location': '',
        'phone': '',
      },
    );

    final imageError = await service.tryUploadItemImage(
      42,
      Uint8List.fromList([1, 2, 3]),
    );

    expect(imageError, isNull);
    final imageRequest = requests.last;
    expect(imageRequest.method, 'PATCH');
    expect(imageRequest.url.path, endsWith('/api/items/42/'));
    expect(imageRequest.headers['authorization'], 'Bearer access-token');
    expect(imageRequest.body, contains('filename="listing.jpg"'));
  });

  test('listing image failure reports the HTTP status', () async {
    final client = MockClient((request) async {
      if (request.url.path.endsWith('/api/auth/login/')) {
        return http.Response(
          jsonEncode({'access': 'access-token', 'refresh': 'refresh-token'}),
          200,
        );
      }
      if (request.method == 'GET' &&
          request.url.path.endsWith('/api/auth/me/')) {
        return http.Response(
          jsonEncode({'student_code': 'STU24001'}),
          200,
        );
      }
      return http.Response(
        jsonEncode({'detail': 'Cloudinary upload failed: invalid credentials'}),
        503,
        headers: {'content-type': 'application/json'},
      );
    });
    final service = ApiService(client: client);
    await service.login(
      studentCode: 'STU24001',
      password: 'SafeCampus!2401',
    );

    final imageError = await service.tryUploadItemImage(
      42,
      Uint8List.fromList([1, 2, 3]),
    );

    expect(imageError, contains('Cloudinary upload failed'));
    expect(imageError, isNot(contains('<html>')));
  });

  test('suggestions are fetched and saved through the API', () async {
    final requests = <http.Request>[];
    final client = MockClient((request) async {
      requests.add(request);
      if (request.url.path.endsWith('/api/auth/login/')) {
        return http.Response(
          jsonEncode({'access': 'access-token', 'refresh': 'refresh-token'}),
          200,
        );
      }
      if (request.method == 'GET' &&
          request.url.path.endsWith('/api/auth/me/')) {
        return http.Response(
          jsonEncode({'student_code': 'STU24001'}),
          200,
        );
      }
      if (request.method == 'GET' &&
          request.url.path.endsWith('/api/suggestions/')) {
        return http.Response.bytes(
          utf8.encode(
            jsonEncode([
              {
                'id': 8,
                'text': 'Гэрэлтэй анги',
                'created_at': '2026-12-15',
              },
            ]),
          ),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      if (request.method == 'POST' &&
          request.url.path.endsWith('/api/suggestions/')) {
        return http.Response.bytes(
          utf8.encode(
            jsonEncode({
              'id': 9,
              'text': 'Номын сангийн цагийг сунгах',
              'created_at': '2026-12-15',
            }),
          ),
          201,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      return http.Response('Not found', 404);
    });
    final service = ApiService(client: client);
    await service.login(
      studentCode: 'STU24001',
      password: 'SafeCampus!2401',
    );

    final suggestions = await service.fetchSuggestions();
    final created = await service.createSuggestion(
      'Номын сангийн цагийг сунгах',
    );

    expect(suggestions.single['text'], 'Гэрэлтэй анги');
    expect(created['id'], 9);
    final createRequest = requests.last;
    expect(createRequest.headers['authorization'], 'Bearer access-token');
    expect(
      jsonDecode(createRequest.body),
      {'text': 'Номын сангийн цагийг сунгах'},
    );
  });

  test('post reactions and notifications use authenticated endpoints',
      () async {
    final requests = <http.Request>[];
    final client = MockClient((request) async {
      requests.add(request);
      if (request.url.path.endsWith('/api/auth/login/')) {
        return http.Response(
          jsonEncode({'access': 'access-token', 'refresh': 'refresh-token'}),
          200,
        );
      }
      if (request.method == 'GET' &&
          request.url.path.endsWith('/api/auth/me/')) {
        return http.Response.bytes(
          utf8.encode(jsonEncode({'student_code': 'STU24001'})),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      if (request.method == 'POST' &&
          request.url.path.endsWith('/api/posts/5/like/')) {
        return http.Response(
          jsonEncode({'liked': true, 'like_count': 1}),
          200,
        );
      }
      if (request.method == 'POST' &&
          request.url.path.endsWith('/api/posts/5/comments/')) {
        return http.Response.bytes(
          utf8.encode(
            jsonEncode({
              'id': 12,
              'author_code': 'STU24001',
              'author_name': 'Тест оюутан',
              'text': 'Сайн байна',
            }),
          ),
          201,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      if (request.method == 'GET' &&
          request.url.path.endsWith('/api/notifications/')) {
        return http.Response.bytes(
          utf8.encode(
            jsonEncode([
              {
                'id': 2,
                'kind': 'like',
                'text': 'Таалагдлаа',
                'actor_code': 'STU24002',
                'actor_name': 'Нөгөө оюутан',
                'is_read': false,
              },
            ]),
          ),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      if (request.method == 'POST' &&
          request.url.path.endsWith('/api/notifications/mark_read/')) {
        return http.Response('', 204);
      }
      return http.Response('Not found', 404);
    });
    final service = ApiService(client: client);
    await service.login(
      studentCode: 'STU24001',
      password: 'SafeCampus!2401',
    );

    final like = await service.togglePostLike(5);
    final comment = await service.addPostComment(postId: 5, text: 'Сайн байна');
    final notifications = await service.fetchNotifications();
    await service.markNotificationsRead();

    expect(like['liked'], isTrue);
    expect(comment['text'], 'Сайн байна');
    expect(notifications.single['kind'], 'like');
    expect(
      requests
          .firstWhere(
            (request) => request.url.path.endsWith('/api/posts/5/like/'),
          )
          .headers['authorization'],
      'Bearer access-token',
    );
    expect(
      requests.any(
        (request) => request.url.path.endsWith('/notifications/mark_read/'),
      ),
      isTrue,
    );
  });

  test('presence heartbeat returns active student codes', () async {
    final requests = <http.Request>[];
    final client = MockClient((request) async {
      requests.add(request);
      if (request.url.path.endsWith('/api/auth/login/')) {
        return http.Response(
          jsonEncode({'access': 'access-token', 'refresh': 'refresh-token'}),
          200,
        );
      }
      if (request.method == 'GET' &&
          request.url.path.endsWith('/api/auth/me/')) {
        return http.Response(
          jsonEncode({'student_code': 'STU24001'}),
          200,
        );
      }
      if (request.method == 'POST' &&
          request.url.path.endsWith('/api/auth/presence/')) {
        return http.Response(
          jsonEncode({
            'online_codes': ['STU24001', 'STU24002']
          }),
          200,
        );
      }
      return http.Response('Not found', 404);
    });
    final service = ApiService(client: client);
    await service.login(
      studentCode: 'STU24001',
      password: 'SafeCampus!2401',
    );

    final onlineCodes = await service.sendPresenceHeartbeat();

    expect(onlineCodes, containsAll(['STU24001', 'STU24002']));
    final heartbeat = requests.last;
    expect(heartbeat.method, 'POST');
    expect(heartbeat.headers['authorization'], 'Bearer access-token');
  });

  test('student search queries the authenticated directory', () async {
    final requests = <http.Request>[];
    final client = MockClient((request) async {
      requests.add(request);
      if (request.url.path.endsWith('/api/auth/login/')) {
        return http.Response(
          jsonEncode({'access': 'access-token', 'refresh': 'refresh-token'}),
          200,
        );
      }
      if (request.method == 'GET' &&
          request.url.path.endsWith('/api/auth/me/')) {
        return http.Response(
          jsonEncode({'student_code': 'STU24001'}),
          200,
        );
      }
      if (request.method == 'GET' &&
          request.url.path.endsWith('/api/auth/students/')) {
        return http.Response.bytes(
          utf8.encode(
            jsonEncode([
              {
                'student_code': 'STU24002',
                'name': 'Blue Sky',
                'department': 'Програм хангамж',
                'course': '2-р курс',
                'is_online': true,
              },
            ]),
          ),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      return http.Response('Not found', 404);
    });
    final service = ApiService(client: client);
    await service.login(
      studentCode: 'STU24001',
      password: 'SafeCampus!2401',
    );

    final students = await service.searchStudents('Sky Blue');

    expect(students.single['student_code'], 'STU24002');
    final request = requests.last;
    expect(request.url.queryParameters['search'], 'Sky Blue');
    expect(request.headers['authorization'], 'Bearer access-token');
  });

  test('toggling a saved listing uses the authenticated endpoint', () async {
    final requests = <http.Request>[];
    final client = MockClient((request) async {
      requests.add(request);
      if (request.url.path.endsWith('/api/auth/login/')) {
        return http.Response(
          jsonEncode({'access': 'access-token', 'refresh': 'refresh-token'}),
          200,
        );
      }
      if (request.method == 'GET' &&
          request.url.path.endsWith('/api/auth/me/')) {
        return http.Response(
          jsonEncode({'student_code': 'STU24001'}),
          200,
        );
      }
      if (request.method == 'POST' &&
          request.url.path.endsWith('/api/items/12/favorite/')) {
        return http.Response(
          jsonEncode({'is_favorite': true}),
          200,
        );
      }
      return http.Response('Not found', 404);
    });
    final service = ApiService(client: client);
    await service.login(
      studentCode: 'STU24001',
      password: 'SafeCampus!2401',
    );

    final result = await service.toggleItemFavorite(12);

    expect(result['is_favorite'], isTrue);
    expect(requests.last.url.path, endsWith('/api/items/12/favorite/'));
    expect(requests.last.headers['authorization'], 'Bearer access-token');
  });
  test('tuition request uses the authenticated endpoint and parses balances',
      () async {
    final requests = <http.Request>[];
    final client = MockClient((request) async {
      requests.add(request);
      if (request.url.path.endsWith('/api/auth/login/')) {
        return http.Response(
          jsonEncode({'access': 'access-token', 'refresh': 'refresh-token'}),
          200,
        );
      }
      if (request.url.path.endsWith('/api/auth/me/')) {
        return http.Response(
          jsonEncode({'student_code': 'STU24001'}),
          200,
        );
      }
      if (request.url.path.endsWith('/api/auth/payments/me/')) {
        return http.Response.bytes(
          utf8.encode(
            jsonEncode([
              {
                'academic_year': '2026-2027',
                'semester_label': '1-р улирал',
                'total_amount': '2500000.00',
                'paid_amount': '1000000.00',
                'remaining_amount': '1500000.00',
                'due_date': '2026-09-01',
              }
            ]),
          ),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      return http.Response('Not found', 404);
    });
    final service = ApiService(client: client);
    await service.login(
      studentCode: 'STU24001',
      password: 'SafeCampus!2401',
    );

    final balances = await service.fetchMyTuitionBalances();

    expect(requests.last.url.path, endsWith('/api/auth/payments/me/'));
    expect(requests.last.headers['authorization'], 'Bearer access-token');
    expect(balances.single['remaining_amount'], '1500000.00');
  });

  test('school info request returns the official source', () async {
    late http.Request request;
    final service = ApiService(
      client: MockClient((incoming) async {
        request = incoming;
        return http.Response(
          jsonEncode({
            'answer': 'Сургалтын төлбөр хөтөлбөр бүрээр өөр байна.',
            'source_url': 'https://mandakh.edu.mn/usuult-hariult',
            'source_title': 'Албан ёсны асуулт, хариулт',
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }),
    );

    final result = await service.fetchSchoolInfo('Сургалтын төлбөр хэд вэ?');

    expect(request.url.path, endsWith('/api/auth/school-info/'));
    expect(request.url.queryParameters['q'], 'Сургалтын төлбөр хэд вэ?');
    expect(result['answer'], contains('хөтөлбөр бүрээр'));
    expect(result['source_url'], startsWith('https://mandakh.edu.mn/'));
  });

  test('HTML server errors do not leak into API error messages', () async {
    final service = ApiService(
      client: MockClient(
        (_) async => http.Response(
          '<!doctype html><html><h1>Server Error (500)</h1></html>',
          500,
          headers: {'content-type': 'text/html; charset=utf-8'},
        ),
      ),
    );

    await expectLater(
      service.fetchMyTuitionBalances(),
      throwsA(
        isA<ApiException>()
            .having(
              (error) => error.message,
              'message',
              'Серверт түр хугацаанд алдаа гарлаа '
                  '(HTTP 500). Дараа дахин оролдоно уу.',
            )
            .having(
              (error) => error.message,
              'message',
              isNot(contains('<html>')),
            ),
      ),
    );
  });
}
