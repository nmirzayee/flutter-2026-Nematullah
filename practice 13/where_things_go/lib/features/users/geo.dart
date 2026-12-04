class Geo {
  const Geo({required this.lat, required this.lng});

  final double lat;
  final double lng;

  factory Geo.fromJson(Map<String, dynamic> json) => Geo(
        // JSONPlaceholder encodes these coordinates as strings. Keep this
        // cast strict so a changed server contract is detected, not hidden.
        lat: double.parse(json['lat'] as String),
        lng: double.parse(json['lng'] as String),
      );

  Map<String, dynamic> toJson() => {
        'lat': lat.toString(),
        'lng': lng.toString(),
      };
}
