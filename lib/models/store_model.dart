class Store {
  final String id;
  final String name;
  final String description;
  final String phone;
  final String location;
  final double rating;
  final String createdAt;
  final String updatedAt;

  Store({
    required this.id,
    required this.name,
    required this.description,
    required this.phone,
    required this.location,
    required this.rating,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'phone': phone,
      'location': location,
      'rating': rating,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  factory Store.fromMap(Map<String, dynamic> map) {
    return Store(
      id: map['id'],
      name: map['name'],
      description: map['description'],
      phone: map['phone'],
      location: map['location'],
      rating: map['rating'],
      createdAt: map['createdAt'],
      updatedAt: map['updatedAt'],
    );
  }
}
