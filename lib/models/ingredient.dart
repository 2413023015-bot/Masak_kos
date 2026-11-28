/// Representasi master bahan masakan yang tersimpan di tabel `ingredients`.
class Ingredient {
  const Ingredient({
    required this.id,
    required this.name,
    required this.category,
    required this.isPantryStaple,
  });

  final String id;
  final String name;
  final String category;
  final bool isPantryStaple;

  factory Ingredient.fromJson(Map<String, dynamic> json) {
    return Ingredient(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String? ?? 'Lainnya',
      isPantryStaple: json['is_pantry_staple'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'is_pantry_staple': isPantryStaple,
    };
  }
}
