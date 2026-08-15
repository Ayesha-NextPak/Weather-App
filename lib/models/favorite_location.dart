/// Represents a saved/favourite location.
class FavoriteLocation {
  final String id;
  final String name; // display label (e.g. "New York City")
  final String query; // the raw query sent to the API

  const FavoriteLocation({
    required this.id,
    required this.name,
    required this.query,
  });

  FavoriteLocation copyWith({String? id, String? name, String? query}) {
    return FavoriteLocation(
      id: id ?? this.id,
      name: name ?? this.name,
      query: query ?? this.query,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'query': query,
      };

  factory FavoriteLocation.fromJson(Map<String, dynamic> json) {
    return FavoriteLocation(
      id: json['id'] as String,
      name: json['name'] as String,
      query: json['query'] as String,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FavoriteLocation &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
