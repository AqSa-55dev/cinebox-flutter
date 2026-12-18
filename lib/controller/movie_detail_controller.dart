import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../models/movie_detail_model.dart';
import '../models/review_model.dart';
import '../services/api_services/api_endpoints.dart';
import '../services/api_services/api_services.dart';
import '../services/local_storage/local_storage.dart';
import '../services/local_storage/local_storage_keys.dart';
import '../utils/app_colors.dart';
import '../utils/app_routes.dart';
import 'watchlist_controller.dart';

class MovieDetailController extends GetxController {
  final dynamic movieId;

  MovieDetailController({required this.movieId});

  final TextEditingController reviewCommentController = TextEditingController();

  RxBool isLoading = true.obs;
  RxString errorMessage = ''.obs;
  Rxn<MovieDetailModel> movie = Rxn<MovieDetailModel>();

  RxBool isLoadingReviews = false.obs;
  RxString reviewsError = ''.obs;
  RxList<ReviewModel> reviews = <ReviewModel>[].obs;
  RxDouble averageRating = 0.0.obs;
  RxInt reviewCount = 0.obs;

  RxBool isInWatchlist = false.obs;
  RxBool isWatchlistBusy = false.obs;

  RxInt selectedReviewRating = 5.obs;
  RxBool isSubmittingReview = false.obs;
  RxString reviewFormError = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadAll();
  }

  Future<void> loadAll() async {
    await Future.wait([
      fetchMovieDetail(),
      fetchReviews(),
    ]);
  }

  Future<void> _handleUnauthorized() async {
    await LocalStorage.removeData(key: LocalStorageKeys.authToken);
    await LocalStorage.saveData(
      key: LocalStorageKeys.isLoggedIn,
      value: false,
    );
    Get.offAllNamed(AppRoutes.login);
  }

  Future<void> fetchMovieDetail() async {
    if (movieId == null || movieId.toString().trim().isEmpty) {
      errorMessage.value = 'Invalid movie ID';
      isLoading.value = false;
      return;
    }

    try {
      errorMessage.value = '';
      if (movie.value == null) {
        isLoading.value = true;
      }

      final responseFromApi = await ApiServices().getMethod(
        ApiEndpoints.movieDetailUrl(movieId),
      );
      final decoded = jsonDecode(responseFromApi);
      final data = decoded['data'] ?? decoded;

      if (data is Map) {
        final detail = MovieDetailModel.fromJson(
          Map<String, dynamic>.from(data),
        );
        movie.value = detail;
        isInWatchlist.value = detail.isInWatchlist;
      } else {
        errorMessage.value = 'Unexpected movie data format';
      }
    } catch (e) {
      final msg = e.toString().replaceFirst('Exception: ', '');
      if (msg.contains('Unauthorized')) {
        await _handleUnauthorized();
        return;
      }
      errorMessage.value = msg;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchReviews() async {
    if (movieId == null || movieId.toString().trim().isEmpty) return;

    try {
      reviewsError.value = '';
      isLoadingReviews.value = true;

      final responseFromApi = await ApiServices().getMethod(
        ApiEndpoints.movieReviewsUrl(movieId),
      );
      final decoded = jsonDecode(responseFromApi);
      final data = decoded['data'] ?? decoded;

      List rawList = [];
      double? apiAverage;
      int? apiCount;

      if (data is List) {
        rawList = data;
      } else if (data is Map) {
        if (data['results'] is List) {
          rawList = data['results'] as List;
        } else if (data['reviews'] is List) {
          rawList = data['reviews'] as List;
        }
        if (data['averageRating'] is num) {
          apiAverage = (data['averageRating'] as num).toDouble();
        }
        if (data['totalReviews'] is num) {
          apiCount = (data['totalReviews'] as num).toInt();
        } else if (data['count'] is num) {
          apiCount = (data['count'] as num).toInt();
        }
      }

      final parsed = rawList
          .whereType<Map>()
          .map((e) => ReviewModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();

      reviews.value = parsed;
      reviewCount.value = apiCount ?? parsed.length;

      if (apiAverage != null) {
        averageRating.value = apiAverage;
      } else if (parsed.isNotEmpty) {
        final total = parsed.fold<int>(0, (sum, r) => sum + r.rating);
        averageRating.value = total / parsed.length;
      } else {
        averageRating.value = 0.0;
      }
    } catch (e) {
      final msg = e.toString().replaceFirst('Exception: ', '');
      if (msg.contains('Unauthorized')) {
        await _handleUnauthorized();
        return;
      }
      reviewsError.value = msg;
    } finally {
      isLoadingReviews.value = false;
    }
  }

  Future<void> toggleWatchlist() async {
    if (isWatchlistBusy.value || movieId == null) return;

    final bool wasInWatchlist = isInWatchlist.value;
    try {
      isWatchlistBusy.value = true;

      if (wasInWatchlist) {
        await ApiServices().deleteMethod(
          ApiEndpoints.deleteWatchlistUrl(movieId),
        );
        isInWatchlist.value = false;
        _showSnackbar('Removed', 'Removed from your watchlist');
      } else {
        await ApiServices().postMethod(
          ApiEndpoints.watchlistUrl(),
          {'movieId': int.tryParse(movieId.toString()) ?? movieId},
        );
        isInWatchlist.value = true;
        _showSnackbar('Saved', 'Added to your watchlist');
      }

      if (Get.isRegistered<WatchlistController>()) {
        Get.find<WatchlistController>().fetchWatchlist(showLoader: false);
      }
    } catch (e) {
      final msg = e.toString().replaceFirst('Exception: ', '');
      if (msg.contains('Unauthorized')) {
        await _handleUnauthorized();
        return;
      }
      _showSnackbar('Error', msg, isError: true);
    } finally {
      isWatchlistBusy.value = false;
    }
  }

  void prepareReviewForm() {
    selectedReviewRating.value = 5;
    reviewFormError.value = '';
    reviewCommentController.clear();
  }

  Future<bool> submitReview() async {
    final comment = reviewCommentController.text.trim();
    if (comment.isEmpty) {
      reviewFormError.value = 'Please write a short review comment.';
      return false;
    }

    try {
      reviewFormError.value = '';
      isSubmittingReview.value = true;

      await ApiServices().postMethod(
        ApiEndpoints.movieReviewsUrl(movieId),
        {
          'rating': selectedReviewRating.value,
          'comment': comment,
        },
      );

      reviewCommentController.clear();
      await fetchReviews();
      if (Get.isBottomSheetOpen == true) {
        Get.back();
      }
      _showSnackbar('Thank you!', 'Your review has been posted.');
      return true;
    } catch (e) {
      final msg = e.toString().replaceFirst('Exception: ', '');
      if (msg.contains('Unauthorized')) {
        await _handleUnauthorized();
        return false;
      }
      reviewFormError.value = msg;
      return false;
    } finally {
      isSubmittingReview.value = false;
    }
  }

  String formatVotes(int count) {
    final formatted = NumberFormat('#,###').format(count);
    return count == 1 ? '$formatted vote' : '$formatted votes';
  }

  String formatLanguage(String code) {
    const map = {
      'en': 'English',
      'es': 'Spanish',
      'fr': 'French',
      'de': 'German',
      'ja': 'Japanese',
      'ko': 'Korean',
      'zh': 'Chinese',
      'hi': 'Hindi',
      'ur': 'Urdu',
      'it': 'Italian',
      'pt': 'Portuguese',
      'ru': 'Russian',
      'ar': 'Arabic',
    };
    final lower = code.trim().toLowerCase();
    if (map.containsKey(lower)) return map[lower]!;
    if (code.trim().isEmpty) return 'Unknown';
    return code[0].toUpperCase() + code.substring(1);
  }

  String formatReviewDate(String raw) {
    if (raw.trim().isEmpty) return '';
    try {
      final parsed = DateTime.parse(raw);
      return DateFormat('MMM yyyy').format(parsed);
    } catch (_) {
      return raw.length >= 10 ? raw.substring(0, 10) : raw;
    }
  }

  void _showSnackbar(String title, String message, {bool isError = false}) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: isError ? AppColors.red : AppColors.surface,
      colorText: AppColors.pureWhite,
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 2),
      borderColor: isError ? AppColors.red : AppColors.primary.withValues(alpha: 0.4),
      borderWidth: 1,
    );
  }

  @override
  void onClose() {
    reviewCommentController.dispose();
    super.onClose();
  }
}
