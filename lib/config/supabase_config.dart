/// Konfigurasi koneksi langsung ke Supabase.
///
/// Kunci yang dipakai adalah *publishable key* (aman untuk aplikasi klien),
/// bukan service key. Semua akses data dibatasi oleh Row Level Security.
class SupabaseConfig {
  SupabaseConfig._();

  static const String url = 'https://tgoaiyqnvqtrjcjrvaqr.supabase.co';

  /// Publishable key (pengganti anon key). Aman disematkan di aplikasi.
  static const String anonKey =
      'sb_publishable_TroKpdU2Lx8PbycuTANpjw_0Kp4e1VH';

  /// Bucket Supabase Storage untuk gambar produk.
  static const String productImagesBucket = 'product-images';
}
