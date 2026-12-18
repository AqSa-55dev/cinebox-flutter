class ApiEndpoints {
  static const String baseUrl = "https://cinebox-exam-api.onrender.com/api";

  static String registerUrl() => "$baseUrl/auth/register";
  static String loginUrl() => "$baseUrl/auth/login";
  static String meUrl() => "$baseUrl/auth/me";

  static String genresUrl() => "$baseUrl/genres";
  static String trendingMoviesUrl() => "$baseUrl/movies/trending";

  static String moviesUrl({int page = 1, int limit = 10, int? genreId}) {
    final genreParam =
        (genreId != null && genreId > 0) ? "&genre=$genreId" : "";
    return "$baseUrl/movies?page=$page&limit=$limit$genreParam";
  }

  static String searchMoviesUrl({required String query, int page = 1}) {
    return "$baseUrl/movies/search?q=${Uri.encodeComponent(query)}&page=$page";
  }

  static String movieDetailUrl(dynamic id) => "$baseUrl/movies/$id";
  static String movieReviewsUrl(dynamic id) => "$baseUrl/movies/$id/reviews";

  static String watchlistUrl() => "$baseUrl/watchlist";
  static String deleteWatchlistUrl(dynamic movieId) =>
      "$baseUrl/watchlist/$movieId";
}
