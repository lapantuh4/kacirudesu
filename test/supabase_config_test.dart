import 'package:flutter_test/flutter_test.dart';
import 'package:kaciru_desu/config/supabase_config.dart';

void main() {
  test('konfigurasi Supabase terisi dengan benar', () {
    expect(SupabaseConfig.url, startsWith('https://'));
    expect(SupabaseConfig.url, endsWith('.supabase.co'));
    expect(SupabaseConfig.anonKey, isNotEmpty);
    expect(SupabaseConfig.anonKey, startsWith('sb_publishable_'));
    expect(SupabaseConfig.productImagesBucket, 'product-images');
  });
}