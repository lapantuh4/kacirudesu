
import 'package:image_picker/image_picker.dart';

import '../models/food.dart';
import 'dart:typed_data';
import 'api_client.dart';

class ProductService {
  ProductService({ApiClient? apiClient})
      : _api = apiClient ?? ApiClient();

  final ApiClient _api;

  Future<List<Food>> getProducts() async {
    final response = await _api.get('/products');

    if (response is! Map || response['data'] is! Map) {
      throw const ApiException('Respons produk tidak valid.');
    }

    final pagination = response['data'];
    final productsJson = pagination['data'];

    if (productsJson is! List) {
      throw const ApiException('Data produk tidak ditemukan.');
    }

    return productsJson
        .map(
          (json) => Food.fromJson(
            Map<String, dynamic>.from(json),
          ),
        )
        .toList();
  }

      Future<Food> createProduct({
      required String title,
      required String description,
      required int price,
      required int capitalPrice,
      required int stock,
      required XFile image,
    }) async {
      final imageBytes = await image.readAsBytes();

      final response = await _api.postMultipart(
        '/products',
        fields: {
          'title': title,
          'description': description,
          'price': price.toString(),
          'capital_price': capitalPrice.toString(),
          'stock': stock.toString(),
        },
        files: {
          'image': imageBytes,
        },
        filenames: {
          'image': image.name,
        },
      );

      return _parseProduct(response);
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
  final imageBytes = image == null ? null : await image.readAsBytes();

  final response = await _api.putMultipart(
    '/products/$id',
    fields: {
      'title': title,
      'description': description,
      'price': price.toString(),
      'capital_price': capitalPrice.toString(),
      'stock': stock.toString(),
    },
    files: imageBytes == null
        ? {}
        : {
            'image': imageBytes,
          },
    filenames: image == null
        ? {}
        : {
            'image': image.name,
          },
  );

  return _parseProduct(response);
}

  Future<void> deleteProduct(int id) async {
  await _api.delete('/products/$id');
}

  Food _parseProduct(dynamic response) {
    if (response is! Map || response['data'] is! Map) {
      throw const ApiException(
        'Respons data produk tidak valid.',
      );
    }

    return Food.fromJson(
      Map<String, dynamic>.from(response['data']),
    );
  }
}
