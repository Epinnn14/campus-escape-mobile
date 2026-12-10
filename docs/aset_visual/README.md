# Aset visual Campus Escape

Salinan semua foto, logo, dan ikon yang **dipakai** app, dikumpulkan di satu tempat untuk dokumentasi dan laporan. Disalin pada 10 Desember 2026 (versi 0.9.6).

> Ini salinan. File yang benar-benar dibaca app ada di lokasi pada kolom "Lokasi asli"; kalau sebuah gambar diganti, ganti di lokasi aslinya, lalu salin ulang ke sini.

## Foto (`foto/`)

| File | Ukuran (px) | Isi | Dipakai di | Lokasi asli |
|---|---|---|---|---|
| `campus_hero.jpg` | 495×619 | Foto gedung BINUS @Bekasi (tegak) | Carousel foto di Home dan tab Kampus | `assets/images/gallery/` |
| `campus_hero_wide.jpg` | 495×346 | Foto gedung BINUS @Bekasi (melebar) | Bagian atas halaman awal (Landing) | `assets/images/gallery/` |
| `campus_01.jpg` | 1200×674 | Library | Carousel foto fasilitas | `assets/images/gallery/` |
| `campus_02.jpg` | 953×536 | Classroom | Carousel foto fasilitas | `assets/images/gallery/` |
| `campus_03.jpg` | 708×398 | Computer Lab | Carousel foto fasilitas | `assets/images/gallery/` |
| `campus_04.jpg` | 1200×675 | Conference Room | Carousel foto fasilitas | `assets/images/gallery/` |
| `campus_05.jpg` | 1200×674 | Creative Class | Carousel foto fasilitas | `assets/images/gallery/` |
| `certificate_back_bg.jpg` | 1404×993 | Foto gedung yang dipudarkan (turunan dari campus_hero_wide.jpg) | Latar halaman belakang sertifikat | `assets/images/gallery/` |
| `socs_profile_poster.jpg` | 960×540 | Poster video profil SoCS | Kartu video di tab Kampus, sebelum video diputar | `assets/video/` |
| `dosen_01.jpg` | 300×300 | Kristien Margi Suryaningrum, S.Kom., M.Cs. | Daftar dosen di tab Kampus | `assets/images/lecturers/` |
| `dosen_02.jpg` | 300×300 | Said Achmad, S.Kom., M.Kom. | Daftar dosen di tab Kampus | `assets/images/lecturers/` |
| `dosen_03.jpg` | 300×300 | Panji Arisaputra, S.Kom., M.Kom. | Daftar dosen di tab Kampus | `assets/images/lecturers/` |
| `dosen_04.jpg` | 300×300 | Pandu Wicaksono, S.Kom., M.Kom. | Daftar dosen di tab Kampus | `assets/images/lecturers/` |
| `dosen_05.jpg` | 300×300 | Zahra Nabila Izdihar, S.T., M.Kom. | Daftar dosen di tab Kampus | `assets/images/lecturers/` |

## Logo (`logo/`)

| File | Ukuran (px) | Isi | Dipakai di | Lokasi asli |
|---|---|---|---|---|
| `binus.png` | 843×513 | Logo BINUS UNIVERSITY bergaris silang (berwarna) | Halaman awal (Landing), Peta, kiri atas sertifikat | `assets/images/logos/` |
| `himti.png` | 506×522 | Logo HIMTI | Peta dan bagian HIMTI di tab Kampus | `assets/images/logos/` |
| `binus_emblem_watermark.png` | 980×568 | Emblem BINUS bergaris silang, dibuat samar (alpha 9%) | Latar halaman depan sertifikat | `assets/images/logos/` |
| `binus_socs_black.png` | 756×272 | Logo hitam BINUS UNIVERSITY School of Computer Science (latar transparan) | Halaman belakang sertifikat | `assets/images/logos/` |
| `binus_emblem_garis.png` | 245×142 | Emblem BINUS bergaris silang tanpa tulisan | Sumber untuk membuat ikon app | `docs/branding/` |

## Ikon app (`ikon/`)

| File | Ukuran (px) | Isi | Dipakai di | Lokasi asli |
|---|---|---|---|---|
| `ikon_app_1024.png` | 1024×1024 | Ikon app ukuran terbesar | iOS (App Store / layar utama) | `ios/Runner/Assets.xcassets/AppIcon.appiconset/` |
| `ikon_app_512.png` | 512×512 | Ikon app | Web / PWA | `web/icons/Icon-512.png` |
| `ikon_app_192.png` | 192×192 | Ikon app | Web / PWA, juga ukuran ikon Android xxxhdpi | `web/icons/Icon-192.png` |
| `ikon_app_maskable_512.png` | 512×512 | Ikon app dengan ruang kosong lebih lebar | PWA Android (ikon bisa dipotong bulat) | `web/icons/Icon-maskable-512.png` |
| `ikon_android_adaptive_foreground_432.png` | 432×432 | Lapisan depan adaptive icon | Android 8+ (launcher memotong bentuknya sendiri) | `android/app/src/main/res/mipmap-xxxhdpi/` |
| `favicon_32.png` | 32×32 | Favicon | Tab browser versi web | `web/favicon.png` |
| `ikon_windows.ico` | 256×256 | Ikon aplikasi Windows (16–256 px) | CampusEscape.exe | `windows/runner/resources/app_icon.ico` |

## Yang tidak berupa file gambar

- **Ikon di dalam app** (tombol, navigasi, ikon ruangan): font Material Icons bawaan Flutter, bukan file gambar.
- **Robot avatar** (12 warna) dan **tekstur latar sirkuit**: digambar dengan kode (`RobotMark`, `AppBackdrop`).
- **Video profil SoCS**: `assets/video/socs_profile.mp4` (±7 MB), tidak disalin ke sini karena ukurannya.

## Catatan sumber

- Foto fasilitas dan video profil berasal dari tim SoCS; foto dosen dari halaman resmi program CSSE BINUS @Bekasi (lihat README project).
- Logo BINUS berwarna (bergaris silang) dan logo hitam School of Computer Science berasal dari file yang diberikan pengelola project. File logo berwarna beresolusi kecil (286 px), jadi agak lembut di ukuran besar.
- Logo lama dan logo yang tidak dipakai disimpan di `docs/branding/`.
