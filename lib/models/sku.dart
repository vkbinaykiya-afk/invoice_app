class SKU {
  final String name;
  final double rate;
  final double gstPercent;

  SKU({required this.name, required this.rate, required this.gstPercent});

  Map<String, dynamic> toJson() => {
    'name': name,
    'rate': rate,
    'gstPercent': gstPercent,
  };

  factory SKU.fromJson(Map<String, dynamic> json) {
    return SKU(
      name: json['name'],
      rate: json['rate'],
      gstPercent: json['gstPercent'],
    );
  }
}
