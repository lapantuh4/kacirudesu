  import 'json_parser.dart';

  class Food {
    /// ID produk dari backend. `null` untuk data lokal/dummy lama.
    final int? id;

    String namaMakanan;
    int hargaMakanan;
    int? capitalPrice;
    int stockMakanan;
    String? description;
    String? imageUrl;

    Food({
      this.id,
      required this.namaMakanan,
      required this.hargaMakanan,
      this.capitalPrice,
      required this.stockMakanan,
      this.description,
      this.imageUrl,
    });

    /// Memetakan respons `GET /api/products`:
    /// `title` -> namaMakanan, `price` -> hargaMakanan, `stock` -> stockMakanan.
    factory Food.fromJson(Map<String, dynamic> json) {
      return Food(
        id: json['id'] == null ? null : parseJsonInt(json['id']),
        namaMakanan: (json['title'] ?? json['namaMakanan'] ?? '').toString(),
        hargaMakanan: parseJsonInt(json['price'] ?? json['hargaMakanan']),
        capitalPrice: json['capital_price'] == null? null: parseJsonInt(json['capital_price']),
        stockMakanan: parseJsonInt(json['stock'] ?? json['stockMakanan']),
        description: json['description']?.toString(),
        imageUrl: json['image']?.toString(),
      );
    }

    Map<String, dynamic> toJson() => {
      'id': id,
      'title': namaMakanan,
      'description': description,
      'price': hargaMakanan,
      'capital_price': capitalPrice,
      'stock': stockMakanan,
      'image': imageUrl,
    };
  }

  /// Data lokal sementara yang masih dipakai halaman Foods.
  /// Kasir akan memakai data dari API pada fase berikutnya.
  final List<Food> foods = [
    Food(namaMakanan: "Mie Ayam", hargaMakanan: 15000, stockMakanan: 50),
    Food(namaMakanan: "Es Teh", hargaMakanan: 5000, stockMakanan: 75),
    Food(namaMakanan: "Pop Mie", hargaMakanan: 6000, stockMakanan: 50),
  ];
