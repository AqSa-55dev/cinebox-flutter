class UserModel {
  final String? id;
  final String name;
  final String email;

  const UserModel({this.id, required this.name, required this.email});

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: (json['id'] ?? json['_id'])?.toString(),
        name: (json['name'] ?? json['fullName'] ?? '').toString(),
        email: (json['email'] ?? '').toString(),
      );

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'name': name,
        'email': email,
      };
}
