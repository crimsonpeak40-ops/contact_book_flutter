class Contact {
  final String id;
  final String name;
  final String phone;
  final String? email;
  final String? notes;
  final bool isFavorite;

  Contact({
    required this.id,
    required this.name,
    required this.phone,
    this.email,
    this.notes,
    this.isFavorite = false,
  });

  factory Contact.fromMap(Map<String, dynamic> map, String id) {
    return Contact(
      id: id,
      name: map['name'] ?? '',
      phone: map['phone'] ?? '',
      email: map['email'],
      notes: map['notes'],
      isFavorite: map['isFavorite'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'phone': phone,
      'email': email,
      'notes': notes,
      'isFavorite': isFavorite,
    };
  }
}