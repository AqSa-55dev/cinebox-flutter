class ReviewModel {
  final dynamic id;
  final dynamic movieId;
  final String userName;
  final int rating;
  final String comment;
  final String createdAt;
  final bool isMine;

  const ReviewModel({
    this.id,
    this.movieId,
    required this.userName,
    required this.rating,
    required this.comment,
    required this.createdAt,
    required this.isMine,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['id'],
      movieId: json['movieId'],
      userName: (json['userName'] ?? 'User').toString(),
      rating: (json['rating'] is num)
          ? (json['rating'] as num).toInt()
          : int.tryParse(json['rating']?.toString() ?? '') ?? 5,
      comment: (json['comment'] ?? '').toString(),
      createdAt: (json['createdAt'] ?? '').toString(),
      isMine: json['isMine'] == true,
    );
  }

  String get initials {
    final cleaned = userName.replaceAll('_', ' ').trim();
    final parts = cleaned.split(' ').where((e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return 'U';
    if (parts.length == 1) {
      return parts.first.length >= 2
          ? parts.first.substring(0, 2).toUpperCase()
          : parts.first[0].toUpperCase();
    }
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  String get shortDate {
    if (createdAt.length >= 10) {
      return createdAt.substring(0, 10);
    }
    return createdAt;
  }
}
