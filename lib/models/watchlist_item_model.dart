class WatchlistItemModel {
  final dynamic movieId;
  final String title;
  final String? posterUrl;
  final double rating;
  final String releaseYear;
  final int runtime;
  final List<String> genres;
  final String addedAt;

  const WatchlistItemModel({
    required this.movieId,
    required this.title,
    this.posterUrl,
    required this.rating,
    required this.releaseYear,
    required this.runtime,
    required this.genres,
    required this.addedAt,
  });

  factory WatchlistItemModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> movieMap = json['movie'] is Map
        ? Map<String, dynamic>.from(json['movie'] as Map)
        : json;

    final rawGenres = movieMap['genres'] ?? movieMap['genre'] ?? [];
    final List<String> parsedGenres = rawGenres is List
        ? rawGenres
            .map((g) => g is Map ? (g['name'] ?? '').toString() : g.toString())
            .where((g) => g.isNotEmpty)
            .toList()
        : rawGenres is String && rawGenres.isNotEmpty
            ? [rawGenres]
            : <String>[];

    final rawYear = movieMap['year'] ?? movieMap['releaseYear'] ?? '';
    final rawRuntime = movieMap['runtime'] ?? movieMap['duration'];
    final rawRating = movieMap['rating'] ?? movieMap['vote_average'];

    return WatchlistItemModel(
      movieId: json['movieId'] ?? movieMap['id'] ?? movieMap['_id'],
      title: (movieMap['title'] ?? '').toString(),
      posterUrl: (movieMap['posterUrl'] ?? movieMap['poster_url'])?.toString(),
      rating: rawRating is num
          ? rawRating.toDouble()
          : double.tryParse(rawRating?.toString() ?? '') ?? 0.0,
      releaseYear: rawYear.toString(),
      runtime: rawRuntime is num
          ? rawRuntime.toInt()
          : int.tryParse(rawRuntime?.toString() ?? '') ?? 0,
      genres: parsedGenres,
      addedAt: (json['addedAt'] ?? json['createdAt'] ?? '').toString(),
    );
  }

  String get genresText => genres.join(' • ');

  String get formattedRuntime {
    if (runtime <= 0) return '';
    final hours = runtime ~/ 60;
    final mins = runtime % 60;
    if (hours == 0) return '${mins}m';
    return '${hours}h ${mins}m';
  }

  String get durationAndYear {
    return [
      if (formattedRuntime.isNotEmpty) formattedRuntime,
      if (releaseYear.isNotEmpty) releaseYear,
    ].join(' • ');
  }

  String get addedRelativeText {
    if (addedAt.trim().isEmpty) return '';
    final parsed = DateTime.tryParse(addedAt);
    if (parsed == null) return '';

    final diff = DateTime.now().difference(parsed.toLocal());
    if (diff.inSeconds < 60) return 'Added just now';
    if (diff.inMinutes < 60) {
      final m = diff.inMinutes;
      return m == 1 ? 'Added 1 minute ago' : 'Added $m minutes ago';
    }
    if (diff.inHours < 24) {
      final h = diff.inHours;
      return h == 1 ? 'Added 1 hour ago' : 'Added $h hours ago';
    }
    if (diff.inDays < 7) {
      final d = diff.inDays;
      return d == 1 ? 'Added 1 day ago' : 'Added $d days ago';
    }
    if (diff.inDays < 30) {
      final w = diff.inDays ~/ 7;
      return w == 1 ? 'Added 1 week ago' : 'Added $w weeks ago';
    }
    final months = diff.inDays ~/ 30;
    return months == 1 ? 'Added 1 month ago' : 'Added $months months ago';
  }
}
