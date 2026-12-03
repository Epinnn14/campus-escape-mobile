# Gladi end-to-end sebelum hari acara

Tujuan: memastikan alur lengkap **admin + beberapa HP peserta** jalan dari awal sampai akhir, memakai build yang sama dengan yang akan dibagikan. Lakukan minimal sekali, idealnya di jaringan Wi-Fi kampus yang akan dipakai.

**Yang dibutuhkan:** 2 HP Android (APK dari halaman Releases), 1 iPhone atau laptop (versi web lewat QR), 1 perangkat untuk admin (boleh salah satu HP), akun admin Firebase.

Catat hasil tiap langkah: lolos / gagal + tangkapan layar kalau gagal.

## A. Persiapan (admin)

- [ ] APK yang terpasang adalah versi terbaru: nomor versi di bawah tombol Mulai (atau di tab Profil) sama dengan halaman Releases, dan versi web menampilkan nomor yang sama.
- [ ] Buka app → ikon kunci → login username + password → masuk ke daftar acara.
- [ ] Buat acara baru (nama kunjungan + kode 3 huruf + 3 angka). Kode tampil besar dan bisa disalin.
- [ ] Atur ruangan: matikan 1 ruangan, lalu nyalakan lagi (dipakai di langkah C).

## B. Peserta masuk

- [ ] HP 1 (Android): isi nama, no HP, sekolah, kode acara → masuk ke Home.
- [ ] HP 2 (Android): sama, dengan nama berbeda.
- [ ] iPhone / laptop (web): buka lewat QR → kolom kode acara muncul → masuk dengan kode yang sama
- [ ] Kode salah / acara tidak ada → pesan error, tidak bisa lanjut.
- [ ] Kode `FREE` → masuk tanpa acara, muncul pemberitahuan skor hanya tersimpan di perangkat.
- [ ] Di panel admin, ketiga peserta muncul di daftar peserta live.

## C. Bermain

- [ ] HP 1 menyelesaikan Ruang 1 → skor muncul di Leaderboard HP 2 dan di panel admin tanpa perlu refresh.
- [ ] Admin mematikan satu ruangan → di HP peserta ruangan itu hilang dari peta tanpa menutup app.
- [ ] Matikan internet HP 1, selesaikan 1 ruangan, nyalakan lagi → skor terkirim sendiri.
- [ ] Tutup paksa app di HP 2 → buka lagi → progres dan sesi acara masih ada.
- [ ] Satu peserta menyelesaikan semua ruangan → halaman Ringkasan + sertifikat PDF bisa dibuka dan dibagikan.

## D. Penutupan (admin)

- [ ] Tetapkan pemenang dari leaderboard → banner pemenang muncul di semua HP.
- [ ] Lihat CSV → tabel berisi semua peserta lengkap dengan no HP.
- [ ] Unduh CSV → file bisa dibuka di Excel / Google Sheets (nama dan no HP tidak rusak).
- [ ] Tutup acara → peserta masih bisa main, banner "ditutup admin" muncul, skor baru tidak tersimpan.
- [ ] Hapus semua peserta acara (hanya bisa saat acara ditutup) → daftar peserta kosong, acara tetap ada.
- [ ] Keluar dari panel admin → klik ikon kunci lagi → diminta login ulang.

## E. Pembaruan app

- [ ] Pasang APK versi berikutnya di atas versi yang sudah terpasang **tanpa uninstall** → berhasil dan progres tetap ada. (Hanya berlaku antar-APK yang ditandatangani kunci rilis yang sama, mulai 0.9.4.)

## Kalau ada yang gagal

Catat perangkat (merek, versi Android/iOS), langkah yang gagal, dan pesan error yang terlihat. Untuk masalah koneksi Firebase lihat bagian troubleshooting di `docs/FIREBASE_SETUP.md`.
