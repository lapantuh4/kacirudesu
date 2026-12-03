import '../config/supabase_config.dart';

/// Mengubah nilai kolom `products.image` menjadi URL yang bisa dimuat Flutter.
///
/// Gambar baru disimpan sebagai URL publik Supabase Storage (absolut), sehingga
/// langsung dipakai. Path relatif lama (jika ada) diarahkan ke bucket gambar.
String? resolveProductImageUrl(String? rawUrl) {
  if (rawUrl == null || rawUrl.trim().isEmpty) {
    return null;
  }

  final value = rawUrl.trim();

  if (value.startsWith('http://') || value.startsWith('https://')) {
    return value;
  }

  final path = value.startsWith('/') ? value.substring(1) : value;

  return '${SupabaseConfig.url}/storage/v1/object/public/'
      '${SupabaseConfig.productImagesBucket}/$path';
}
