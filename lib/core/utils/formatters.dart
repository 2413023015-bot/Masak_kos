import 'package:intl/intl.dart';

/// Kumpulan helper pemformatan mata uang Rupiah dan durasi masak.
class AppFormatters {
  const AppFormatters._();

  static final NumberFormat _idrNumberFormat = NumberFormat.decimalPattern('id');

  /// Mengubah angka biaya menjadi format Rupiah, mis. `Rp 8.000`.
  static String formatRupiah(int amount) {
    return 'Rp ${_idrNumberFormat.format(amount)}';
  }

  /// Mengubah durasi menit menjadi label ringkas berbahasa Indonesia.
  static String formatDuration(int minutes) {
    return '$minutes menit';
  }
}
