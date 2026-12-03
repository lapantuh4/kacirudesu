import 'dart:math';

import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/supabase_config.dart';
import '../models/food.dart';
import 'api_client.dart';

/// Produk + gambar disimpan langsung di Supabase (tabel `products` dan
/// Storage bucket `product-images`).
class ProductService {
  static const String _columns =
      'id,title,description,price,capital_price,stock,image';

  SupabaseClient get _client => Supabase.instance.client;

  Future<List<Food>> getProducts() async {
    try {
      final rows = await _client
          .from('products')
          .select(_columns)
          .order('created_at', ascending: false)
          .order('id', ascending: false);

      return rows
          .map((row) => Food.fromJson(Map<String, dynamic>.from(row)))
          .toList();
    } catch (error) {
      throw toApiException(error);
    }
  }

  Future<Food> createProduct({
    required String title,
    required String description,
    required int price,
    required int capitalPrice,
    required int stock,
    required XFile image,
  }) async {
    try {
      final imageUrl = await _uploadImage(image);

      final row = await _client
          .from('products')
          .insert({
            'title': title,
            'description': description,
            'price': price,
            'capital_price': capitalPrice,
            'stock': stock,
            'image': imageUrl,
          })
          .select(_columns)
          .single();

      return Food.fromJson(Map<String, dynamic>.from(row));
    } catch (error) {
      throw toApiException(error);
    }
  }

  Future<Food> updateProduct({
    required int id,
    required String title,
    required String description,
    required int capitalPrice,
    required int price,
    required int stock,
    XFile? image,
  }) async {
    try {
      final data = <String, dynamic>{
        'title': title,
        'description': description,
        'price': price,
        'capital_price': capitalPrice,
        'stock': stock,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      };

      if (image != null) {
        data['image'] = await _uploadImage(image);
      }

      final row = await _client
          .from('products')
          .update(data)
          .eq('id', id)
          .select(_columns)
          .single();

      return Food.fromJson(Map<String, dynamic>.from(row));
    } catch (error) {
      throw toApiException(error);
    }
  }

  Future<void> deleteProduct(int id) async {
    try {
      await _client.from('products').delete().eq('id', id);
    } catch (error) {
      throw toApiException(error);
    }
  }

  Future<String> _uploadImage(XFile image) async {
    final bytes = await image.readAsBytes();
    final path = _buildObjectPath(image.name);

    final storage = _client.storage.from(SupabaseConfig.productImagesBucket);

    await storage.uploadBinary(
      path,
      bytes,
      fileOptions: FileOptions(
        contentType: _contentType(image),
        upsert: false,
      ),
    );

    return storage.getPublicUrl(path);
  }

  String _buildObjectPath(String originalName) {
    final dot = originalName.lastIndexOf('.');
    final ext = dot >= 0 && dot < originalName.length - 1
        ? originalName.substring(dot + 1).toLowerCase()
        : 'jpg';

    final stamp = DateTime.now().microsecondsSinceEpoch;
    final rand = Random().nextInt(0x7fffffff);

    return 'products/$stamp-$rand.$ext';
  }

  String _contentType(XFile image) {
    final dot = image.name.lastIndexOf('.');
    final ext = dot >= 0 ? image.name.substring(dot + 1).toLowerCase() : '';

    switch (ext) {
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      case 'gif':
        return 'image/gif';
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      default:
        return image.mimeType ?? 'image/jpeg';
    }
  }
}
