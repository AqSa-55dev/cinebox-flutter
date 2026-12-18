import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/movie_model.dart';
import '../services/api_services/api_endpoints.dart';
import '../services/api_services/api_services.dart';

class MovieSearchController extends GetxController {
  final TextEditingController textController = TextEditingController();

  RxBool isLoading = false.obs;
  RxString errorMessage = ''.obs;
  RxString searchQuery = ''.obs;
  RxInt totalResults = 0.obs;
  RxList<MovieModel> results = <MovieModel>[].obs;

  Timer? _debounce;

  void onSearchChanged(String value) {
    final query = value.trim();
    searchQuery.value = query;
    _debounce?.cancel();

    if (query.isEmpty) {
      results.clear();
      totalResults.value = 0;
      errorMessage.value = '';
      isLoading.value = false;
      return;
    }

    _debounce = Timer(const Duration(milliseconds: 500), () {
      searchMovies();
    });
  }

  void clearSearch() {
    textController.clear();
    onSearchChanged('');
  }

  Future<void> searchMovies() async {
    final query = searchQuery.value;
    if (query.isEmpty) return;

    try {
      errorMessage.value = '';
      isLoading.value = true;

      final responseFromApi = await ApiServices().getMethod(
        ApiEndpoints.searchMoviesUrl(query: query, page: 1),
      );

      final decoded = jsonDecode(responseFromApi);
      final data = decoded['data'] ?? {};
      final List rawList = data['results'] ?? [];

      results.value = rawList
          .map((e) => MovieModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      totalResults.value = data['totalResults'] ?? results.length;
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    _debounce?.cancel();
    textController.dispose();
    super.onClose();
  }
}
