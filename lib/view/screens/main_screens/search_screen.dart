import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../controller/movie_search_controller.dart';
import '../../../models/movie_model.dart';
import '../../../utils/app_assets.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/app_routes.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final MovieSearchController searchController =
        Get.put(MovieSearchController());

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(20.w, 22.h, 20.w, 8.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Search',
                style: TextStyle(
                  color: AppColors.pureWhite,
                  fontSize: 28.sp,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                'Find movies by title, actor or director',
                style: TextStyle(
                  color: AppColors.mutedGrey,
                  fontSize: 12.sp,
                ),
              ),
              SizedBox(height: 18.h),

              // Search Input Box
              Container(
                height: 48.h,
                padding: EdgeInsets.only(left: 12.w, right: 8.w),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(15.r),
                  border: Border.all(color: AppColors.primary, width: 1.2),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.search_rounded,
                      color: AppColors.primary,
                      size: 20.sp,
                    ),
                    SizedBox(width: 9.w),
                    Expanded(
                      child: TextField(
                        controller: searchController.textController,
                        onChanged: searchController.onSearchChanged,
                        style: TextStyle(
                          color: AppColors.pureWhite,
                          fontSize: 13.sp,
                        ),
                        cursorColor: AppColors.primary,
                        decoration: InputDecoration(
                          hintText: 'Search movies...',
                          hintStyle: TextStyle(
                            color: AppColors.mutedGrey,
                            fontSize: 13.sp,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                        ),
                      ),
                    ),
                    Obx(() {
                      if (searchController.searchQuery.value.isEmpty) {
                        return const SizedBox.shrink();
                      }
                      return GestureDetector(
                        onTap: searchController.clearSearch,
                        child: Container(
                          width: 27.w,
                          height: 27.w,
                          decoration: BoxDecoration(
                            color: AppColors.borderGrey,
                            borderRadius: BorderRadius.circular(9.r),
                          ),
                          child: Icon(
                            Icons.close_rounded,
                            color: AppColors.mutedGrey,
                            size: 16.sp,
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
              SizedBox(height: 14.h),

              // Result Count Row
              Obx(() {
                if (searchController.searchQuery.value.isEmpty ||
                    searchController.isLoading.value ||
                    searchController.errorMessage.value.isNotEmpty) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: EdgeInsets.only(bottom: 12.h),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                          vertical: 2.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: Text(
                          '${searchController.totalResults.value}',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      SizedBox(width: 6.w),
                      Text(
                        "results for '${searchController.searchQuery.value}'",
                        style: TextStyle(
                          color: AppColors.mutedGrey,
                          fontSize: 12.sp,
                        ),
                      ),
                    ],
                  ),
                );
              }),

              // Results Grid / Loading / Error / Empty States
              Expanded(
                child: Obx(() {
                  if (searchController.isLoading.value) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    );
                  }

                  if (searchController.errorMessage.value.isNotEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            searchController.errorMessage.value,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.red,
                              fontSize: 14.sp,
                            ),
                          ),
                          SizedBox(height: 12.h),
                          ElevatedButton(
                            onPressed: () => searchController.searchMovies(),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: AppColors.darkInk,
                            ),
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    );
                  }

                  if (searchController.searchQuery.value.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.search_rounded,
                            color: AppColors.mutedGrey,
                            size: 48.sp,
                          ),
                          SizedBox(height: 10.h),
                          Text(
                            'Search for movies',
                            style: TextStyle(
                              color: AppColors.pureWhite,
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            'Type a movie title to see results',
                            style: TextStyle(
                              color: AppColors.mutedGrey,
                              fontSize: 13.sp,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  if (searchController.results.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.movie_outlined,
                            color: AppColors.mutedGrey,
                            size: 48.sp,
                          ),
                          SizedBox(height: 10.h),
                          Text(
                            "No movies found for '${searchController.searchQuery.value}'",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.mutedGrey,
                              fontSize: 14.sp,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return GridView.builder(
                    padding: EdgeInsets.only(bottom: 10.h),
                    itemCount: searchController.results.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 11.w,
                      mainAxisSpacing: 14.h,
                      childAspectRatio: 0.52,
                    ),
                    itemBuilder: (context, index) {
                      return _MovieTile(
                        movie: searchController.results[index],
                        index: index,
                      );
                    },
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MovieTile extends StatelessWidget {
  final MovieModel movie;
  final int index;
  const _MovieTile({required this.movie, required this.index});

  @override
  Widget build(BuildContext context) {
    final List<String> fallbackPosters = [
      AppAssets.posterCard1,
      AppAssets.posterCard2,
      AppAssets.posterCard3,
      AppAssets.posterCard4,
      AppAssets.posterCard5,
      AppAssets.posterCard6,
    ];
    final fallbackAsset = fallbackPosters[index % fallbackPosters.length];
    final String firstGenre =
        movie.genres.isNotEmpty ? movie.genres.first : '';
    final String subtitle = [
      if (movie.releaseYear != null && movie.releaseYear!.isNotEmpty)
        movie.releaseYear!,
      if (firstGenre.isNotEmpty) firstGenre,
    ].join(' • ');

    return InkWell(
      borderRadius: BorderRadius.circular(12.r),
      onTap: () => Get.toNamed(
        AppRoutes.movieDetail,
        arguments: movie.id,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
        Expanded(
          child: Stack(
            children: [
              Container(
                width: double.infinity,
                height: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: AppColors.borderGrey),
                  image: DecorationImage(
                    image: (movie.posterUrl != null &&
                            movie.posterUrl!.isNotEmpty)
                        ? NetworkImage(movie.posterUrl!) as ImageProvider
                        : AssetImage(fallbackAsset),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              Positioned(
                top: 6.h,
                left: 6.w,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.72),
                    borderRadius: BorderRadius.circular(7.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.star_rounded,
                          color: AppColors.primary, size: 11.sp),
                      SizedBox(width: 2.w),
                      Text(
                        "${movie.rating ?? 0.0}",
                        style: TextStyle(
                          color: AppColors.pureWhite,
                          fontSize: 9.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 5.h),
        Text(
          movie.title ?? '',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: AppColors.pureWhite,
            fontSize: 12.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (subtitle.isNotEmpty)
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColors.mutedGrey,
              fontSize: 10.sp,
            ),
          ),
        ],
      ),
    );
  }
}
