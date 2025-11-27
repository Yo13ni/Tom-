// lib/models/cat_model.dart
class CatImage {
  final String id;
  final String url;
  final int width;
  final int height;
  final List<Breed>? breeds;

  CatImage({
    required this.id,
    required this.url,
    required this.width,
    required this.height,
    this.breeds,
  });

  factory CatImage.fromJson(Map<String, dynamic> json) {
    return CatImage(
      id: json['id'],
      url: json['url'],
      width: json['width'] ?? 0,
      height: json['height'] ?? 0,
      breeds: json['breeds'] != null 
          ? (json['breeds'] as List).map((i) => Breed.fromJson(i)).toList()
          : null,
    );
  }
}

class Breed {
  final String id;
  final String name;
  final String? description;
  final String? temperament;
  final String? origin;

  Breed({
    required this.id,
    required this.name,
    this.description,
    this.temperament,
    this.origin,
  });

  factory Breed.fromJson(Map<String, dynamic> json) {
    return Breed(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      temperament: json['temperament'],
      origin: json['origin'],
    );
  }
}