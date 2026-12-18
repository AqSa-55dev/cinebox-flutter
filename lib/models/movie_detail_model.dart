class CastMemberModel {
  final dynamic id;
  final String name;
  final String character;
  final String? profileUrl;

  const CastMemberModel({
    this.id,
    required this.name,
    required this.character,
    this.profileUrl,
  });

  factory CastMemberModel.fromJson(Map<String, dynamic> json) {
    return CastMemberModel(
      id: json['id'],
      name: (json['name'] ?? '').toString(),
      character: (json['character'] ?? '').toString(),
      profileUrl: json['profileUrl']?.toString(),
    );
  }

  String get initials {
    final parts = name.split(' ').where((e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }
}

class MovieDetailModel {
  final dynamic id;
  final String title;
  final String? posterUrl;
  final String? backdropUrl;
  final double rating;
  final String releaseYear;
  final int runtime;
  final List<String> genres;
  final String tagline;
  final String overview;
  final String language;
  final int voteCount;
  final String directorName;
  final List<CastMemberModel> cast;
  final bool isInWatchlist;

  const MovieDetailModel({
    required this.id,
    required this.title,
    this.posterUrl,
    this.backdropUrl,
    required this.rating,
    required this.releaseYear,
    required this.runtime,
    required this.genres,
    required this.tagline,
    required this.overview,
    required this.language,
    required this.voteCount,
    required this.directorName,
    required this.cast,
    required this.isInWatchlist,
  });

  factory MovieDetailModel.fromJson(Map<String, dynamic> json) {
    final List rawGenres = json['genres'] ?? [];
    final List<String> parsedGenres = rawGenres.map((g) {
      if (g is Map) return (g['name'] ?? '').toString();
      return g.toString();
    }).where((g) => g.isNotEmpty).toList();

    final List rawCast = json['cast'] ?? [];
    final List<CastMemberModel> parsedCast = rawCast
        .map((c) => CastMemberModel.fromJson(Map<String, dynamic>.from(c)))
        .toList();

    String director = '';
    if (json['director'] is Map) {
      director = (json['director']['name'] ?? '').toString();
    } else if (json['director'] != null) {
      director = json['director'].toString();
    }

    return MovieDetailModel(
      id: json['id'] ?? json['_id'],
      title: (json['title'] ?? '').toString(),
      posterUrl: json['posterUrl']?.toString(),
      backdropUrl: json['backdropUrl']?.toString(),
      rating: (json['rating'] is num)
          ? (json['rating'] as num).toDouble()
          : double.tryParse(json['rating']?.toString() ?? '') ?? 0.0,
      releaseYear: (json['year'] ?? '').toString(),
      runtime: (json['runtime'] is num)
          ? (json['runtime'] as num).toInt()
          : int.tryParse(json['runtime']?.toString() ?? '') ?? 0,
      genres: parsedGenres,
      tagline: (json['tagline'] ?? '').toString(),
      overview: (json['overview'] ?? '').toString(),
      language: (json['language'] ?? 'en').toString(),
      voteCount: (json['voteCount'] is num)
          ? (json['voteCount'] as num).toInt()
          : int.tryParse(json['voteCount']?.toString() ?? '') ?? 0,
      directorName: director,
      cast: parsedCast,
      isInWatchlist: json['isInWatchlist'] == true,
    );
  }

  String get formattedRuntime {
    if (runtime <= 0) return '--';
    final int hours = runtime ~/ 60;
    final int mins = runtime % 60;
    if (hours == 0) return '${mins}m';
    return '${hours}h ${mins}m';
  }
}
