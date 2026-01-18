class Place {
  final String id;
  final String name;
  final String address;
  final String category;
  final double lat;
  final double lng;

  Place({
    required this.id,
    required this.name,
    required this.address,
    required this.category,
    required this.lat,
    required this.lng,
  });

  factory Place.fromJson(Map<String, dynamic> json) {
    return Place(
      id: json['id'] as String,
      name: json['name'] as String,
      address: json['address'] as String,
      category: json['category'] as String,
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
    );
  }
}
