import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../controller/home_controller.dart';
import '../../../models/movie_model.dart';
import '../../../utils/app_assets.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/app_routes.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback? onSearchTap;

  HomeScreen({super.key, this.onSearchTap});

  final HomeController homeController = Get.put(HomeController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () => homeController.loadHomeData(),
          child: SingleChildScrollView(
            controller: homeController.scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                _buildGreetingHeader(),
                SizedBox(height: 16.h),

                _buildSearchBar(),
                SizedBox(height: 18.h),

                // 3. #1 TRENDING Hero Card + Indicator Dots
                _buildFeaturedHero(),
                SizedBox(height: 18.h),

                // 4. Genre Filter Chips
                _buildGenreChips(),
                SizedBox(height: 20.h),

                // 5. Trending Now Horizontal List
                _buildSectionHeader("Trending now", showSeeAll: true),
                SizedBox(height: 12.h),
                _buildTrendingList(),
                SizedBox(height: 22.h),

                // 6. Popular Vertical List (loads more on scroll)
                _buildSectionHeader("Popular", showSeeAll: true),
                SizedBox(height: 12.h),
                _buildPopularList(),
                SizedBox(height: 16.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGreetingHeader() {
    return Row(
      children: [
        Container(
          height: 42.w,
          width: 42.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.surface,
            border: Border.all(color: AppColors.primary, width: 1.5),
          ),
          child: Center(
            child: Text(
              homeController.userInitials,
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 14.sp,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "${homeController.greetingText},",
                style: TextStyle(
                  color: AppColors.mutedGrey,
                  fontSize: 12.sp,
                ),
              ),
              Text(
                homeController.userName,
                style: TextStyle(
                  color: AppColors.pureWhite,
                  fontSize: 17.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        Container(
          height: 40.w,
          width: 40.w,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: AppColors.borderGrey),
          ),
          child: Icon(
            Icons.notifications_none_rounded,
            color: AppColors.pureWhite,
            size: 20.sp,
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return InkWell(
      borderRadius: BorderRadius.circular(14.r),
      onTap: onSearchTap,
      child: Container(
        height: 46.h,
        padding: EdgeInsets.symmetric(horizontal: 14.w),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: AppColors.borderGrey),
        ),
        child: Row(
          children: [
            Icon(Icons.search, color: AppColors.mutedGrey, size: 19.sp),
            SizedBox(width: 10.w),
            Text(
              "Search movies, actors, directors",
              style: TextStyle(
                color: AppColors.mutedGrey,
                fontSize: 13.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeaturedHero() {
    return Obx(() {
      if (homeController.trendingMovies.isEmpty) {
        return const SizedBox.shrink();
      }
      final hero = homeController.trendingMovies.first;
      return Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(18.r),
            onTap: () => Get.toNamed(
              AppRoutes.movieDetail,
              arguments: hero.id,
            ),
            child: Container(
              height: 170.h,
              width: double.infinity,
              padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18.r),
              color: AppColors.surface,
              border: Border.all(color: AppColors.borderGrey),
              image: DecorationImage(
                image:
                    (hero.backdropUrl != null && hero.backdropUrl!.isNotEmpty)
                        ? NetworkImage(hero.backdropUrl!) as ImageProvider
                        : AssetImage(AppAssets.homeCardBgImage),
                fit: BoxFit.cover,
                colorFilter: ColorFilter.mode(
                  Colors.black.withValues(alpha: 0.45),
                  BlendMode.darken,
                ),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 10.w, vertical: 4.h),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: Text(
                          "#1 TRENDING",
                          style: TextStyle(
                            color: AppColors.darkInk,
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            hero.title ?? "Featured Movie",
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis, //Displays ... if the text exceeds the available space
                            style: TextStyle(
                              color: AppColors.pureWhite,
                              fontSize: 19.sp,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Row(
                            children: [
                              Icon(Icons.star_rounded,
                                  color: AppColors.primary, size: 15.sp),
                              SizedBox(width: 4.w),
                              Expanded(
                                child: Text(
                                  "${hero.rating ?? 0.0}  •  ${hero.genres.isNotEmpty ? hero.genres.first : ''}  •  ${hero.releaseYear ?? ''}",
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: AppColors.pureWhite,
                                    fontSize: 11.sp,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 14.w, vertical: 7.h),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(20.r),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Text(
                          "View details  >",
                          style: TextStyle(
                            color: AppColors.pureWhite,
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 12.w),
                Container(
                  height: 128.h,
                  width: 88.w,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12.r),
                    image: DecorationImage(
                      image: (hero.posterUrl != null &&
                              hero.posterUrl!.isNotEmpty)
                          ? NetworkImage(hero.posterUrl!) as ImageProvider
                          : AssetImage(AppAssets.homeCardPoster),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ],
            ),
          ),
          ),
          SizedBox(height: 10.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 18.w,
                height: 5.h,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(10.r),
                ),
              ),
              SizedBox(width: 5.w),
              Container(
                width: 5.w,
                height: 5.h,
                decoration: const BoxDecoration(
                  color: AppColors.borderGrey,
                  shape: BoxShape.circle,
                ),
              ),
              SizedBox(width: 5.w),
              Container(
                width: 5.w,
                height: 5.h,
                decoration: const BoxDecoration(
                  color: AppColors.borderGrey,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
        ],
      );
    });
  }

  Widget _buildSectionHeader(String title, {bool showSeeAll = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            color: AppColors.pureWhite,
            fontSize: 17.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (showSeeAll)
          Text(
            "See all >",
            style: TextStyle(
              color: AppColors.primary,
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
      ],
    );
  }

  Widget _buildGenreChips() {
    return SizedBox(
      height: 36.h,
      child: Obx(() {
        final int selectedId = homeController.selectedGenreId.value;
        return ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: homeController.genres.length,
          separatorBuilder: (_, _) => SizedBox(width: 8.w),
          itemBuilder: (context, index) {
            final genre = homeController.genres[index];
            final int genreId = int.tryParse(genre.id.toString()) ?? 0;
            final isSelected = selectedId == genreId;
            return GestureDetector(
              onTap: () => homeController.selectGenre(genreId),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : AppColors.surface,
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(
                    color: isSelected ? AppColors.primary : AppColors.borderGrey,
                  ),
                ),
                child: Center(
                  child: Text(
                    genre.name,
                    style: TextStyle(
                      color:
                          isSelected ? AppColors.darkInk : AppColors.mutedGrey,
                      fontSize: 12.sp,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }

  Widget _buildTrendingList() {
    return Obx(() {
      if (homeController.isLoadingTrending.value) {
        return SizedBox(
          height: 195.h,
          child: const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
        );
      }

      if (homeController.trendingError.value.isNotEmpty &&
          homeController.trendingMovies.isEmpty) {
        return _buildErrorBox(
          message: homeController.trendingError.value,
          onRetry: () => homeController.fetchTrendingMovies(),
        );
      }

      return SizedBox(
        height: 215.h,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: homeController.trendingMovies.length,
          separatorBuilder: (_, _) => SizedBox(width: 12.w),
          itemBuilder: (context, index) {
            final movie = homeController.trendingMovies[index];
            return _TrendingPosterCard(movie: movie, index: index);
          },
        ),
      );
    });
  }

  Widget _buildPopularList() {
    return Obx(() {
      if (homeController.isLoadingPopular.value) {
        return Padding(
          padding: EdgeInsets.symmetric(vertical: 30.h),
          child: const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
        );
      }

      if (homeController.popularError.value.isNotEmpty &&
          homeController.popularMovies.isEmpty) {
        return _buildErrorBox(
          message: homeController.popularError.value,
          onRetry: () => homeController.fetchPopularMovies(reset: true),
        );
      }

      if (homeController.popularMovies.isEmpty) {
        return Padding(
          padding: EdgeInsets.symmetric(vertical: 30.h),
          child: Center(
            child: Text(
              "No movies found",
              style: TextStyle(color: AppColors.mutedGrey, fontSize: 14.sp),
            ),
          ),
        );
      }

      return Column(
        children: [
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: homeController.popularMovies.length,
            separatorBuilder: (_, _) => SizedBox(height: 12.h),
            itemBuilder: (context, index) {
              final movie = homeController.popularMovies[index];
              return _PopularMovieCard(movie: movie);
            },
          ),
          if (homeController.isLoadingMore.value)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 16.h),
              child: const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            ),
        ],
      );
    });
  }

  Widget _buildErrorBox({
    required String message,
    required VoidCallback onRetry,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.borderGrey),
      ),
      child: Column(
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.red, fontSize: 13.sp),
          ),
          SizedBox(height: 10.h),
          ElevatedButton(
            onPressed: onRetry,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.darkInk,
            ),
            child: const Text("Retry"),
          ),
        ],
      ),
    );
  }
}

class _TrendingPosterCard extends StatelessWidget {
  final MovieModel movie;
  final int index;
  const _TrendingPosterCard({required this.movie, required this.index});

  @override
  Widget build(BuildContext context) {
    final fallbackAsset = index.isEven
        ? AppAssets.trendingPosterCard
        : AppAssets.trendingPosterCard2;
    final String firstGenre =
        movie.genres.isNotEmpty ? movie.genres.first : '';
    final String subtitle = [
      if (movie.releaseYear != null && movie.releaseYear!.isNotEmpty)
        movie.releaseYear!,
      if (firstGenre.isNotEmpty) firstGenre,
    ].join(' • ');

    return InkWell(
      borderRadius: BorderRadius.circular(14.r),
      onTap: () => Get.toNamed(
        AppRoutes.movieDetail,
        arguments: movie.id,
      ),
      child: SizedBox(
        width: 125.w,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                Container(
                  width: 125.w,
                  height: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14.r),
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
                  top: 8.h,
                  left: 8.w,
                  child: Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 6.w, vertical: 3.h),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.72),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.star_rounded,
                            color: AppColors.primary, size: 12.sp),
                        SizedBox(width: 3.w),
                        Text(
                          "${movie.rating ?? 0.0}",
                          style: TextStyle(
                            color: AppColors.pureWhite,
                            fontSize: 10.sp,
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
          SizedBox(height: 6.h),
          Text(
            movie.title ?? "",
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColors.pureWhite,
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (subtitle.isNotEmpty)
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: AppColors.mutedGrey, fontSize: 11.sp),
            ),
        ],
      ),
    ),
    );
  }
}

class _PopularMovieCard extends StatelessWidget {
  final MovieModel movie;
  const _PopularMovieCard({required this.movie});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14.r),
      onTap: () => Get.toNamed(
        AppRoutes.movieDetail,
        arguments: movie.id,
      ),
      child: Container(
        padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.borderGrey),
      ),
      child: Row(
        children: [
          Container(
            height: 78.h,
            width: 58.w,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(10.r),
              image: DecorationImage(
                image: (movie.posterUrl != null && movie.posterUrl!.isNotEmpty)
                    ? NetworkImage(movie.posterUrl!) as ImageProvider
                    : AssetImage(AppAssets.popularPoster),
                fit: BoxFit.cover,
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  movie.title ?? "",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.pureWhite,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  movie.genres.join(" • "),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.mutedGrey,
                    fontSize: 12.sp,
                  ),
                ),
                SizedBox(height: 6.h),
                Row(
                  children: [
                    Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(6.r),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.star_rounded,
                              color: AppColors.primary, size: 13.sp),
                          SizedBox(width: 3.w),
                          Text(
                            "${movie.rating ?? 0.0}",
                            style: TextStyle(
                              color: AppColors.primary,
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (movie.duration != null &&
                        movie.duration!.isNotEmpty) ...[
                      SizedBox(width: 8.w),
                      Icon(Icons.access_time,
                          color: AppColors.mutedGrey, size: 12.sp),
                      SizedBox(width: 3.w),
                      Text(
                        "${movie.duration} min",
                        style: TextStyle(
                          color: AppColors.mutedGrey,
                          fontSize: 11.sp,
                        ),
                      ),
                    ],
                    if (movie.releaseYear != null &&
                        movie.releaseYear!.isNotEmpty) ...[
                      SizedBox(width: 6.w),
                      Text(
                        "• ${movie.releaseYear!}",
                        style: TextStyle(
                          color: AppColors.mutedGrey,
                          fontSize: 11.sp,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          Container(
            height: 36.w,
            width: 36.w,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(10.r),
              border: Border.all(color: AppColors.borderGrey),
            ),
            child: Icon(
              movie.isBookmarked ? Icons.bookmark : Icons.bookmark_border,
              color: movie.isBookmarked ? AppColors.primary : AppColors.mutedGrey,
              size: 18.sp,
            ),
          ),
        ],
      ),
    ),
    );
  }
}
