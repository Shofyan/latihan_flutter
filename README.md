# Latihan Flutter — CRUD User

Aplikasi Flutter untuk API `../latihan-node`: daftar, pencarian lokal, tambah, edit, dan hapus user. UI berbahasa Indonesia dan mendukung layar mobile serta desktop. Tidak menggunakan data dummy; semua perubahan disimpan melalui API PostgreSQL.

## Jalankan

Aplikasi langsung menggunakan API produksi **https://latihan-node-two.vercel.app** pada semua platform. Backend localhost dan database lokal tidak perlu dijalankan.

```sh
cd latihan_flutter
flutter pub get
flutter run -d chrome
```

Untuk desktop macOS: `flutter run -d macos`. Untuk perangkat lain, pilih ID dari `flutter devices`.

## Konfigurasi API_BASE_URL

`lib/services/user_api.dart`, getter `defaultBaseUrl`, membaca environment variable compile-time `API_BASE_URL` melalui `String.fromEnvironment`. Jika tidak diisi atau kosong, aplikasi menggunakan URL Vercel di atas. Nilainya berupa URL dasar **tanpa** `/api` di akhir; trailing slash akan dihapus oleh service.

Override saat menjalankan atau membangun aplikasi:

```sh
flutter run -d chrome --dart-define=API_BASE_URL=https://latihan-node-two.vercel.app
flutter build web --dart-define=API_BASE_URL=https://latihan-node-two.vercel.app
```

Untuk environment variable shell, teruskan nilainya secara eksplisit ke Flutter:

```sh
export API_BASE_URL=https://latihan-node-two.vercel.app
flutter run -d chrome --dart-define=API_BASE_URL="$API_BASE_URL"
```

Flutter tidak membaca `.env` atau environment variable shell ini otomatis pada runtime. Setelah mengubah nilainya, jalankan ulang/build ulang aplikasi.

Pengembangan lokal tetap tersedia dengan override:

```sh
# Browser, macOS, atau simulator iOS
flutter run -d chrome --dart-define=API_BASE_URL=http://127.0.0.1:3100
# Emulator Android: alamat komputer host
flutter run -d <android-device-id> --dart-define=API_BASE_URL=http://10.0.2.2:3100
# Perangkat fisik di jaringan lokal
flutter run -d <device-id> --dart-define=API_BASE_URL=http://192.168.1.10:3100
```

Untuk backend lokal, ikuti [README latihan-node](https://github.com/Shofyan/latihan-node/blob/main/README.md). Pada perangkat fisik, jalankan backend dengan `HOST=0.0.0.0 npm run dev`, gunakan IP LAN komputer, dan sambungkan ke jaringan yang sama. Android mengizinkan HTTP lokal pada debug/profile; gunakan HTTPS untuk release.

Deployment API saat diperiksa mengizinkan CORS dari HTTP `localhost` dan `127.0.0.1` pada semua port. Jika Flutter web di-host di domain lain, tambahkan origin frontend tersebut ke `CORS_ORIGINS` pada backend Vercel dan redeploy. Gunakan API HTTPS untuk web HTTPS.

## Data dan endpoint

| Operasi | Endpoint |
| --- | --- |
| Daftar | `GET /api/users` |
| Detail (tersedia di service) | `GET /api/users/:id` |
| Tambah | `POST /api/users` |
| Edit | `PUT /api/users/:id` |
| Hapus | `DELETE /api/users/:id` |

ID integer 1–2147483647 diisi manual dan tidak dapat diedit. Nama dan email wajib. Umur kosong menjadi `null`; saldo kosong menjadi `0`. Gunakan titik untuk desimal. Validasi mengikuti backend, termasuk rentang integer PostgreSQL dan saldo REAL. Error server (misalnya ID/email duplikat) ditampilkan dalam form. Penghapusan membutuhkan konfirmasi.

## Struktur

- `lib/models/app_user.dart`: model dan serialisasi JSON.
- `lib/services/user_api.dart`: HTTP, konfigurasi URL, timeout, dan error API.
- `lib/screens/users_page.dart`: daftar, cari, refresh, dan konfirmasi hapus.
- `lib/screens/user_form.dart`: form tambah/edit dan validasi.

## Verifikasi

```sh
flutter analyze
flutter test
flutter build web
```

Verifikasi koneksi produksi tanpa mengubah data:

```sh
flutter test test/read_only_api_test.dart --dart-define=READ_ONLY_API=true
```

Tes ini hanya mengirim GET (health, daftar user, dan detail jika tersedia) serta OPTIONS untuk preflight CORS. Override environment tetap bisa digunakan:

```sh
flutter test test/read_only_api_test.dart --dart-define=READ_ONLY_API=true --dart-define=API_BASE_URL=https://latihan-node-two.vercel.app
```

Tes CRUD yang menulis data dipisahkan untuk backend **lokal**, dinonaktifkan secara default, dan menolak host non-loopback. `API_BASE_URL` produksi tidak dipakai oleh tes ini:

```sh
flutter test test/live_api_test.dart --dart-define=LIVE_API=true --dart-define=LOCAL_API_BASE_URL=http://127.0.0.1:3100
```

Tes CRUD lokal membuat user dengan ID acak lalu menghapus data uji. Tes biasa memakai mock HTTP dan mencakup konfigurasi URL, kontrak API, error, validasi form, pencarian, tambah/edit/hapus, pembatalan hapus, dan retry koneksi.
