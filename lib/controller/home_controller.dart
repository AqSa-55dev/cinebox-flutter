import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/genre_model.dart';
import '../models/movie_model.dart';
import '../models/user_model.dart';
import '../services/api_services/api_endpoints.dart';
import '../services/api_services/api_services.dart';
import '../services/local_storage/local_storage.dart';
import '../services/local_storage/local_storage_keys.dart';
import '../utils/app_routes.dart';

class HomeController extends GetxController {
  final ScrollController scrollController = ScrollController();

  RxBool isLoadingTrending = false.obs;
  RxBool isLoadingPopular = false.obs;
  RxBool isLoadingMore = false.obs;
  RxBool hasMorePopular = true.obs;

  RxString trendingError = ''.obs;
  RxString popularError = ''.obs;

  RxInt currentPage = 1.obs;
  RxInt selectedGenreId = 0.obs;

  RxList<GenreModel> genres = <GenreModel>[
    const GenreModel(id: 0, name: "All"),
  ].obs;

  RxList<MovieModel> trendingMovies = <MovieModel>[].obs;
  RxList<MovieModel> popularMovies = <MovieModel>[].obs;

  String get userName {
    final saved = LocalStorage.getData(key: LocalStorageKeys.userName);
    if (saved != null && saved.toString().trim().isNotEmpty) {
      return saved.toString().trim();
    }
    return "User";
  }

  String get userInitials {
    final parts = userName.split(" ").where((e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return "U";
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  String get greetingText {
    final hour = DateTime.now().hour;
    if (hour < 12) return "Good morning";
    if (hour < 17) return "Good afternoon";
    return "Good evening";
  }

  @override
  void onInit() {
    super.onInit();
    scrollController.addListener(_onScroll);
    _checkSession();
    loadHomeData();
  }

  Future<void> _checkSession() async {
    try {
      final responseFromApi =
          await ApiServices().getMethod(ApiEndpoints.meUrl());
      final decoded = jsonDecode(responseFromApi);
      final userJson = decoded['data'];
      if (userJson is Map<String, dynamic>) {
        final user = UserModel.fromJson(userJson);
        await LocalStorage.saveData(
          key: LocalStorageKeys.userName,
          value: user.name,
        );
        await LocalStorage.saveData(
          key: LocalStorageKeys.userEmail,
          value: user.email,
        );
      }
    } catch (e) {
      if (e.toString().contains('Unauthorized')) {
        await LocalStorage.removeData(key: LocalStorageKeys.authToken);
        await LocalStorage.saveData(
          key: LocalStorageKeys.isLoggedIn,
          value: false,
        );
        Get.offAllNamed(AppRoutes.login);
      }
    }
  }

  Future<void> loadHomeData() async {
    await fetchGenres();
    await fetchTrendingMovies();
    await fetchPopularMovies(reset: true);
  }

  void _onScroll() {
    if (scrollController.position.pixels >=
        scrollController.position.maxScrollExtent - 200) {
      if (!isLoadingMore.value &&
          !isLoadingPopular.value &&
          hasMorePopular.value) {
        loadMorePopular();
      }
    }
  }

  void selectGenre(int genreId) {
    if (selectedGenreId.value == genreId) return;
    selectedGenreId.value = genreId;
    fetchPopularMovies(reset: true);
  }

  Future<void> fetchGenres() async {
    try {
      final responseFromApi =
          await ApiServices().getMethod(ApiEndpoints.genresUrl());
      final decoded = jsonDecode(responseFromApi);
      final List rawList = decoded['data'] ?? [];
      final fetched = rawList
          .map((e) => GenreModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();

      genres.value = [
        const GenreModel(id: 0, name: "All"),
        ...fetched,
      ];
    } catch (e) {
      debugPrint("Genres API Error: $e");
    }
  }

  Future<void> fetchTrendingMovies() async {
    try {
      trendingError.value = '';
      isLoadingTrending.value = true;

      final responseFromApi =
          await ApiServices().getMethod(ApiEndpoints.trendingMoviesUrl());
      final decoded = jsonDecode(responseFromApi);
      final List rawList = decoded['data'] ?? [];

      trendingMovies.value = rawList
          .map((e) => MovieModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (e) {
      trendingError.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoadingTrending.value = false;
    }
  }

  Future<void> fetchPopularMovies({bool reset = false}) async {
    try {
      popularError.value = '';
      if (reset) {
        currentPage.value = 1;
        hasMorePopular.value = true;
        isLoadingPopular.value = true;
      }

      final responseFromApi = await ApiServices().getMethod(
        ApiEndpoints.moviesUrl(
          page: currentPage.value,
          limit: 10,
          genreId: selectedGenreId.value,
        ),
      );

      final decoded = jsonDecode(responseFromApi);
      final data = decoded['data'] ?? {};
      final List rawList = data['results'] ?? [];
      final int totalPages = data['totalPages'] ?? 1;

      final fetched = rawList
          .map((e) => MovieModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();

      if (reset) {
        popularMovies.value = fetched;
      } else {
        popularMovies.addAll(fetched);
      }

      hasMorePopular.value = currentPage.value < totalPages;
    } catch (e) {
      popularError.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoadingPopular.value = false;
    }
  }

  Future<void> loadMorePopular() async {
    try {
      isLoadingMore.value = true;
      currentPage.value += 1;
      await fetchPopularMovies(reset: false);
    } finally {
      isLoadingMore.value = false;
    }
  }

  @override
  void onClose() {
    scrollController.dispose();
    super.onClose();
  }
}
