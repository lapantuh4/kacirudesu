import 'package:supabase_flutter/supabase_flutter.dart';

import 'api_client.dart';

/// Statistik dashboard lewat RPC `dashboard_stats` (hanya admin).
class DashboardService {
  SupabaseClient get _client => Supabase.instance.client;

  Future<Map<String, dynamic>> getStats() async {
    try {
      final result = await _client.rpc('dashboard_stats');

      if (result is Map) return Map<String, dynamic>.from(result);

      if (result is List && result.isNotEmpty && result.first is Map) {
        return Map<String, dynamic>.from(result.first as Map);
      }

      throw const ApiException('Respons dashboard tidak valid.');
    } catch (error) {
      throw toApiException(error);
    }
  }
}
