# SwapDrobe — Aplikasi Mobile

**Kelompok C12 PBP**

*“Swap what you have, keep it in the loop”*

SwapDrobe adalah aplikasi mobile untuk mengelola *wardrobe* digital, menyusun dan menjadwalkan *outfit*, serta melakukan tukar pakaian layak pakai dengan pengguna lain melalui *swap request*. Aplikasi ini membantu pengguna memaksimalkan pakaian yang dimiliki dan mendorong penggunaan fashion yang lebih berkelanjutan.

Aplikasi mobile dibuat dengan Flutter dan dirancang untuk menggunakan web service Django REST Framework (DRF) pada proyek website PWS SwapDrobe. Setelah integrasi endpoint selesai, aplikasi mobile dan website akan memakai backend serta sumber data yang sama.

## Tautan

- **Repositori aplikasi Flutter**: [PROYEK-AKHIR-SEMESTER-PBP](https://github.com/pbp-kelompok-c12-26/PROYEK-AKHIR-SEMESTER-PBP)
- **Website PWS / layanan backend**: [stephanie-revalina-swapdrobe.pws.cs.ui.ac.id](https://stephanie-revalina-swapdrobe.pws.cs.ui.ac.id/)
- **Desain Figma SwapDrobe**: [Figma Mobile Design SwapDrobe](https://www.figma.com/design/IYIk4KFx26bL2SRAvCVp8v/Prototype-Mobile-Apps-PBP---C12?node-id=2001-733&t=9jV1ZNbDW1iXOORr-1) *(tautan dari proyek website; perbarui jika tersedia tautan khusus desain mobile)*
- **APK**: [GitHub Actions — workflow CI](https://github.com/pbp-kelompok-c12-26/PROYEK-AKHIR-SEMESTER-PBP/actions/workflows/main.yaml)
  - APK release dibuat otomatis oleh GitHub Actions setiap ada push ke `main`, setelah format, analisis, dan test lulus.
  - Tautan mengarah ke halaman Actions, bukan langsung ke file APK, karena setiap build menghasilkan artefak dengan tautan baru dan artefak lama kedaluwarsa setelah 90 hari.
  - Cara mengunduh: buka run teratas yang berstatus hijau ✅ → bagian **Artifacts** → unduh **`app-release-apk`** (berisi `app-release.apk`; perlu login GitHub).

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
| Wardrobe Digital, Jelajahi & Onboarding | Stephanie Revalina Tamus | Koleksi pakaian dan *outfit* pribadi, onboarding, serta halaman Jelajahi. |
| Outfit Calendar | Nafisa Naila Andian | Menjadwalkan *outfit*, melihat kalender, dan mencatat riwayat pemakaian. |
| Items for Swap | Sultoni Rico Sabillilah | Menawarkan pakaian untuk ditukar, melihat daftar item, dan mengelola penawaran. |
| Swap Request | Muhammad Zahran Affan | Mengajukan dan mengelola permintaan tukar, perubahan status, serta konfirmasi pertukaran. |
| Jelajahi & Disukai (kolaborasi) | Stephanie Revalina Tamus & Muhammad Zahran Affan | Katalog item swap pengguna lain, pencarian/filter, dan daftar item yang disukai. |

## Fitur Teknis per Modul

Fitur berikut merangkum aturan bisnis dan perilaku teknis SwapDrobe yang berasal dari proyek website PTS. Aplikasi Flutter akan mengakses data dan operasi tersebut melalui endpoint DRF di PWS.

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
- Onboarding setelah registrasi mencakup pengenalan aplikasi, pengaturan profil, serta preferensi gaya dan ukuran; alur onboarding dikerjakan bersama halaman Home oleh Stephanie.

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
- **Admin**: Mengelola data dan akun melalui Django Admin pada proyek website PWS. Admin bukan alur utama pengguna aplikasi mobile.

## Integrasi Aplikasi Mobile dengan Website PWS

Website PWS SwapDrobe menjadi backend dan sumber data bersama. Aplikasi Flutter dirancang sebagai klien endpoint DRF pada proyek Django PWS; aplikasi tidak akan menggunakan data modul statis.

Alur data:

1. Pengguna melakukan aksi pada halaman modul di aplikasi Flutter, misalnya melihat pakaian, membuat jadwal, atau mengirim *swap request*.
2. Flutter mengirim HTTP request ke endpoint DRF untuk modul terkait. Operasi baca menggunakan `GET`; operasi tambah, ubah, dan hapus menggunakan method HTTP sesuai kontrak endpoint, seperti `POST`, `PUT`/`PATCH`, dan `DELETE`.
3. DRF memvalidasi data dan hak akses, lalu Django membaca atau memperbarui data pada database proyek PWS.
4. DRF mengirim response JSON ke aplikasi Flutter. Aplikasi menampilkan hasilnya dan memperbarui tampilan berdasarkan response tersebut.

Setelah integrasi selesai, perubahan data dari website maupun aplikasi mobile akan tersimpan pada backend yang sama. Setiap modul akan mengakses endpoint sesuai kontrak API DRF pada proyek PWS; Flutter tidak mengakses database secara langsung.

## Modul Digital Wardrobe (Mobile)

Modul Lemari di aplikasi mobile adalah versi Flutter dari halaman Digital Wardrobe di website. Aturan bisnis, teks, dan desainnya mengikuti website; perbedaannya hanya pada platform. Semua data diambil dari API DRF yang sama, jadi perubahan dari aplikasi langsung terlihat di website dan sebaliknya.

### Fitur

- **Lemari Digital Saya**: statistik jumlah pakaian, outfit, dan pakaian yang tersedia untuk swap; tab Koleksi Pakaian dan Koleksi Outfit.
- **Koleksi Pakaian**: filter *Semua pakaian* / *Jarang dipakai* (lebih dari 90 hari tidak dipakai), pencarian nama atau deskripsi dengan *debounce* 350 ms, filter kategori, urutan Terbaru / Terlama / Nama A–Z, dan tombol *Muat lebih banyak* (12 kartu per halaman).
- **Tambah dan edit pakaian**: foto dari kamera atau galeri (JPG/PNG, maksimal 5 MB), ukuran XS–XXL atau ukuran sepatu EU 20–50, gender, kondisi, warna, dan deskripsi. Pesan validasi sama dengan form Django.
- **Hapus pakaian**: pakaian yang pernah dipakai di outfit atau Kalender Outfit diarsipkan (*soft delete*) dan tetap tampil di sana dengan status *Sudah dihapus dari lemari*; pakaian lain dihapus permanen.
- **Hapus banyak**: tekan lama kartu atau tombol *Pilih*, lalu *Pilih semua* / *Hapus terpilih* (maksimal 50).
- **Pakaian terkunci**: pakaian yang dipakai swap request Pending/Awaiting tidak bisa diedit, dihapus, atau dipilih.
- **Koleksi Outfit**: kolase 1–5 foto, label status pakaian (*Sedang ditawarkan*, *Sudah dihapus dari lemari*, *Pakaian tidak tersedia*), tambah/edit outfit berisi 1–5 pakaian, dan tombol *Pakai untuk Outfit* dari detail pakaian.
- **Hapus outfit**: peringatan jumlah jadwal mendatang di Kalender Outfit yang ikut terhapus dan riwayat yang tetap tersimpan.
- **Pengalaman mobile**: *pull-to-refresh*, geser kiri/kanan untuk pindah tab, cubit untuk memperbesar foto, cache offline (isi lemari dan foto tetap tampil tanpa internet), dan *optimistic UI* (kartu langsung memudar saat dihapus sebelum server menjawab).
- **Responsif**: grid 1 kolom di HP kecil, 2 kolom mulai lebar 480 px, dan 4 kolom mulai 1024 px, sama dengan breakpoint website.

### Struktur kode

```
lib/digital_wardrobe/
├── models/          # ClothingItem, Outfit, pilihan (choices), WardrobeContext
├── logic/           # aturan bisnis murni: filter, status, validasi, kolase
├── data/            # WardrobeApi (HTTP + sesi + CSRF), repository, cache offline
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

- **Sesi dan CSRF**: API memakai `SessionAuthentication`, sehingga POST/PATCH/DELETE wajib membawa header `X-CSRFToken`; di HTTPS Django juga memeriksa header `Referer`. `pbp_django_auth` tidak mengirim keduanya dan tidak punya PATCH/DELETE/multipart, jadi modul ini memakai `WardrobeApi` yang mengambil cookie sesi dari `CookieRequest` (login yang sama) lalu menambahkan kedua header tersebut. Backend tidak diubah.
- **Data lintas modul**: serializer Digital Wardrobe tidak memuat status terkunci, ditawarkan, sudah di-swap, dan jumlah jadwal yang dihitung `views.py` di website. Aplikasi menyusunnya dari endpoint baca modul lain. Kalau swap request sudah disembunyikan oleh user, pakaian yang sudah di-swap bisa tampil sebagai *Sudah dihapus dari lemari*.
- **Tanggal**: ditampilkan dalam UTC karena `TIME_ZONE` server adalah UTC, sehingga sama dengan website.
- **Platform**: dibuat untuk APK Android. Di Flutter Web, simpan dan hapus ke PWS tidak berjalan karena cookie CSRF berada di domain lain.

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
- **Detail jadwal** (bottom sheet): nama outfit, pakaian yang dipakai, dan catatan. Nama pakaian diambil dari *snapshot* `ScheduledItem`, sehingga pakaian yang sudah dihapus tetap tampil dengan keterangan *sudah dihapus dari lemari*.
- **Tambah, ubah, dan hapus jadwal**: form berisi tanggal, outfit dari koleksi Digital Wardrobe, dan catatan opsional (maks. 200 karakter). Error dari server, misalnya tanggal yang sudah punya jadwal, ditampilkan di bawah field yang bersangkutan.
- **Sesi habis**: kalau server membalas 401/403, sesi dihapus dan user diarahkan ke halaman Login.

### Struktur kode

```
lib/outfit_calendar/
  models/outfit_schedule.dart        # OutfitSchedule, ScheduledItem, OutfitOption, format tanggal
  data/calendar_repository.dart      # request ke API DRF (memakai WardrobeApi)
  screens/calendar_screen.dart       # tab Kalender: kalender, jadwal mendatang, detail, hapus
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
| `POST` | `/api/outfit-calendar/schedules/` | Membuat jadwal |
| `PATCH` | `/api/outfit-calendar/schedules/<id>/` | Mengubah jadwal |
| `DELETE` | `/api/outfit-calendar/schedules/<id>/` | Menghapus jadwal |
| `GET` | `/api/digital-wardrobe/outfits/` | Pilihan outfit di form dan foto kolase di kalender |

Request memakai `WardrobeApi` dari modul Digital Wardrobe supaya cookie sesi, token CSRF, serta method `PATCH` dan `DELETE` ditangani dengan cara yang sama. Pembaruan `last_worn_date` dan penyimpanan *snapshot* dilakukan oleh backend.

```bash
flutter test test/outfit_calendar
```

## Teknologi

- **Mobile**: Flutter
- **Backend dan web service**: Django REST Framework pada proyek Django PWS SwapDrobe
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

- **AI tidak bisa menjalankan Flutter** di lingkungannya. Pemeriksaan yang dilakukan AI terbatas pada cek sintaks Dart, pencocokan nama parameter dan import, serta uji alur request langsung ke server Django lokal (termasuk pemeriksaan CSRF dan `Referer` di HTTPS). `flutter analyze`, `flutter test`, dan uji aplikasi di perangkat dijalankan manual oleh penanggung jawab modul.
- **Hasil pemeriksaan manual pertama**: `flutter test` menemukan 1 test gagal (*null check* pada test refresh yang basi) karena kesalahan di kode test buatan AI; `flutter analyze` menemukan 5 info gaya penulisan (tanda `<id>` di komentar dokumentasi dan sintaks *null-aware element*). Semuanya diperbaiki sebelum di-commit.
- **Asumsi yang perlu diperhatikan**: status *Pakaian tidak tersedia* disimpulkan dari daftar swap request yang masih terlihat oleh user, karena API tidak menyediakan status ini secara langsung (lihat Catatan teknis).
- **Keputusan manusia**: filter default `color`/`gender` yang ada di `views.py` lokal (sisa latihan, belum di-commit) sengaja tidak diikuti; font Poppins diterapkan ke seluruh aplikasi mengikuti website.

## Pengungkapan Penggunaan AI — Modul Outfit Calendar (Mobile)

### Alat dan tujuan

- **Alat**: Claude (Anthropic), dipakai sebagai asisten pemrograman.
- **Tujuan**: membuat tampilan Flutter modul Outfit Calendar yang memakai API DRF yang sudah ada di backend, menulis unit test model, dan menyusun dokumentasi modul.

### Strategi prompt

- AI diberi akses baca ke repositori backend Django dan repositori Flutter ini, lalu diminta membaca `serializers.py` dan `api_views.py` modul Outfit Calendar sebagai kontrak data, serta `WardrobeApi` modul Digital Wardrobe sebagai cara mengirim request.
- AI diminta memakai ulang `WardrobeApi` daripada membuat klien HTTP baru, dan menjelaskan setiap bagian kode yang ditulis.
- Perubahan tidak di-commit oleh AI; penanggung jawab modul meninjau, menjalankan, dan melakukan commit sendiri.

### Keterbatasan AI dan perbaikan manual

- **AI tidak bisa menjalankan Flutter** di lingkungannya, sehingga `flutter analyze`, `flutter test`, dan uji aplikasi dengan backend dijalankan manual oleh penanggung jawab modul.
- AI diminta menyamakan tampilan dengan `outfit_calendar/index.html` dan `outfit_calendar.css` website. Detail yang belum disamakan: efek *hover* "+ Jadwal" di tanggal kosong, serta halaman form dan detail yang di website berupa halaman/pop-up tersendiri (di aplikasi memakai halaman form dan *bottom sheet*).
- API kalender tidak mengirim foto pakaian, sehingga foto kolase diambil dari daftar outfit (`/api/digital-wardrobe/outfits/`); pakaian yang sudah tidak ada di outfit mana pun tampil tanpa foto.
