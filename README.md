# Campus Hub — Flutter

Оюутны солилцоо, мэдээллийн апп (дарсны өнгө, оюутны кодоор нэвтрэх, зураг оруулах).

## Ажиллуулах

Flutter болон Python суулгасан байна.

1. Backend-ийг асаана:
   ```powershell
   cd backend
   python -m pip install -r requirements.txt
   python manage.py migrate
   $env:DEBUG = "true"
   python manage.py runserver 0.0.0.0:8000
   ```
   `$env:DEBUG = "true"`-г зөвхөн локал хөгжүүлэлтийн сервер асаахдаа, runserver-ээс өмнө серверийнхээ terminal дээр ажиллуулна. Энэ нь `backend/media/` дахь зурагнуудыг локалд үзүүлэхэд хэрэгтэй; production дээр `DEBUG`-г `false` байлгаж, зурагт тусгай static/media storage ашиглана. Шинэ оюутны эрхийг аппын **Бүртгүүлэх** хэсгээс үүсгэнэ.
2. Өөр terminal дээр Flutter-ийг асаана:
   ```powershell
   flutter pub get
   flutter run -d chrome --dart-define=API_BASE_URL=http://127.0.0.1:8000/api
   ```
   Android emulator-аас локал backend ашиглахдаа `http://10.0.2.2:8000/api` хаягийг `API_BASE_URL`-д өгнө.
3. Бодит Android утсан дээр Render backend-ийг ашиглахдаа:
   ```powershell
   flutter run --dart-define=API_BASE_URL=https://campus-hub-api-unpm.onrender.com/api
   flutter build apk --release --dart-define=API_BASE_URL=https://campus-hub-api-unpm.onrender.com/api
   ```
   Гарсан APK-г утсандаа суулгана. Render-ийн backend URL өөр бол дээрх хаягийг өөрийн API service-ийн URL-аар солино. Бодит утаснаас локал backend рүү холбохдоо PC-ийн LAN IP-г ашиглан, Django-ийн `ALLOWED_HOSTS` орчинд нэмнэ.
4. iOS: `ios/Runner/Info.plist` дотор `NSPhotoLibraryUsageDescription` байна.

## Render дээр үнэгүй туршиж байрлуулах

Үндсэн repository-ийн root дахь `render.yaml`-ийг ашиглан Render Dashboard дээр **New → Blueprint** сонгоод `Gantigg/campus` repository, `main` branch-ийг холбоно. Blueprint нь Flutter Web static site болон Django API үүсгэнэ. Утаснаас static site-ийн `onrender.com` холбоосыг нээнэ.

Үнэгүй үйлчилгээний өгөгдөл хадгалалт:

- Render Free web service 15 минут хүсэлтгүй үед унтарч, дараагийн хүсэлт дээр дахин асахад ойролцоогоор нэг минут зарцуулж болно. Апп серверийн cold start-д 90 секунд хүртэл хүлээнэ.
- Render Free Postgres 30 хоногийн дараа дуусдаг тул энэ тохиргоо гаднын Neon Free Postgres ашиглана. Neon-оос PostgreSQL connection string авч Render Blueprint-ийн `DATABASE_URL` хувьсагчид оруулна.
- Render Free service-ийн локал диск түр байдаг тул зураг хадгалахад Cloudinary Free ашиглана. Cloudinary-ийн бүтэн `CLOUDINARY_URL` (`cloudinary://API_KEY:API_SECRET@CLOUD_NAME` хэлбэртэй)-ийг `campus-hub-api` service-ийн Environment-д оруулж deploy хийнэ. Утгыг GitHub-д бүү commit хий.
- Бүртгэлийн баталгаажуулах имэйлд Brevo API ашиглана. Өөрийн domain байхгүй байсан ч Brevo-д sender email-ээ нэмээд тухайн хаяг руу ирсэн баталгаажуулах кодоор баталгаажуулж болно. Sender domain-ээ DNS-ээр баталгаажуулаагүй үед хүргэлтэд анхааруулга гарч болзошгүй. Brevo API түлхүүр (`BREVO_API_KEY`) болон баталгаажуулсан sender хаяг (`DEFAULT_FROM_EMAIL`)-ийг Render-ийн нууц environment variables-д оруулна. API түлхүүрийг GitHub-д бүү commit хий.

Blueprint тохируулах үед `DATABASE_URL`, `CLOUDINARY_URL`, `BREVO_API_KEY`, `DEFAULT_FROM_EMAIL`-ийг бөглөж, deployment log-д build/start амжилттай болсныг шалгана. Brevo API нь HTTPS ашигладаг тул Render Free-ийн SMTP холболтын хязгаарлалтаас хамаарахгүй. Үнэгүй хувилбар туршилт, жижиг хэрэглээнд зориулагдсан; Render-ийн 15 минутын унтралт, Neon/Cloudinary/Brevo-ийн үнэгүй хэрэглээний хязгаарыг тооцоолно.

## Өгөгдөл ба API

Зар, самбарын нийтлэл, профайлын зураг болон чат Django backend-д хадгалагдана. Локал хөгжүүлэлтийн үед зураг `backend/media/` хавтаст байна; production орчинд `CLOUDINARY_URL` тохируулсан бол Cloudinary-д хадгалагдана.

- `GET/POST /api/items/`
- `DELETE /api/items/<id>/`
- `GET /api/categories/`
- `GET/POST /api/posts/` — нийтлэхэд JWT шаардлагатай
- `POST /api/posts/<id>/like/` — like/unlike; JWT шаардлагатай
- `GET/POST /api/posts/<id>/comments/` — сэтгэгдэл унших/бичих; бичихэд JWT шаардлагатай
- `GET /api/messages/?with=<оюутны-код>` — хоёр талын чат
- `POST /api/messages/` — `recipient_code`, `text`; JWT шаардлагатай
- `GET /api/messages/conversations/` — нэвтэрсэн оюутны чатууд
- `GET /api/notifications/` — тухайн оюутны мэдэгдлүүд
- `POST /api/notifications/mark_read/` — мэдэгдлүүдийг уншсан болгох
- `POST /api/auth/register/`
- `POST /api/auth/password-reset/request/` — бүртгэлтэй имэйл рүү 6 оронтой код илгээнэ
- `POST /api/auth/password-reset/confirm/` — код баталгаажуулж шинэ нууц үг хадгална
- `POST /api/auth/login/` — JWT access/refresh токен буцаана
- `POST /api/auth/token/refresh/`
- `GET/PATCH /api/auth/me/` — профайлын зураг солиход JWT шаардлагатай
- `POST /api/auth/presence/` — идэвхтэй оюутнуудын кодыг буцаана; JWT шаардлагатай
- `GET /api/auth/students/?search=<хайлт>` — оюутан хайх; JWT шаардлагатай
- `GET /api/auth/payments/me/` — нэвтэрсэн оюутны төлбөрийн бүртгэлийг л буцаана
- `GET /api/auth/school-info/?q=<асуулт>` — `mandakh.edu.mn`-ийн албан ёсны хуудсуудаас холбогдох мэдээлэл, эх сурвалж буцаана

Backend анх ажиллахад migration нь ангилал болон жишээ зар үүсгэнэ. Бүртгүүлэхдээ оюутны код, нэр, утас, и-мэйл, курс, тэнхим болон 8-аас дээш тэмдэгттэй нууц үг оруулна. Чатын дэлгэц нээлттэй үед мессежийг хоёр секунд тутам, апп нээлттэй үед мэдэгдлийг зургаан секунд тутам шалгана. Энэ нь апп доторх мэдэгдэл; апп хаалттай үед Android/iOS системийн push мэдэгдэл илгээх тохиргоо хийгдээгүй.

Нууц үг мартсан үед бүртгэлтэй имэйл рүү 10 минут хүчинтэй код илгээнэ. Кодыг таван удаа буруу оруулбал шинэ код хүсэх шаардлагатай; SMS-ээр сэргээх боломж одоогоор байхгүй.

Сургалтын төлбөрийг `/admin/` хэсгийн **Төлбөрийн үлдэгдэл** цэсээр санхүүгийн ажилтан бүртгэнэ. `python manage.py createsuperuser` командаар админ эрх үүсгээд, ажилтныг админд нэмэн `Tuition balance`-ийн харах/нэмэх/өөрчлөх эрхийг олгоно. Шинэ backend хувилбар байршуулсны дараа `python manage.py migrate` командыг ажиллуулж, төлбөрийн хүснэгтийг үүсгэнэ. Төлбөрийн бүртгэлийг AI туслах харуулахгүй; төлбөрийн гүйлгээ энэ хувилбарт апп дотор хийгдэхгүй. Сургуулийн ерөнхий асуултад албан ёсны сайтаас олдсон хэсэг болон холбоосыг харуулна.

## Бүтэц
```
lib/
  main.dart       апп эхлэх цэг + доод цэс
  models.dart     өнгө, модель, state, туслах функц
  api_service.dart Django REST API хүсэлтүүд
  nevtreh.dart    нэвтрэх / бүртгүүлэх (оюутны код)
  nuur.dart       нүүр + самбар
  zar_chat.dart   зар, зарын дэлгэрэнгүй, зар нэмэх, чатын жагсаалт
  chat_page.dart  хоёр оюутны чат
  notifications.dart мэдэгдлийн жагсаалт
  profile.dart    профайл + профайл засах
```
