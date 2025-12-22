Dokumentasi Fitur — SKK Test Danu
=================================

Dokumentasi ini menjelaskan fitur-fitur yang tersedia di aplikasi "SKK Test Danu" beserta cara pakai singkat, lokasi kode, dan catatan penting.

Ikhtisar
-------
Aplikasi adalah contoh CRUD/administrasi user dengan autentikasi, daftar pengguna, analitik visual, dan penyimpanan lokal untuk preferensi sederhana. Aplikasi menggunakan arsitektur berlapis (Clean Architecture) dan Riverpod untuk state management.

Fitur Utama
-----------
1. Autentikasi (Login / Register / Logout)
   - Fungsi: Masuk, mendaftar, dan keluar dari akun.
   - Lokasi:
     - UI: `lib/features/auth/presentation/pages/login_page.dart`, `register_page.dart`
     - Controller: `lib/features/auth/presentation/providers/auth_controller.dart`
     - Providers: `lib/features/auth/presentation/providers/` (usecase/providers wiring)
   - Detil:
     - Login form (email & password) dengan validasi.
     - Remember Me: menyimpan kredensial non-sensitif di `LocalStorageService` ketika diaktifkan.
     - Register: form pendaftaran lengkap dengan indikator kekuatan password.
     - Logout memanggil `authController.logout()` dan mengarahkan ke halaman login.
     - Social login dan Forgot Password adalah placeholder (menampilkan snackbar "Feature coming soon!").

2. Daftar Pengguna (List, Search, Filter, Sort, Delete)
   - Fungsi: Menampilkan daftar pengguna, pencarian, filter, sorting, penghapusan.
   - Lokasi:
     - UI: `lib/features/home/presentation/pages/home_page.dart`
     - Controller: `lib/features/users/presentation/providers/user_list_controller.dart`
     - Domain entities: `lib/features/users/domain/entities/` (misalnya `user_list_item.dart`)
   - Detil:
     - Menampilkan pengguna dalam list atau grid (toggle view).
     - Pencarian (search) baik lewat backend (use case) atau fallback client-side filtering.
     - Filter by status (All / Active / Inactive) dan sort by name/email/date.
     - Swipeable card dan tombol delete (optimistic UI — UI dihapus segera, backend dipanggil kemudian).
     - Refresh list (pull-to-refresh dan tombol refresh di AppBar).

3. Analytics (Charts & Dashboard)
   - Fungsi: Menyajikan statistik pengguna melalui grafik.
   - Lokasi:
     - UI: `lib/features/home/presentation/pages/analytics_page.dart`
   - Detil:
     - Ringkasan kartu (Total / Active / Inactive).
     - Line chart: pertumbuhan pengguna (monthly counts, 6 bulan terakhir).
     - Pie chart: distribusi user active vs inactive.
     - Bar chart: aktivitas mingguan (7 hari terakhir).
     - Radar chart: skenario engagement (placeholder data/structure).
     - Menggunakan `fl_chart` untuk visualisasi.

4. UI/UX & Animations
   - Fungsi: berbagai animasi transisi, tombol beranimasi, dan container "glassmorphic".
   - Lokasi:
     - Komponen animasi dan widget umum: `lib/core/widgets/` (mis. `animated_widgets.dart`, `app_text_field.dart`).
   - Detil:
     - Animasi untuk logo, tombol, card, dan bottom sheets.
     - Styled buttons, gradient texts, dan skeleton loaders.

5. Local & Secure Storage
   - Fungsi: menyimpan data non-sensitif dan sensitif.
   - Lokasi:
     - `lib/shared/services/local_storage_service.dart` (SharedPreferences)
     - `lib/shared/services/secure_storage_service.dart` (flutter_secure_storage untuk token)
     - Providers: `lib/shared/providers/app_providers.dart`
   - Detil:
     - Remember Me menyimpan email/password non-sensitif.
     - Token/sensitive data disimpan via `SecureStorageService`.
     - `LocalStorageService` menyediakan helper untuk menyimpan/ambil berbagai tipe data.

6. Networking / API Client
   - Fungsi: berkomunikasi dengan backend (token-aware).
   - Lokasi: `lib/core/network/api_client.dart` (dikonfigurasi lewat `app_providers.dart`).
   - Detil: ApiClient membaca token dari `SecureStorageService` (cached token dipersiapkan saat startup).

7. Routing
   - Fungsi: navigasi antar halaman menggunakan `go_router`.
   - Lokasi: `lib/shared/providers/router_provider.dart`
   - Route Paths:
     - `/login` — halaman login
     - `/register` — halaman pendaftaran
     - `/` — home (daftar pengguna)
     - `/analytics` — halaman analytics

Konfigurasi & Permissions Android
---------------------------------
- `android/app/src/main/AndroidManifest.xml` berisi permission yang diperlukan:
  - `INTERNET` (dipakai untuk network requests)
  - `READ_EXTERNAL_STORAGE` dan `WRITE_EXTERNAL_STORAGE` (legacy) — ditambahkan untuk dukungan penyimpanan lokal; `requestLegacyExternalStorage="true"` juga ditetapkan.
- Catatan: `WRITE_EXTERNAL_STORAGE` hanya berlaku hingga Android 10 (SDK 29). Untuk Android 11+ gunakan scoped storage atau `MANAGE_EXTERNAL_STORAGE` jika memang diperlukan.

Theme
-----
- Aplikasi diubah menjadi "light-only" (tidak mengikuti mode sistem dan tidak menyediakan dark theme). Theme utama ada di `lib/core/theme/app_theme.dart`.

How to Run
----------
1. Instal dependensi:

```powershell
flutter pub get
```

2. Menjalankan pada perangkat/emulator:

```powershell
flutter run
```

3. Membangun APK:

```powershell
flutter build apk --split-per-abi
```

Catatan pengujian
-----------------
- Beberapa fitur (social login, forgot password) masih berupa placeholder dan menampilkan snackbar.
- Pastikan backend use-cases (getUsers, login, register, deleteUser, dsb.) di-*wire* dengan implementasi repository/data layer agar fitur bekerja.

Lokasi Kode Penting (ringkas)
----------------------------
- App entry: `lib/main.dart`, `lib/app.dart`
- Theme: `lib/core/theme/app_theme.dart`
- Shared providers: `lib/shared/providers/` (router, app providers)
- Services: `lib/shared/services/` (local & secure storage)
- Features:
  - Auth: `lib/features/auth/` (data, domain, presentation)
  - Home: `lib/features/home/` (pages: `home_page.dart`, `analytics_page.dart`)
  - Users: `lib/features/users/` (use cases, controllers)

Rekomendasi Perbaikan / Next Steps
----------------------------------
- Implementasikan runtime permission handling untuk storage jika app butuh akses file secara nyata.
- Hapus placeholder (social login, forgot password) jika tidak diperlukan.
- Tambahkan unit/integration tests untuk use-cases dan controllers.
- Jika ingin dark mode lagi nanti: pertimbangkan menambahkan toggle yang hanya memilih `ThemeMode.light` atau `ThemeMode.dark` tanpa mengikuti sistem, atau simpan preferensi pengguna.

Jika Anda mau, saya bisa:
- Menambahkan file README ringkas berbahasa Indonesia yang merangkum hal di atas.
- Menambahkan panduan runtime permission (contoh implementasi `permission_handler`).
- Menghasilkan dokumentasi API (jika Anda memberi detail endpoint/use-case signatures).

---
Dokumentasi dibuat otomatis dari struktur dan implementasi yang ada di kode sumber. Jika Anda ingin format lain (mis. Markdown terpisah per fitur, atau dokumentasi bahasa Inggris), beri tahu saya.