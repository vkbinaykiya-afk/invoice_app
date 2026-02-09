class Seller {
  final String businessName;
  final String? gstin; // optional
  final String address;
  final String state;

  const Seller({
    required this.businessName,
    required this.gstin,
    required this.address,
    required this.state,
  });

  Seller copyWith({
    String? businessName,
    String? gstin,
    String? address,
    String? state,
  }) {
    return Seller(
      businessName: businessName ?? this.businessName,
      gstin: gstin ?? this.gstin,
      address: address ?? this.address,
      state: state ?? this.state,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'businessName': businessName,
      'gstin': gstin,
      'address': address,
      'state': state,
    };
  }

  factory Seller.fromJson(Map<String, dynamic> json) {
    return Seller(
      businessName: (json['businessName'] ?? '') as String,
      gstin: (json['gstin'] ?? '') as String,
      address: (json['address'] ?? '') as String,
      state: (json['state'] ?? '') as String,
    );
  }
}
