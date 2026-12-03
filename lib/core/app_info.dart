/// Info app yang tampil di UI.
abstract class AppInfo {
  /// Harus sama dengan `version:` di pubspec.yaml (bagian sebelum `+`).
  /// Dijaga oleh test/app_info_test.dart, jadi kalau lupa menyamakan, CI gagal.
  static const version = '0.9.5';
}
