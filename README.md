# SwapDrobe — Aplikasi Mobile

**Kelompok C12 PBP**

*“Swap what you have, keep it in the loop”*

SwapDrobe adalah aplikasi mobile untuk mengelola *wardrobe* digital, menyusun dan menjadwalkan *outfit*, serta melakukan tukar pakaian layak pakai dengan pengguna lain melalui *swap request*. Aplikasi ini membantu pengguna memaksimalkan pakaian yang dimiliki dan mendorong penggunaan fashion yang lebih berkelanjutan.

Aplikasi mobile dibuat dengan Flutter dan memakai web service Django REST Framework (DRF) pada proyek website PWS SwapDrobe. Aplikasi mobile dan website memakai backend serta database yang sama, jadi perubahan dari aplikasi langsung terlihat di website dan sebaliknya. Logika, teks, dan desain setiap halaman mengikuti website.

## Tautan

- **Repositori aplikasi Flutter**: [PROYEK-AKHIR-SEMESTER-PBP](https://github.com/pbp-kelompok-c12-26/PROYEK-AKHIR-SEMESTER-PBP)
- **Website PWS / layanan backend**: [stephanie-revalina-swapdrobe.pws.cs.ui.ac.id](https://stephanie-revalina-swapdrobe.pws.cs.ui.ac.id/)
- **Repositori backend Django**: [PROYEK-TENGAH-SEMESTER-PBP](https://github.com/pbp-kelompok-c12-26/PROYEK-TENGAH-SEMESTER-PBP)
- **Dokumentasi API (Swagger)**: [/api/docs/](https://stephanie-revalina-swapdrobe.pws.cs.ui.ac.id/api/docs/) · [ReDoc](https://stephanie-revalina-swapdrobe.pws.cs.ui.ac.id/api/redoc/) · [skema OpenAPI](https://stephanie-revalina-swapdrobe.pws.cs.ui.ac.id/api/schema/)
- **Desain Figma SwapDrobe**: [Prototype Mobile SwapDrobe di Figma](https://www.figma.com/design/IYIk4KFx26bL2SRAvCVp8v/Prototype-Mobile-Apps-PBP---C12?node-id=2001-733&t=9jV1ZNbDW1iXOORr-1)
- **APK**: [Unduh APK terbaru (`app-release.apk`)](https://github.com/pbp-kelompok-c12-26/PROYEK-AKHIR-SEMESTER-PBP/releases/latest/download/app-release.apk) · [halaman GitHub Releases](https://github.com/pbp-kelompok-c12-26/PROYEK-AKHIR-SEMESTER-PBP/releases/latest)
  - Setiap push ke `main`, GitHub Actions menjalankan cek format, analisis, dan test. Kalau semuanya lulus, APK release di-build lalu diterbitkan sebagai GitHub Release baru (`Release v1.0.<nomor>`, lihat `.github/workflows/release-apk-on-merge.yml`).
  - Tautan di atas selalu mengarah ke release terbaru, jadi tidak perlu diganti setiap ada build baru. Release lama tetap tersimpan di halaman Releases.
  - File APK bisa diunduh tanpa login GitHub.
- **Video Promosi**: https://drive.google.com/file/d/1nOl8wSJatB1o_SRR83vW-90Imbft46ok/view?usp=drive_link

## Tampilan Aplikasi

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/login.png" width="220" alt="Login"><br><sub>Login</sub></td>
    <td align="center"><img src="docs/screenshots/onboarding.png" width="220" alt="Onboarding"><br><sub>Onboarding</sub></td>
    <td align="center"><img src="docs/screenshots/jelajahi.png" width="220" alt="Jelajahi"><br><sub>Jelajahi</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/jelajahi-filter.png" width="220" alt="Filter katalog"><br><sub>Filter katalog</sub></td>
    <td align="center"><img src="docs/screenshots/disukai.png" width="220" alt="Disukai"><br><sub>Disukai</sub></td>
    <td align="center"><img src="docs/screenshots/lemari.png" width="220" alt="Lemari Digital Saya"><br><sub>Lemari Digital Saya</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/form-pakaian.png" width="220" alt="Tambah pakaian"><br><sub>Tambah pakaian</sub></td>
    <td align="center"><img src="docs/screenshots/detail-pakaian.png" width="220" alt="Detail pakaian"><br><sub>Detail pakaian</sub></td>
    <td align="center"><img src="docs/screenshots/outfit.png" width="220" alt="Koleksi Outfit"><br><sub>Koleksi Outfit</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/kalender.png" width="220" alt="Kalender Outfit"><br><sub>Kalender Outfit</sub></td>
    <td align="center"><img src="docs/screenshots/form-jadwal.png" width="220" alt="Jadwalkan outfit"><br><sub>Jadwalkan outfit</sub></td>
    <td align="center"><img src="docs/screenshots/item-swap-saya.png" width="220" alt="Item Swap Saya"><br><sub>Item Swap Saya</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/detail-item-swap.png" width="220" alt="Detail item swap"><br><sub>Detail item swap</sub></td>
    <td align="center"><img src="docs/screenshots/form-item-swap.png" width="220" alt="Tawarkan pakaian"><br><sub>Tawarkan pakaian</sub></td>
    <td align="center"><img src="docs/screenshots/permintaan-swap.png" width="220" alt="Permintaan Swap"><br><sub>Permintaan Swap</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/detail-swap-request.png" width="220" alt="Detail swap request"><br><sub>Detail swap request</sub></td>
    <td align="center"><img src="docs/screenshots/profil.png" width="220" alt="Profil Saya"><br><sub>Profil Saya</sub></td>
    <td align="center"><img src="docs/screenshots/edit-profil.png" width="220" alt="Edit profil"><br><sub>Edit profil</sub></td>
  </tr>
</table>

Screenshot diambil dari aplikasi pada ukuran layar HP (375×812) yang terhubung ke backend Django dengan data uji. Daftar nama file ada di [`docs/screenshots/README.md`](docs/screenshots/README.md).

## Anggota Kelompok

| Nama | NPM |
| :--- | :--- |
| Stephanie Revalina Tamus | 2506547153 |
| Muhammad Zahran Affan | 2506586103 |
| Iqbal Virdiansyah | 2506656816 |
| Nafisa Naila Andian | 2506657125 |
| Sultoni Rico Sabillilah | 2506657365 |

## Modul dan Pembagian Kerja

| Modul | Penanggung jawab | Cakupan utama |
| :--- | :--- | :--- |
| Manajemen Akun & Autentikasi | Iqbal Virdiansyah | Registrasi, login/logout, profil dan edit profil, preferensi gaya/ukuran, serta pengelolaan akun. |
| Wardrobe Digital & Jelajahi | Stephanie Revalina Tamus | Koleksi pakaian dan *outfit* pribadi serta halaman Jelajahi. |
| Outfit Calendar | Nafisa Naila Andian | Menjadwalkan *outfit*, melihat kalender, dan mencatat riwayat pemakaian. |
| Items for Swap | Sultoni Rico Sabillilah | Menawarkan pakaian untuk ditukar, melihat daftar item, dan mengelola penawaran. |
| Swap Request & Onboarding | Muhammad Zahran Affan | Mengajukan dan mengelola permintaan tukar, perubahan status, konfirmasi pertukaran, serta onboarding setelah login pertama. |
| Jelajahi & Disukai (kolaborasi) | Stephanie Revalina Tamus & Muhammad Zahran Affan | Katalog item swap pengguna lain, pencarian/filter, dan daftar item yang disukai. |

## Fitur Teknis per Modul

Fitur berikut merangkum aturan bisnis dan perilaku teknis SwapDrobe yang berasal dari proyek website PTS. Aplikasi Flutter mengakses data dan operasi tersebut melalui endpoint DRF di PWS; aturan bisnis tetap dijalankan oleh backend.

### Wardrobe Digital (Stephanie)

- CRUD pakaian dan *outfit*. Validasi pakaian mencakup foto JPG/PNG maksimal 5 MB, kecocokan ukuran pakaian atau sepatu, dan *outfit* yang berisi 1–5 pakaian milik pengguna.
- *Soft delete* mempertahankan riwayat pakaian yang pernah dipakai pada *outfit*, kalender, atau pertukaran.
- Hapus banyak pakaian diproses dalam satu transaksi.
- Pencarian, filter, pengurutan, dan penandaan pakaian yang jarang dipakai tersedia pada koleksi pengguna.
- Backend memeriksa kepemilikan data, membatasi permintaan, dan mengirim status yang sesuai saat sesi autentikasi berakhir.

### Manajemen Akun & Autentikasi (Iqbal)

- Registrasi dengan validasi password, nomor HP, dan domisili. Nomor HP dinormalisasi dan harus unik.
- Foto profil JPG/PNG maksimal 5 MB divalidasi berdasarkan isi file.
- Profil mendukung perubahan data, preferensi gaya dan ukuran, penggantian password, penghapusan akun, serta profil publik.
- Preferensi banyak pilihan disimpan sebagai `JSONField`.
- Onboarding setelah registrasi mencakup pengenalan aplikasi, pengaturan profil, serta preferensi gaya dan ukuran; alur onboarding di aplikasi mobile dikerjakan oleh Muhammad Zahran Affan.

### Outfit Calendar (Nafisa)

- Kalender bulanan menampilkan jadwal *outfit* dan daftar jadwal mendatang; satu tanggal hanya dapat memiliki satu jadwal.
- `ScheduledItem` menyimpan *snapshot* nama pakaian agar riwayat tetap tersedia setelah pakaian atau *outfit* diubah maupun dihapus.
- `last_worn_date` diperbarui saat jadwal dibuat, diubah, atau dihapus, sehingga status pakaian yang jarang dipakai tetap akurat.

### Items for Swap (Sultoni Rico)

- Pakaian dari lemari ditawarkan untuk ditukar melalui transaksi atomik agar satu pakaian tidak ditawarkan dua kali.
- Lokasi pertemuan menyimpan data kota/kabupaten terstruktur dan detail tempat; pilihan lokasi divalidasi oleh server.
- Pengguna dapat mengubah penawaran atau mengembalikan pakaian ke lemari.
- Listing yang sedang dalam proses pertukaran dikunci. Penyelesaian pertukaran mengubah status listing menjadi *Swapped*; penghapusan listing mengembalikan pakaian ke lemari.

### Swap Request (Muhammad Zahran)

- Alur status mencakup `Pending`, `Rejected`, `Awaiting exchange`, dan `Completed`.
- Pertukaran selesai setelah kedua pihak mengonfirmasi. Pemindahan kepemilikan kedua pakaian dan perubahan status dilakukan secara atomik.
- Sistem mencegah persetujuan request yang bentrok; pakaian yang sedang diminta tidak dapat diedit atau dihapus.
- Perubahan status menghasilkan notifikasi. Pengguna dapat melihat request terkirim dan diterima, serta menghapus satu atau beberapa request.

### Jelajahi, Disukai & Integrasi Lokasi (Stephanie & Muhammad Zahran)

- Jelajahi menampilkan katalog item swap dengan pencarian, filter kategori/gender/ukuran/warna/kondisi/lokasi, serta pengurutan.
- Pengguna dapat menyukai item dan melihat daftar item yang disukai.
- Data provinsi dan kota/kabupaten berasal dari API Wilayah Indonesia. Backend PWS menyediakan endpoint lokasi, menyimpan cache 24 jam dan cadangan 30 hari, serta menangani data yang tidak lengkap atau layanan yang tidak tersedia.
- Aplikasi mobile mengakses data lokasi melalui endpoint backend, bukan memanggil API eksternal langsung.

## Aktor Pengguna

- **User**: Mengelola profil, pakaian, *outfit*, jadwal, penawaran swap, dan permintaan pertukaran melalui aplikasi mobile.
- **Tamu**: Membuka aplikasi lewat *Lanjutkan Tanpa Akun*. Tamu hanya bisa melihat katalog Jelajahi; aksi lain (like, ajukan swap, Lemari, Kalender, Item Swap, Permintaan Swap) meminta login.

## Integrasi Aplikasi Mobile dengan Website PWS

Website PWS SwapDrobe menjadi backend dan sumber data bersama. Aplikasi Flutter adalah klien endpoint DRF pada proyek Django PWS; aplikasi tidak memakai data statis.

Alur data:

1. Pengguna melakukan aksi pada halaman modul di aplikasi Flutter, misalnya melihat pakaian, membuat jadwal, atau mengirim *swap request*.
2. Flutter mengirim HTTP request ke endpoint DRF untuk modul terkait. Operasi baca menggunakan `GET`; operasi tambah, ubah, dan hapus menggunakan method HTTP sesuai kontrak endpoint, seperti `POST`, `PUT`/`PATCH`, dan `DELETE`.
3. DRF memvalidasi data dan hak akses, lalu Django membaca atau memperbarui data pada database proyek PWS.
4. DRF mengirim response JSON ke aplikasi Flutter. Aplikasi menampilkan hasilnya dan memperbarui tampilan berdasarkan response tersebut.

Perubahan data dari website maupun aplikasi mobile tersimpan pada backend yang sama. Setiap modul mengakses endpoint sesuai kontrak API DRF pada proyek PWS; Flutter tidak mengakses database secara langsung.

### Sumber data

- **Data pengguna**: semua data (akun, pakaian, outfit, jadwal, listing, swap request, like) dibuat oleh pengguna dan disimpan di database PostgreSQL backend PWS. Tidak ada dataset bawaan.
- **Wilayah Indonesia**: daftar kota/kabupaten untuk domisili dan lokasi bertemu berasal dari API Wilayah Indonesia, diambil lewat endpoint backend `/lokasi/` (cache 24 jam, cadangan 30 hari).
- **Foto**: foto pakaian dan foto profil diunggah pengguna dan disimpan di media storage backend (Cloudinary).

### Kontrak API

- **Autentikasi (token)**: aplikasi login lewat `POST /auth/login/` dan menerima token dari Django REST Framework (`rest_framework.authtoken`). Token disimpan di perangkat, lalu dikirim di setiap request lewat header `Authorization: Token <key>`. Request dengan token tidak memerlukan CSRF. `POST /auth/logout/` mencabut token di server. Request tanpa token atau dengan token yang sudah tidak berlaku dibalas `401`, lalu aplikasi kembali ke halaman Login. Website tetap memakai sesi login Django biasa.
- **Format error seragam** untuk semua endpoint `/api/`:

  ```json
  {"ok": false, "code": 400, "error": "validation_error",
   "detail": "Periksa kembali isian yang ditandai.",
   "errors": {"shoe_size": ["Wajib diisi untuk sepatu."]}}
  ```

  `ApiException` di Flutter membaca `errors` untuk pesan di bawah field dan `detail` untuk toast atau kotak peringatan.
- **Rate limit**: tamu 60 request/menit, user 300 request/menit, dan 30 request tulis/menit. Kalau terlewati, server membalas `429` dengan header `Retry-After`, dan aplikasi menampilkan pesan *Terlalu banyak permintaan*.
- **Dokumentasi**: semua endpoint beserta request, response, dan kode error bisa dicoba di [Swagger UI](https://stephanie-revalina-swapdrobe.pws.cs.ui.ac.id/api/docs/).

## Arsitektur Aplikasi

```
lib/
├── main.dart              # SwapDrobeApp, AuthGate, AppShell (5 tab + Disukai + Akun)
├── config.dart            # API_URL backend (bisa diganti dengan --dart-define)
├── digital_wardrobe/      # Lemari + fondasi bersama: WardrobeApi, tema, komponen form
├── outfit_calendar/       # Kalender Outfit
├── items_for_swap/        # Item Swap Saya, form & detail listing
├── swap_requests/         # Permintaan Swap
├── explore/               # Jelajahi & Disukai
├── account/               # Profil, edit profil, keamanan akun, profil publik
├── onboarding/            # Onboarding setelah login pertama
├── screens/               # Login, Register, dan pembungkus tab AppShell
├── services/              # AuthState: token login (login, register, logout)
└── widgets/               # komponen lintas modul: navigasi, like, lokasi, banner
```

- **Per modul**: `models/` (parsing JSON), `data/` atau `repositories/` (request ke API), `logic/` (aturan bisnis murni yang mudah di-test), `state/` (Provider), `screens/`, dan `widgets/`.
- **Satu klien HTTP**: semua modul memakai `WardrobeApi`, yang menambahkan header token dari `AuthState` ke setiap request. Klien ini juga mendukung `PATCH`, `DELETE`, dan multipart, serta mengubah error server menjadi `ApiException`, `NetworkException`, atau `SessionExpiredException`.
- **State management**: `MultiProvider` di `main.dart` menyediakan `AuthState` (`ChangeNotifier` yang menyimpan token) dan `WardrobeApi` untuk seluruh aplikasi. `WardrobeProvider` dipakai untuk Lemari, dan `ValueNotifier` untuk sinyal lintas modul, misalnya badge request baru dan muat ulang Lemari setelah pakaian ditawarkan.
- **Tema**: token warna, gradasi, bayangan, breakpoint, dan font Poppins diambil dari CSS website (`wardrobe_theme.dart`, `account_theme.dart`), lalu dipakai semua modul.
- **Tema pink**: tombol di app bar (antara Disukai dan Akun) sama dengan *Aktifkan tema pink* di navbar website. Seperti `theme-pink.css`, tema ini hanya mengganti warna latar halaman, kartu, panel, dialog, input, kotak info, dan tempat foto. Pilihan disimpan di `SharedPreferences` dengan kunci `swapdrobe-theme`, sama dengan `localStorage` website. Warnanya disediakan lewat `ThemeExtension` (`lib/theme/pink_theme.dart`), jadi pergantian tema dianimasikan 180 ms tanpa memuat ulang halaman.
- **Navigasi**: `AppShell` memakai `NavigationBar` dan `IndexedStack` sehingga posisi scroll tiap tab tetap. Antarmodul berpindah lewat fungsi rute per modul (`openListingDetail`, `openSwapRequestForm`, `openScheduleForm`, `openPublicProfile`, dan seterusnya).
- **Mode tamu**: *Lanjutkan Tanpa Akun* membuka Jelajahi. Aksi yang butuh akun (like, ajukan swap, Disukai) memunculkan dialog *Login atau Daftar Akun*, sama seperti website.

## Menjalankan Aplikasi

Prasyarat: Flutter 3.47.9 (sama dengan CI) dan Android SDK atau emulator.

```bash
flutter pub get
flutter run                       # memakai backend PWS
flutter run --dart-define=API_URL=http://10.0.2.2:8000   # backend Django lokal (emulator Android)
```

Pemeriksaan kode dan test (dijalankan juga oleh GitHub Actions di setiap pull request):

```bash
dart format --set-exit-if-changed lib test
flutter analyze
flutter test
flutter build apk --release
```

Backend lokal dijalankan dari repositori Django:

```bash
python manage.py migrate
python manage.py runserver 0.0.0.0:8000
```

Setelah itu, dokumentasi API bisa dibuka di `http://localhost:8000/api/docs/`.

## Alur Kerja Git

- **Branch per modul**: `digital-wardrobe`, `outfit-calendar`, `items-for-swap`, `swap-request`, `account-auth`, `account-ui`, `home-onboarding`, dan `ci-cd`, ditambah `fix-edge-cases` untuk perbaikan lintas modul dan `promo-video` untuk materi promosi. Pekerjaan modul masuk ke `main` lewat pull request; ada beberapa perbaikan kecil yang sempat di-commit langsung ke `main` (misalnya scaffold awal, tautan Figma, dan perbaikan *autocomplete* lokasi).
- **Commit** memakai format *conventional commits* dengan scope modul, misalnya `feat(wardrobe): ...`, `fix(items-for-swap): ...`, `test(account): ...`, `docs: ...`, `ci: ...`.
- **Pull request** ke `main` harus lulus CI (format, analyze, test) dan ditinjau anggota lain sebelum di-merge. Setelah merge, GitHub Actions membangun APK release.

## Modul Digital Wardrobe (Mobile)

Modul Lemari di aplikasi mobile adalah versi Flutter dari halaman Digital Wardrobe di website. Aturan bisnis, teks, dan desainnya mengikuti website; perbedaannya hanya pada platform. Semua data diambil dari API DRF yang sama, jadi perubahan dari aplikasi langsung terlihat di website dan sebaliknya.

### Fitur

- **Lemari Digital Saya**: statistik jumlah pakaian, outfit, dan pakaian yang tersedia untuk swap; tab Koleksi Pakaian dan Koleksi Outfit.
- **Koleksi Pakaian**: filter *Semua pakaian* / *Jarang dipakai* (lebih dari 90 hari tidak dipakai), pencarian nama atau deskripsi dengan *debounce* 350 ms, filter kategori, urutan Terbaru / Terlama / Nama A–Z, dan tombol *Muat lebih banyak* (12 kartu per halaman).
- **Tambah dan edit pakaian**: foto dari kamera atau galeri (JPG/PNG, maksimal 5 MB; foto dikompres ke sisi terpanjang 1600 px sebelum diunggah, sehingga foto kamera dan HEIC iPhone tetap diterima), ukuran XS–XXL atau ukuran sepatu EU 20–50, gender, kondisi, warna, dan deskripsi. Pesan validasi sama dengan form Django.
- **Hapus pakaian**: pakaian yang pernah dipakai di outfit atau Kalender Outfit diarsipkan (*soft delete*) dan tetap tampil di sana dengan status *Sudah dihapus dari lemari*; pakaian lain dihapus permanen.
- **Hapus banyak**: tekan lama kartu atau tombol *Pilih*, lalu *Pilih semua* / *Hapus terpilih* (maksimal 50).
- **Pakaian terkunci**: pakaian yang dipakai swap request Pending/Awaiting tidak bisa diedit, dihapus, atau dipilih.
- **Koleksi Outfit**: kolase 1–5 foto, label status pakaian (*Sedang ditawarkan*, *Sudah dihapus dari lemari*, *Pakaian tidak tersedia*), tambah/edit outfit berisi 1–5 pakaian, dan tombol *Pakai untuk Outfit* dari detail pakaian.
- **Hapus outfit**: peringatan jumlah jadwal mendatang di Kalender Outfit yang ikut terhapus dan riwayat yang tetap tersimpan.
- **Pengalaman mobile**: *pull-to-refresh*, geser kiri/kanan untuk pindah tab, cubit untuk memperbesar foto, cache offline (isi lemari dan foto tetap tampil tanpa internet), dan *optimistic UI* (kartu pakaian/outfit langsung hilang saat dihapus sebelum server menjawab, lalu dikembalikan ke posisi semula kalau server menolak atau koneksi gagal).
- **Responsif**: grid 1 kolom di HP kecil, 2 kolom mulai lebar 480 px, dan 4 kolom mulai 1024 px, sama dengan breakpoint website.

### Struktur kode

```
lib/digital_wardrobe/
├── models/          # ClothingItem, Outfit, pilihan (choices), WardrobeContext
├── logic/           # aturan bisnis murni: filter, status, validasi, kolase
├── data/            # WardrobeApi (HTTP + header token), repository, cache offline
├── state/           # WardrobeProvider (Provider + ChangeNotifier)
├── widgets/         # kartu, dialog, tombol hologram, komponen form
├── screens/         # Lemari, detail pakaian/outfit, form pakaian/outfit
├── wardrobe_routes.dart
└── wardrobe_theme.dart   # warna, gradasi, dan ukuran dari CSS website
lib/screens/wardrobe_screen.dart   # tab Lemari di AppShell
test/digital_wardrobe/             # unit, repository, provider, dan widget test
```

Alur data: widget → `WardrobeProvider` → `WardrobeRepository` → `WardrobeApi` → endpoint DRF. Aturan bisnis yang dipakai tampilan dikumpulkan di `logic/wardrobe_logic.dart` supaya mudah dibandingkan dengan `views.py` dan `forms.py`.

### Endpoint yang dipakai

| Method | Endpoint | Kegunaan |
| --- | --- | --- |
| GET, POST | `/api/digital-wardrobe/items/` | Daftar dan tambah pakaian (multipart, dengan foto) |
| GET, PATCH, DELETE | `/api/digital-wardrobe/items/<id>/` | Detail, edit, dan hapus pakaian |
| POST | `/api/digital-wardrobe/items/bulk-delete/` | Hapus banyak pakaian |
| GET, POST | `/api/digital-wardrobe/outfits/` | Daftar dan tambah outfit |
| PATCH, DELETE | `/api/digital-wardrobe/outfits/<id>/` | Edit dan hapus outfit |
| GET | `/api/swap-requests/`, `/api/items-for-swap/mine/`, `/api/outfit-calendar/schedules/` | Hanya dibaca, untuk status terkunci, ditawarkan, sudah di-swap, dan jumlah jadwal |

### Catatan teknis

- **Autentikasi token**: `WardrobeApi` mengirim header `Authorization: Token <key>` dari `AuthState`, jadi request `POST`, `PATCH`, `DELETE`, dan multipart (upload foto) tidak memerlukan cookie atau token CSRF. Kalau server membalas `401`, token dihapus dari perangkat dan pengguna diarahkan ke halaman Login.
- **Data lintas modul**: serializer Digital Wardrobe tidak memuat status terkunci, ditawarkan, sudah di-swap, dan jumlah jadwal yang dihitung `views.py` di website. Aplikasi menyusunnya dari endpoint baca modul lain. Kalau swap request sudah disembunyikan oleh user, pakaian yang sudah di-swap bisa tampil sebagai *Sudah dihapus dari lemari*.
- **Data lintas modul gagal dimuat**: kalau salah satu endpoint modul lain gagal, lemari tetap bisa dipakai dan muncul banner bahwa sebagian status (kunci swap request, item swap, jadwal) belum termuat. Server tetap menolak aksi pada pakaian yang terkunci.
- **Form saat menyimpan**: tombol Batal, area gelap, dan tombol back Android dikunci selama request berjalan, supaya form tidak tertutup di tengah proses dan halaman di bawahnya tidak ikut tertutup.
- **Tanggal**: ditampilkan dalam UTC karena `TIME_ZONE` server adalah UTC, sehingga sama dengan website.
- **Platform**: dibuat dan diuji untuk APK Android.

### Menjalankan test modul

```
flutter test test/digital_wardrobe
```

## Modul Outfit Calendar (Mobile)

### Fitur

- **Tampilan mengikuti website**: banner hologram *PLANNER · Kalender Outfit*, kalender bulanan, dan kotak *Jadwal Mendatang* (berdampingan di layar ≥ 1024 px), memakai warna, font Poppins, dan komponen tema dari modul Digital Wardrobe.
- **Kalender bulanan** dengan navigasi bulan dan tautan *Hari ini*. Tanggal yang punya jadwal tampil sebagai kotak gradasi atau kolase 1–4 foto pakaian beserta nama outfit; tanggal di luar bulan ditampilkan pudar.
- **Ketuk tanggal**: tanggal kosong membuka form jadwal untuk tanggal itu, tanggal berjadwal membuka detail jadwal.
- **Jadwal Mendatang**: 5 jadwal terdekat mulai hari ini, sama dengan website.
- **Belum punya outfit**: muncul kotak pengingat dengan tombol *Buat outfit* yang membuka Lemari Digital.
- **Detail jadwal** (halaman tersendiri, seperti website): tanggal, outfit, foto dan label setiap pakaian, serta catatan. Nama pakaian diambil dari *snapshot* `ScheduledItem`, sehingga pakaian yang sudah dihapus atau sudah ditukar tetap tampil dengan keterangannya.
- **Tambah, ubah, dan hapus jadwal**: form pop-up berisi tanggal, outfit dari koleksi Digital Wardrobe (urut nama), dan catatan opsional (maks. 200 karakter). Error dari server, misalnya tanggal yang sudah punya jadwal, ditampilkan di bawah field yang bersangkutan. Setelah disimpan atau dihapus, kalender pindah ke bulan jadwal tersebut dan muncul toast seperti di website.
- **Sesi habis**: kalau server membalas 401/403, sesi dihapus dan user diarahkan ke halaman Login.

### Struktur kode

```
lib/outfit_calendar/
  models/outfit_schedule.dart        # OutfitSchedule, ScheduledItem, OutfitOption, format tanggal
  data/calendar_repository.dart      # request ke API DRF (memakai WardrobeApi)
  calendar_routes.dart               # openScheduleForm / openScheduleDetail
  screens/calendar_screen.dart       # tab Kalender: kalender dan jadwal mendatang
  screens/schedule_detail_screen.dart  # detail jadwal, edit, hapus
  screens/schedule_form_screen.dart  # form tambah/ubah jadwal
  widgets/calendar_hero.dart         # banner hologram judul halaman
  widgets/month_calendar.dart        # kalender bulanan + kolase foto per tanggal
  widgets/schedule_card.dart         # kotak Jadwal Mendatang
  session.dart                       # kembali ke Login saat sesi habis, pesan error
test/outfit_calendar/                # unit test model
```

### Endpoint yang dipakai

| Method | Endpoint | Kegunaan |
| :--- | :--- | :--- |
| `GET` | `/api/outfit-calendar/schedules/` | Daftar jadwal milik user |
| `GET` | `/api/outfit-calendar/schedules/<id>/` | Detail jadwal (foto & label pakaian dari `worn_items`) |
| `POST` | `/api/outfit-calendar/schedules/` | Membuat jadwal |
| `PATCH` | `/api/outfit-calendar/schedules/<id>/` | Mengubah jadwal |
| `DELETE` | `/api/outfit-calendar/schedules/<id>/` | Menghapus jadwal |
| `GET` | `/api/digital-wardrobe/outfits/` | Pilihan outfit di form dan foto kolase di kalender |

Request memakai `WardrobeApi` dari modul Digital Wardrobe supaya token login, method `PATCH` dan `DELETE`, serta format error ditangani dengan cara yang sama. Pembaruan `last_worn_date` dan penyimpanan *snapshot* dilakukan oleh backend.

```bash
flutter test test/outfit_calendar
```

## Modul Items for Swap (Mobile)

### Fitur

- **Item Swap Saya**: banner hologram, tab *Tersedia* dan *Sudah ditukar*, pencarian nama, dan kartu dengan status, jumlah request, serta jumlah like.
- **Tawarkan pakaian**: form pop-up berisi pilihan pakaian dari lemari (hanya pakaian yang boleh ditawarkan), kota/kabupaten bertemu dengan *autocomplete* API Wilayah (minimal 2 huruf, 8 saran), detail tempat, dan deskripsi. Muncul konfirmasi sebelum dipublikasikan.
- **Detail item swap**: foto, label kategori/ukuran/kondisi/warna/gender, pemilik (ketuk untuk membuka profil publik), lokasi, tanggal posting, tombol like, *Ajukan swap* atau *Lihat request kamu*, dan *Pakaian lain dari pemilik*. Hak akses mengikuti website: pemilik, pengunjung yang menyukai, atau pihak dalam request terkait.
- **Edit dan kembalikan ke lemari**: listing yang sedang dalam request aktif terkunci. Mengembalikan listing membuat pakaian muncul lagi di Lemari tanpa memuat ulang aplikasi.

### Endpoint yang dipakai

| Method | Endpoint | Kegunaan |
| :--- | :--- | :--- |
| `GET` | `/api/items-for-swap/mine/` | Item Swap Saya |
| `GET` | `/api/items-for-swap/candidates/` | Pakaian lemari yang bisa ditawarkan |
| `POST` | `/api/items-for-swap/` | Tawarkan pakaian |
| `GET`, `PATCH`, `DELETE` | `/api/items-for-swap/<id>/` | Detail, edit, dan kembalikan ke lemari |
| `POST` | `/api/home/items-for-swap/<id>/like/` | Suka atau batal suka |
| `GET` | `/lokasi/` | Daftar kota/kabupaten |

## Modul Swap Request (Mobile)

### Fitur

- **Kelola Pertukaranmu**: tab *Request masuk* dan *Request kamu*, filter status (*Pending*, *Awaiting exchange*, *Completed*, *Rejected*), badge merah untuk perubahan status yang belum dilihat, serta mode pilih untuk menghapus banyak request sekaligus (*Awaiting exchange* tidak bisa dihapus).
- **Ajukan dan edit swap**: pilih pakaian yang ditawarkan dan tulis pesan. Pakaian yang sedang diminta di request lain tidak bisa dipilih.
- **Detail request**: *Overview Pertukaran*, informasi kedua pihak, tombol *Setujui swap* / tolak untuk pemilik, kontak saat *Awaiting exchange*, serta *Konfirmasi Penyelesaian*. Swap selesai setelah kedua pihak memilih selesai; kalau keduanya memilih batal, swap dibatalkan.
- **Request untuk pakaian ini**: daftar request yang masuk untuk satu pakaian, dibuka dari Item Swap Saya.

### Endpoint yang dipakai

| Method | Endpoint | Kegunaan |
| :--- | :--- | :--- |
| `GET`, `POST` | `/api/swap-requests/` | Daftar request dan ajukan swap |
| `GET`, `PATCH`, `DELETE` | `/api/swap-requests/<id>/` | Detail, edit, dan hapus |
| `POST` | `/api/swap-requests/<id>/respond/` | Terima atau tolak |
| `POST` | `/api/swap-requests/<id>/confirm/` | Konfirmasi selesai atau batal |
| `POST` | `/api/swap-requests/bulk-delete/` | Hapus banyak request |
| `GET` | `/api/swap-requests/form-context/` | Data form ajukan/edit |
| `GET` | `/api/swap-requests/item/<id>/` | Request untuk satu pakaian |

## Modul Jelajahi & Disukai (Mobile)

### Fitur

- **Hero carousel** 4 slide yang berganti otomatis setiap 6 detik (*Swap what you have*, *Pakaian Lama, Cerita Baru*, *Mix & Match*, *Cara Kerja*), dengan tombol menuju katalog, form tawarkan pakaian, Lemari, dan form outfit.
- **Katalog**: sapaan sesuai nama, pencarian, panel filter yang bisa dibuka-tutup (kategori, gender, ukuran pakaian, warna, kondisi, rentang ukuran sepatu EU 20–50, dan lokasi bertemu) dengan badge *aktif*, urutan *Rekomendasi* / *Terbaru* / *Terlama* / *Kondisi terbaik*, serta paginasi 12 item.
- **Kartu katalog**: foto, status, jumlah request, kategori · ukuran · kondisi, pemilik (membuka profil publik), lokasi, tombol like, *Lihat detail*, dan *Ajukan swap*. Grid 1 kolom di HP, 2 kolom mulai 480 px, dan 3 kolom mulai 1280 px.
- **Disukai**: dibuka dari ikon hati di app bar. Berisi koleksi item yang disukai dengan pencarian; batal suka langsung menghapus kartu.
- **Tamu**: katalog bisa dilihat tanpa login. Aksi lain memunculkan dialog *Login atau Daftar Akun*.

### Endpoint yang dipakai

| Method | Endpoint | Kegunaan |
| :--- | :--- | :--- |
| `GET` | `/api/home/catalog/` | Katalog dengan filter, urutan, dan paginasi |
| `GET` | `/api/home/liked/` | Pakaian yang disukai |
| `POST` | `/api/home/items-for-swap/<id>/like/` | Suka atau batal suka |

## Modul Akun & Profil (Mobile)

### Fitur

- **Login, Register, dan mode tamu** dengan validasi yang sama dengan form Django (nomor HP unik, domisili dari daftar wilayah, aturan password).
- **Onboarding** setelah login pertama: sambutan, foto profil, nama tampilan, gaya favorit, serta ukuran pakaian dan sepatu.
- **Profil Saya**: identitas, preferensi, statistik (pakaian tersedia untuk swap, swap selesai, like didapatkan), kartu pakaian yang sedang ditawarkan, dan tombol *Lihat Profil Publik* serta *Edit dan Atur Profil*.
- **Edit Profil Kamu**: tab *Informasi Profil* (foto JPG/PNG maks. 5 MB, display name maks. 15 karakter, nomor HP, domisili, biografi maks. 300 karakter dengan penghitung, chip gaya dan ukuran) dan tab *Keamanan Akun* (ganti password, hapus akun dengan konfirmasi).
- **Profil publik**: identitas, preferensi, statistik, dan pakaian yang sedang ditawarkan. Nomor HP tidak pernah dikirim server.

### Endpoint yang dipakai

| Method | Endpoint | Kegunaan |
| :--- | :--- | :--- |
| `POST` | `/auth/login/`, `/auth/register/`, `/auth/logout/` | Login (mendapat token), daftar akun, dan logout (mencabut token) |
| `GET` | `/auth/profile/`, `/auth/profile/listings/` | Profil Saya dan pakaian yang ditawarkan |
| `GET`, `POST` | `/auth/profile/edit/` | Data form dan simpan Edit Profil (multipart) |
| `POST` | `/auth/password/` | Ganti password |
| `POST` | `/auth/delete/` | Hapus akun (request aktif ditolak otomatis) |
| `GET` | `/auth/u/<username>/` | Profil publik |
| `GET`, `POST` | `/api/home/onboarding/`, `.../profile/`, `.../sizes/`, `.../skip/` | Onboarding |

## Pengujian

| Lokasi | Cakupan |
| :--- | :--- |
| `test/digital_wardrobe/` | Aturan bisnis, klien API (header token, multipart, format error), provider, dan widget Lemari |
| `test/services/` | `AuthState`: login menyimpan token, login gagal, dan logout mencabut token |
| `test/outfit_calendar/` | Model jadwal, thumbnail, format tanggal |
| `test/items_for_swap/` | Model listing dan halaman Item Swap Saya |
| `test/swap_requests/` | Logika status dan halaman Permintaan Swap |
| `test/explore/` | Filter katalog, paginasi, kartu katalog, dan data Edit Profil |
| `test/onboarding/` | Data dan alur onboarding |
| `test/theme/` | Palet tema pink, penyimpanan pilihan tema, dan tombol toggle |
| `test/widget_test.dart` | Login, Register, navigasi semua tab, dan mode tamu |

Backend memiliki test terpisah di repositori Django, misalnya `PROJECTS/test_api.py` untuk CRUD API dan `PROJECTS/tests_api_infra.py` untuk format error, rate limit, dan dokumentasi API.

## Teknologi

- **Mobile**: Flutter 3.47.9, `provider`, `http`, `shared_preferences` (token login dan cache offline), `cached_network_image`, `image_picker`, dan `flutter_svg`
- **Backend dan web service**: Django 5.2 dan Django REST Framework, `drf-spectacular` (OpenAPI/Swagger), PostgreSQL, serta Cloudinary
- **CI/CD**: GitHub Actions (format, analyze, test, build APK, lalu terbit di GitHub Releases)
- **Website/backend PWS**: [SwapDrobe PWS](https://stephanie-revalina-swapdrobe.pws.cs.ui.ac.id/)

## Pengungkapan Penggunaan AI — Modul Digital Wardrobe (Mobile)

### Alat dan tujuan

- **Alat**: Claude (Anthropic), dipakai sebagai asisten pemrograman.
- **Tujuan**: mengubah modul Digital Wardrobe dari website Django menjadi aplikasi Flutter dengan logika dan desain yang sama, menulis test, dan menyusun rencana commit.

### Strategi prompt

- AI diberi akses baca ke repositori website (PROJECT_TK_PBP) dan repositori Flutter ini, serta rubrik penilaian, dengan instruksi bahwa logika dan desain harus sama persis dengan website dan hanya repositori Flutter yang boleh diubah.
- AI diminta membaca kode sumber yang menjadi acuan (`models.py`, `forms.py`, `views.py`, `serializers.py`, `api_views.py`, template, dan CSS), menjalankan website secara lokal untuk mengambil screenshot sebagai acuan desain, lalu menuliskan rujukan ke kode asal di komentar setiap aturan bisnis.
- Setiap perubahan tidak di-commit oleh AI; penanggung jawab modul meninjau dan melakukan commit sendiri.

### Keterbatasan AI dan perbaikan manual

- **Pada sesi pengerjaan awal modul ini, AI tidak bisa menjalankan Flutter** di lingkungannya. Pemeriksaan yang dilakukan AI terbatas pada cek sintaks Dart, pencocokan nama parameter dan import, serta uji alur request langsung ke server Django lokal (termasuk pemeriksaan CSRF dan `Referer` di HTTPS). `flutter analyze`, `flutter test`, dan uji aplikasi di perangkat dijalankan manual oleh penanggung jawab modul.
- **Hasil pemeriksaan manual pertama**: `flutter test` menemukan 1 test gagal (*null check* pada test refresh yang basi) karena kesalahan di kode test buatan AI; `flutter analyze` menemukan 5 info gaya penulisan (tanda `<id>` di komentar dokumentasi dan sintaks *null-aware element*). Semuanya diperbaiki sebelum di-commit.
- **Asumsi yang perlu diperhatikan**: status *Pakaian tidak tersedia* disimpulkan dari daftar swap request yang masih terlihat oleh user, karena API tidak menyediakan status ini secara langsung (lihat Catatan teknis).
- **Keputusan manusia**: filter default `color`/`gender` yang ada di `views.py` lokal (sisa latihan, belum di-commit) sengaja tidak diikuti; font Poppins diterapkan ke seluruh aplikasi mengikuti website.
- **Catatan**: pemeriksaan CSRF di atas berlaku untuk versi awal yang memakai sesi cookie. Sejak 9 Desember aplikasi memakai autentikasi token, sehingga CSRF tidak lagi diperlukan.

### Sesi perbaikan edge case (9 Desember)

- **Alat dan tujuan**: Claude (Anthropic), dipakai untuk meninjau modul terhadap rubrik penilaian, mencari bug dan *edge case*, lalu memperbaikinya di branch `fix-edge-cases`.
- **Strategi prompt**: AI diminta memeriksa logika dan *edge case* modul secara menyeluruh dan mencocokkannya dengan rubrik. Daftar temuan dibahas dulu dengan penanggung jawab, lalu setiap perbaikan dibuat sebagai commit terpisah beserta test-nya.
- **Yang diperbaiki**: tombol back Android yang bisa menutup halaman yang salah saat form sedang menyimpan; foto kamera yang sering melebihi 5 MB dan foto HEIC iPhone; hapus *optimistic* yang sebelumnya hanya memudar, kini langsung hilang dan bisa di-*rollback*; detail pakaian yang bisa *loading* tanpa akhir saat offline; detail outfit yang sempat menampilkan "tidak ditemukan" saat lemari belum dimuat; status lintas modul yang gagal dimuat tanpa pemberitahuan; jumlah pilihan di form outfit yang bisa berbeda dengan yang dikirim; serta pesan error untuk balasan server yang tidak terduga.
- **Keterbatasan**: AI tidak bisa menjalankan Flutter di lingkungannya, jadi `dart format`, `flutter analyze`, `flutter test`, dan uji di HP dijalankan manual oleh penanggung jawab sebelum push.

## Deklarasi Penggunaan AI — Modul Outfit Calendar (Mobile)

### Alat dan tujuan

- **Alat**: Claude (Anthropic), dipakai sebagai asisten pemrograman.
- **Tujuan**: membuat tampilan Flutter modul Outfit Calendar yang memakai API DRF yang sudah ada di backend, menulis unit test model, dan menyusun dokumentasi modul.

### Strategi prompt

- AI diberi akses baca ke repositori backend Django dan repositori Flutter ini, lalu diminta membaca `serializers.py` dan `api_views.py` modul Outfit Calendar sebagai kontrak data, serta `WardrobeApi` modul Digital Wardrobe sebagai cara mengirim request.
- AI diminta memakai ulang `WardrobeApi` daripada membuat klien HTTP baru, dan menjelaskan setiap bagian kode yang ditulis.
- Perubahan tidak di-commit oleh AI; penanggung jawab modul meninjau, menjalankan, dan melakukan commit sendiri.

### Keterbatasan AI dan perbaikan manual

- **Pada sesi pengerjaan awal modul ini, AI tidak bisa menjalankan Flutter** di lingkungannya, sehingga `flutter analyze`, `flutter test`, dan uji aplikasi dengan backend dijalankan manual oleh penanggung jawab modul.
- AI diminta menyamakan tampilan dengan `outfit_calendar/index.html` dan `outfit_calendar.css` website. Detail yang belum disamakan: efek *hover* "+ Jadwal" di tanggal kosong, serta halaman form dan detail yang di website berupa halaman/pop-up tersendiri (di aplikasi memakai halaman form dan *bottom sheet*).
- Saat itu API kalender belum mengirim foto pakaian, sehingga foto kolase diambil dari daftar outfit. Pada tahap penyamaan (lihat bagian berikut), backend menambahkan foto dan label pakaian ke `worn_items`, dan detail jadwal dipindah dari *bottom sheet* ke halaman tersendiri seperti website.

## Deklarasi Penggunaan AI — Penyamaan Semua Modul dengan Website & Infrastruktur API

### Alat dan tujuan

- **Alat**: Claude (Anthropic) di Claude Code, dipakai sebagai asisten pemrograman yang bisa membaca dan mengubah kedua repositori serta menjalankan perintah (`flutter analyze`, `flutter test`, dan test Django).
- **Tujuan**:
  - menyamakan logika dan tampilan modul Item Swap, Kalender Outfit, Jelajahi & Disukai, serta Akun & Profil dengan website;
  - menambahkan endpoint DRF yang belum ada (katalog, disukai, kandidat listing, detail listing, akun, dan profil publik);
  - menambahkan rate limit, format error global, dan dokumentasi Swagger;
  - melengkapi test dan README.

### Strategi prompt

- Instruksi utama penanggung jawab: aplikasi harus sama persis dengan website dalam logika dan tampilan, dan dikerjakan di branch `digital-wardrobe`.
- AI diminta membaca template, CSS, JavaScript, `views.py`, `forms.py`, dan serializer website sebagai acuan teks, urutan, ukuran, dan aturan bisnis, lalu menulis rujukan ke file asal di komentar kode.
- Pekerjaan dibagi per modul dengan urutan yang dipilih penanggung jawab: Item Swap → Kalender → Jelajahi + Disukai → Akun. Setiap modul diakhiri `flutter analyze`, `flutter test`, dan test Django.
- Keputusan yang mengubah perilaku ditanyakan dulu ke penanggung jawab, misalnya menambah endpoint di backend dan menghapus filter default warna/gender di `views.py`.
- AI tidak melakukan commit, push, atau deploy. Semuanya dilakukan penanggung jawab setelah meninjau perubahan.

### Keterbatasan AI dan perbaikan

- **Tidak diuji di perangkat**: AI hanya menjalankan analyzer, unit test, dan widget test. Kesamaan tampilan dicek dari template dan CSS, bukan dengan membandingkan screenshot di HP, sehingga uji manual di APK tetap diperlukan.
- **Kesalahan yang ditemukan dan diperbaiki selama pengerjaan**:
  - `flutter analyze` menandai `<id>` di komentar dokumentasi;
  - widget test lama gagal karena teks halaman berubah;
  - pencarian teks di `IndexedStack` menemukan banyak elemen sekaligus (diperbaiki dengan `skipOffstage: false`);
  - ada import ganda di satu file;
  - pembuatan skema OpenAPI awalnya error di 25 view karena view memakai wrapper `@api_view`, lalu diperbaiki dengan anotasi di `PROJECTS/api_schema.py`;
  - throttle sempat menghitung satu request dua kali (wrapper dan class view), lalu diperbaiki dan diberi test.
- **Perubahan format error** memengaruhi klien lama. Parser `ApiException` di Flutter dan JavaScript web Lemari serta Swap Request ikut disesuaikan, dan tetap bisa membaca format lama.
- **Test backend yang masih gagal** sudah gagal sebelum pekerjaan ini dan belum diperbaiki:
  - test Selenium (timeout browser);
  - `test_public_profile_requires_login` (test mengharapkan login, padahal halaman web bisa dibuka tamu);
  - dua test form lokasi di `home`;
  - satu test penyimpanan Cloudinary.

## Deklarasi Penggunaan AI — Modul Swap Request (Mobile)

### Alat dan tujuan

- **Alat**: Claude (Anthropic) di Claude Code, dipakai sebagai asisten pemrograman yang bisa membaca kedua repositori dan menjalankan `flutter analyze`, `flutter test`, serta test Django.
- **Tujuan**: memindahkan modul Swap Request dari website Django ke Flutter dengan logika dan tampilan yang sama. Cakupannya model data, repository untuk `/api/swap-requests/`, filter dan pengelompokan request, halaman utama, detail, form, dan request terkirim, ditambah test dan rencana commit.

### Strategi prompt

- Instruksi utama penanggung jawab: logika, desain, warna, dan interaksi harus sama dengan website. Perubahan di modul lain hanya boleh kalau memang diperlukan, dan AI tidak boleh melakukan `git add`/`commit`.
- AI diminta membaca `models.py`, `views.py`, `api_views.py`, serializer, template, CSS, dan JavaScript modul Swap Request di website sebagai acuan, lalu menuliskan rujukan ke file asal di komentar kode.
- Penanggung jawab meminta penjelasan untuk bagian yang belum dipahami sebelum melanjutkan. Contohnya cara kerja CI/CD GitHub Actions, alasan format kode dicek di CI, penyebab push ditolak, dan cara memperbaiki pesan commit.
- AI menyusun rencana commit bertahap. Penanggung jawab meninjau perubahan dan melakukan setiap commit, push, dan PR sendiri.

### Keterbatasan AI dan perbaikan

- **Kesalahan yang ditemukan saat pengujian**:
  - satu test gagal karena predikat pengelompokan request masuk yang salah;
  - `ListView` yang dirender malas (lazy) membuat elemen tidak ditemukan di test, diperbaiki dengan layar test yang lebih tinggi.

  Keduanya ditemukan lewat `flutter test` yang dijalankan penanggung jawab, lalu diperbaiki.
- **Tidak diuji di perangkat oleh AI**: AI hanya menjalankan analyzer, unit test, dan widget test. Uji alur lengkap dengan akun sungguhan di aplikasi dilakukan manual oleh penanggung jawab.
- **Keputusan manusia**: setelah mencoba aplikasi, penanggung jawab menambahkan badge notifikasi dan muat ulang daftar setiap tab Permintaan Swap dibuka, menampilkan halaman *item tidak tersedia* untuk pakaian atau listing yang sudah dihapus, serta merapikan tampilan di layar HP.

## Deklarasi Penggunaan AI — Modul Items for Swap (Mobile)

### Alat dan tujuan

- **Penanggung jawab**: Sultoni Rico Sabillilah.
- **Alat**: Claude (Anthropic), dipakai sebagai asisten pemrograman.
- **Tujuan**: membuat versi Flutter modul Items for Swap yang memakai API DRF backend: model listing, repository `/api/items-for-swap/`, halaman Item Swap Saya, form tawarkan dan edit, serta halaman detail item swap.

### Strategi prompt

- AI diberi kontrak data dari serializer dan endpoint Items for Swap di backend, lalu diminta menyusun model, repository, dan halaman per bagian (daftar, form tambah, form edit, detail).
- AI diminta memakai klien HTTP bersama (`WardrobeApi`) supaya request membawa autentikasi yang sama dengan modul lain.
- Hasil AI ditinjau dan dijalankan sendiri oleh penanggung jawab sebelum di-commit dan dibuat pull request.

### Keterbatasan AI dan perbaikan manual

- AI tidak menguji alur di perangkat. Uji tawarkan pakaian, edit, dan kembalikan ke lemari dengan akun sungguhan dilakukan manual di aplikasi.
- **Perbaikan setelah implementasi awal** (dari riwayat commit):
  - pemilihan saran *autocomplete* lokasi yang tidak tersimpan diperbaiki sendiri oleh penanggung jawab;
  - peringatan `unnecessary_underscores` dari `flutter analyze` dan *overflow* pada tampilan gagal muat diperbaiki;
  - tampilan Item Swap Saya, form, dan detail disamakan dengan website (lihat bagian *Penyamaan Semua Modul dengan Website*).

## Deklarasi Penggunaan AI — Modul Manajemen Akun & Autentikasi (Mobile)

### Alat dan tujuan

- **Penanggung jawab**: Iqbal Virdiansyah.
- **Alat**: Claude (Anthropic), dipakai sebagai asisten pemrograman.
- **Tujuan**: menyiapkan koneksi aplikasi ke backend Django, membuat halaman Login dan Register yang sama dengan website, `AuthGate`, halaman Profil Saya dari `/auth/profile/`, dan mode tamu *Lanjutkan Tanpa Akun*, beserta widget test-nya.

### Strategi prompt

- AI diminta menyamakan halaman Login dan Register dengan template dan validasi form di website (nomor HP, domisili, aturan password).
- Pekerjaan dipecah per bagian: koneksi backend, halaman Login/Register, token tema dan widget bersama modul Akun, Profil Saya, lalu mode tamu.
- AI diminta menulis widget test untuk alur Login, Register, navigasi tab, dan mode tamu. Penanggung jawab menjalankan test, meninjau hasil, dan melakukan commit sendiri.

### Keterbatasan AI dan perbaikan manual

- Versi awal memakai sesi cookie (`CookieRequest` dari pbp_django_auth). Autentikasi kemudian diganti menjadi token: `AuthState` menyimpan token di perangkat dan setiap request mengirim header `Authorization: Token <key>`.
- Widget test Login, Register, dan mode tamu perlu diperbarui setelah tampilan disamakan dengan website, karena teks halaman berubah.
- Tampilan Edit Profil dan Keamanan Akun disamakan dengan website pada tahap penyamaan, lalu dirapikan lagi untuk layar HP.

## Deklarasi Penggunaan AI — Onboarding, CI/CD, dan Perbaikan Lintas Modul (Mobile)

### Alat dan tujuan

- **Penanggung jawab**: Muhammad Zahran Affan.
- **Alat**: Claude (Anthropic) di Claude Code, dipakai sebagai asisten pemrograman (alat yang sama dengan modul Swap Request).
- **Tujuan**:
  - onboarding setelah login pertama: model dan repository onboarding, gaya dan widget bersama, langkah sambutan, profil, dan ukuran, beserta test;
  - CI/CD GitHub Actions: cek format, `flutter analyze`, dan test di setiap pull request, lalu build APK bertanda tangan dan terbit di GitHub Releases setiap merge ke `main`;
  - perbaikan lintas modul di branch `fix-edge-cases`, misalnya penggantian autentikasi sesi menjadi token, halaman item yang sudah dihapus, splash screen, dan tampilan HP.

### Strategi prompt

- Untuk onboarding, AI diminta mengikuti alur onboarding website dan endpoint `/api/home/onboarding/`, lalu membangunnya bertahap: data dan repository, gaya dan widget, langkah-langkah, menampilkannya setelah login pertama, kemudian test.
- Untuk CI/CD, AI diminta menjelaskan cara kerja GitHub Actions dan menyesuaikan workflow dengan panduan asdos (keystore dari repository secrets, `API_URL`, dan GitHub Release).
- Untuk penggantian autentikasi, AI diminta mengganti sesi `pbp_django_auth` dengan token di semua modul tanpa mengubah perilaku halaman, lalu menyesuaikan test.
- AI tidak melakukan commit, push, atau merge. Semuanya dilakukan penanggung jawab setelah meninjau perubahan.

### Keterbatasan AI dan perbaikan manual

- `flutter analyze` di CI sempat berbeda dengan di laptop karena versi Flutter berbeda, jadi versi Flutter di workflow dikunci ke 3.47.9.
- Build APK sempat gagal karena *rate limit* (429) dari Maven, lalu diperbaiki dengan cache Gradle.
- Alur rilis APK disesuaikan ulang agar sama dengan panduan asdos.
- Format kode dirapikan dengan `dart format` dan `dart fix` agar lolos cek format di CI.
