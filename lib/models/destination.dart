
class Destination {
  final String id;
  final String name;
  final String district;
  final String category;
  final String description;
  final String iconKey;

  const Destination({
    required this.id,
    required this.name,
    required this.district,
    required this.category,
    required this.description,
    required this.iconKey,
  });

  factory Destination.fromMap(Map<String, dynamic> map) {
    return Destination(
      id: map['id']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      district: map['district']?.toString() ?? '',
      category: map['category']?.toString() ?? '',
      description: map['description']?.toString() ?? '',
      iconKey: map['iconKey']?.toString() ?? 'place',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'district': district,
      'category': category,
      'description': description,
      'iconKey': iconKey,
    };
  }
}

