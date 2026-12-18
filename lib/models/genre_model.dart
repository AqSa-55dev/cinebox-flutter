class GenreModel {
  final dynamic id;
  final String name;

  const GenreModel({this.id, required this.name});

  factory GenreModel.fromJson(Map<String, dynamic> json) => GenreModel(
        id: json['id'] ?? json['_id'],
        name: (json['name'] ?? json['title'] ?? '').toString(),
      );

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'name': name,
      };
}
