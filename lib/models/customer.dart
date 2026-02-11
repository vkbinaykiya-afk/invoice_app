class Customer {
  final String id;
  final String name;
  final String mobile;
  final DateTime createdAt;
  final DateTime lastUsedAt;

  Customer({
    required this.id,
    required this.name,
    required this.mobile,
    required this.createdAt,
    required this.lastUsedAt,
  });

  Customer copyWith({String? name, DateTime? lastUsedAt}) {
    return Customer(
      id: id,
      name: name ?? this.name,
      mobile: mobile,
      createdAt: createdAt,
      lastUsedAt: lastUsedAt ?? this.lastUsedAt,
    );
  }
}
