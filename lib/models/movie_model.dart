class MovieModel {
  final dynamic id;
  final String? title;
  final String? overview;
  final String? posterUrl;
  final String? backdropUrl;
  final double? rating;
  final String? releaseYear;
  final String? duration;
  final List<String> genres;
  final bool isBookmarked;

  const MovieModel({
    this.id,
    this.title,
    this.overview,
    this.posterUrl,
    this.backdropUrl,
    this.rating,
    this.releaseYear,
    this.duration,
    this.genres = const [],
    this.isBookmarked = false,
  });

  factory MovieModel.fromJson(Map<String, dynamic> json) {
    final rawGenres = json['genres'] ?? json['genre'];
    final releaseDate = json['releaseDate'] ?? json['release_date'];
    final year = json['releaseYear'] ?? json['year'] ??
        (releaseDate is String && releaseDate.length >= 4
            ? releaseDate.substring(0, 4)
            : null);

    return MovieModel(
      id: json['id'] ?? json['_id'],
      title: _stringOrNull(json['title'] ?? json['name']),
      overview: _stringOrNull(
        json['overview'] ?? json['description'] ?? json['storyline'],
      ),
      posterUrl: _stringOrNull(
        json['posterUrl'] ?? json['poster_url'] ?? json['poster'] ??
            json['poster_path'],
      ),
      backdropUrl: _stringOrNull(
        json['backdropUrl'] ?? json['backdrop_url'] ?? json['backdrop'] ??
            json['backdrop_path'],
      ),
      rating: _number(json['rating'] ?? json['vote_average']),
      releaseYear: _stringOrNull(year),
      duration: _stringOrNull(json['duration'] ?? json['runtime']),
      genres: _parseGenres(rawGenres),
      isBookmarked: json['isBookmarked'] == true ||
          json['isInWatchlist'] == true ||
          json['is_in_watchlist'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'title': title,
        'overview': overview,
        'posterUrl': posterUrl,
        'backdropUrl': backdropUrl,
        'rating': rating,
        'releaseYear': releaseYear,
        'duration': duration,
        'genres': genres,
        'isBookmarked': isBookmarked,
      };
}

String? _stringOrNull(dynamic value) => value?.toString();

double? _number(dynamic value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '');
}

List<String> _parseGenres(dynamic value) {
  if (value is String) return value.isEmpty ? const [] : [value];
  if (value is! List) return const [];
  return value.map((genre) {
    if (genre is Map) {
      return (genre['name'] ?? genre['title'] ?? '').toString();
    }
    return genre.toString();
  }).where((genre) => genre.isNotEmpty).toList();
}
