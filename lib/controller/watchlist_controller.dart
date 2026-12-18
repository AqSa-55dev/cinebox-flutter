import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/watchlist_item_model.dart';
import '../services/api_services/api_endpoints.dart';
import '../services/api_services/api_services.dart';
import '../services/local_storage/local_storage.dart';
import '../services/local_storage/local_storage_keys.dart';
import '../utils/app_colors.dart';
import '../utils/app_routes.dart';

class WatchlistController extends GetxController {
  RxBool isLoading = false.obs;
  RxString errorMessage = ''.obs;
  RxList<WatchlistItemModel> items = <WatchlistItemModel>[].obs;
  RxSet<String> removingIds = <String>{}.obs;

  @override
  void onInit() {
    super.onInit();
    fetchWatchlist();
  }

  Future<void> _handleUnauthorized() async {
    await LocalStorage.removeData(key: LocalStorageKeys.authToken);
    await LocalStorage.saveData(
      key: LocalStorageKeys.isLoggedIn,
      value: false,
    );
    Get.offAllNamed(AppRoutes.login);
  }

  Future<void> fetchWatchlist({bool showLoader = true}) async {
    try {
      errorMessage.value = '';
      if (showLoader && items.isEmpty) {
        isLoading.value = true;
      }

      final responseFromApi = await ApiServices().getMethod(
        ApiEndpoints.watchlistUrl(),
      );
      final decoded = jsonDecode(responseFromApi);
      final data = decoded['data'] ?? decoded;

      List rawList = [];
      if (data is List) {
        rawList = data;
      } else if (data is Map) {
        if (data['results'] is List) {
          rawList = data['results'] as List;
        } else if (data['items'] is List) {
          rawList = data['items'] as List;
        } else if (data['watchlist'] is List) {
          rawList = data['watchlist'] as List;
        }
      }

      items.value = rawList
          .whereType<Map>()
          .map((e) => WatchlistItemModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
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

  Future<void> removeFromWatchlist(dynamic movieId) async {
    if (movieId == null) return;
    final key = movieId.toString();
    if (removingIds.contains(key)) return;

    try {
      removingIds.add(key);

      await ApiServices().deleteMethod(
        ApiEndpoints.deleteWatchlistUrl(movieId),
      );

      items.removeWhere((item) => item.movieId.toString() == key);
      Get.snackbar(
        'Removed',
        'Removed from your watchlist',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.surface,
        colorText: AppColors.pureWhite,
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
        borderColor: AppColors.primary.withValues(alpha: 0.4),
        borderWidth: 1,
      );
    } catch (e) {
      final msg = e.toString().replaceFirst('Exception: ', '');
      if (msg.contains('Unauthorized')) {
        await _handleUnauthorized();
        return;
      }
      Get.snackbar(
        'Error',
        msg,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.red,
        colorText: AppColors.pureWhite,
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      );
    } finally {
      removingIds.remove(key);
    }
  }
}
