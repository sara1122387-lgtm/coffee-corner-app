
class ProductSize {
  final String name;
  final int priceDelta;
  ProductSize({required this.name, required this.priceDelta});

  factory ProductSize.fromJson(Map<String, dynamic> j) => ProductSize(
        name: j['name'] as String,
        priceDelta: (j['price_delta'] as num).toInt(),
      );
}

class ProductAddOn {
  final String name;
  final int price;
  ProductAddOn({required this.name, required this.price});

  factory ProductAddOn.fromJson(Map<String, dynamic> j) => ProductAddOn(
        name: j['name'] as String,
        price: (j['price'] as num).toInt(),
      );
}

class Product {
  final String id;
  final String name;
  final String? description;
  final String? category;
  final int price;
  final String? imageUrl;
  final bool isAvailable;
  final List<ProductSize> sizes;
  final List<ProductAddOn> addOns;

  Product({
    required this.id,
    required this.name,
    this.description,
    this.category,
    required this.price,
    this.imageUrl,
    required this.isAvailable,
    required this.sizes,
    required this.addOns,
  });

  factory Product.fromJson(Map<String, dynamic> j) => Product(
        id: j['id'].toString(),
        name: j['name'] as String,
        description: j['description'] as String?,
        category: j['category'] as String?,
        price: (j['price'] as num).toInt(),
        imageUrl: j['image_url'] as String?,
        isAvailable: j['is_available'] as bool? ?? true,
        sizes: ((j['available_sizes'] as List?) ?? [])
            .map((e) => ProductSize.fromJson(e as Map<String, dynamic>))
            .toList(),
        addOns: ((j['available_add_ons'] as List?) ?? [])
            .map((e) => ProductAddOn.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}