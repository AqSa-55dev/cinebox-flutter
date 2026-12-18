import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../controller/movie_detail_controller.dart';
import '../../../models/movie_detail_model.dart';
import '../../../models/review_model.dart';
import '../../../utils/app_assets.dart';
import '../../../utils/app_colors.dart';
import '../../components/custom_button.dart';

class MovieDetailScreen extends StatefulWidget {
  final dynamic movieId;

  const MovieDetailScreen({super.key, this.movieId});

  @override
  State<MovieDetailScreen> createState() => _MovieDetailScreenState();
}

class _MovieDetailScreenState extends State<MovieDetailScreen> {
  late final dynamic _resolvedMovieId;
  late final String _controllerTag;
  late final MovieDetailController _controller;

  static const List<Color> _avatarPalette = [
    Color(0xff2B4C7E),
    Color(0xff6B3E8E),
    Color(0xff236B5E),
    Color(0xff6E4A2A),
    Color(0xff6E2E42),
    Color(0xff3E4C63),
  ];

  @override
  void initState() {
    super.initState();
    final args = Get.arguments;
    if (widget.movieId != null) {
      _resolvedMovieId = widget.movieId;
    } else if (args is Map) {
      _resolvedMovieId = args['movieId'] ?? args['id'];
    } else {
      _resolvedMovieId = args;
    }

    _controllerTag = 'movie_detail_${_resolvedMovieId ?? 'unknown'}';
    _controller = Get.put(
      MovieDetailController(movieId: _resolvedMovieId),
      tag: _controllerTag,
    );
  }

  @override
  void dispose() {
    if (Get.isRegistered<MovieDetailController>(tag: _controllerTag)) {
      Get.delete<MovieDetailController>(tag: _controllerTag);
    }
    super.dispose();
  }

  Color _colorForName(String name) {
    if (name.isEmpty) return _avatarPalette.first;
    final hash = name.codeUnits.fold<int>(0, (acc, c) => acc + c);
    return _avatarPalette[hash % _avatarPalette.length];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Obx(() {
        if (_controller.isLoading.value && _controller.movie.value == null) {
          return _buildLoadingView();
        }

        if (_controller.errorMessage.value.isNotEmpty &&
            _controller.movie.value == null) {
          return _buildFullErrorView(_controller.errorMessage.value);
        }

        final movie = _controller.movie.value;
        if (movie == null) {
          return _buildFullErrorView('Movie not found');
        }

        return RefreshIndicator(
          color: AppColors.primary,
          backgroundColor: AppColors.surface,
          onRefresh: _controller.loadAll,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Backdrop + Top Icons + Overlapping Poster & Title
                _buildTopHeader(movie),
                SizedBox(height: 18.h),

                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 2. Duration / Year / Language Pills
                      Row(
                        children: [
                          Expanded(
                            child: _InfoPill(
                              icon: Icons.access_time,
                              text: movie.formattedRuntime,
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: _InfoPill(
                              icon: Icons.calendar_today_outlined,
                              text: movie.releaseYear.isNotEmpty
                                  ? movie.releaseYear
                                  : '--',
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: _InfoPill(
                              icon: Icons.language,
                              text: _controller.formatLanguage(movie.language),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 14.h),

                      // 3. Genres + Director
                      if (movie.genres.isNotEmpty ||
                          movie.directorName.isNotEmpty) ...[
                        Wrap(
                          spacing: 8.w,
                          runSpacing: 8.h,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            ...movie.genres
                                .map((genre) => _GenreBadge(label: genre)),
                            if (movie.directorName.isNotEmpty)
                              Padding(
                                padding: EdgeInsets.only(left: 4.w),
                                child: Text(
                                  'Directed by ${movie.directorName}',
                                  style: TextStyle(
                                    color: AppColors.mutedGrey,
                                    fontSize: 12.sp,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        SizedBox(height: 20.h),
                      ],

                      // 4. Storyline
                      Semantics(
                        header: true,
                        child: Text(
                          'Storyline',
                          style: TextStyle(
                            color: AppColors.pureWhite,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        movie.overview.isNotEmpty
                            ? movie.overview
                            : 'No storyline available for this movie.',
                        style: TextStyle(
                          color: AppColors.mutedGrey,
                          fontSize: 13.sp,
                          height: 1.5,
                        ),
                      ),
                      SizedBox(height: 22.h),

                      // 5. Cast
                      if (movie.cast.isNotEmpty) ...[
                        Semantics(
                          header: true,
                          child: Text(
                            'Cast',
                            style: TextStyle(
                              color: AppColors.pureWhite,
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        SizedBox(height: 12.h),
                        _buildCastList(movie.cast),
                        SizedBox(height: 22.h),
                      ],

                      // 6. Reviews Header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Semantics(
                            header: true,
                            child: Text(
                              'Reviews',
                              style: TextStyle(
                                color: AppColors.pureWhite,
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Semantics(
                            button: true,
                            label: 'Write a review',
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(20.r),
                                onTap: () => _openWriteReviewSheet(context),
                                child: Container(
                                  constraints: const BoxConstraints(
                                    minHeight: 36,
                                  ),
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 12.w,
                                    vertical: 6.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary
                                        .withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(20.r),
                                    border: Border.all(
                                      color: AppColors.primary
                                          .withValues(alpha: 0.45),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.add,
                                        color: AppColors.primary,
                                        size: 14.sp,
                                      ),
                                      SizedBox(width: 4.w),
                                      Text(
                                        'Write review',
                                        style: TextStyle(
                                          color: AppColors.primary,
                                          fontSize: 12.sp,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 12.h),

                      // Rating Summary Card
                      _buildRatingSummary(),
                      SizedBox(height: 12.h),

                      // Dynamic Reviews List
                      _buildReviewsList(),
                      SizedBox(height: 24.h),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }),
      bottomNavigationBar: Obx(() {
        if (_controller.movie.value == null) {
          return const SizedBox.shrink();
        }
        final inWatchlist = _controller.isInWatchlist.value;
        final isBusy = _controller.isWatchlistBusy.value;

        return SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 12.h),
            child: CustomButton(
              buttonText:
                  inWatchlist ? 'Remove from Watchlist' : 'Add to Watchlist',
              useGradient: !inWatchlist,
              buttonColor: AppColors.surface,
              textColor: inWatchlist ? AppColors.primary : AppColors.darkInk,
              isLoading: isBusy,
              onButtonTap: _controller.toggleWatchlist,
            ),
          ),
        );
      }),
    );
  }

  Widget _buildLoadingView() {
    return Stack(
      children: [
        SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
            child: _buildBackButton(),
          ),
        ),
        const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      ],
    );
  }

  Widget _buildFullErrorView(String message) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildBackButton(),
            Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.error_outline_rounded,
                      color: AppColors.red,
                      size: 46.sp,
                    ),
                    SizedBox(height: 12.h),
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.pureWhite,
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 18.h),
                    SizedBox(
                      width: 160.w,
                      child: CustomButton(
                        buttonText: 'Retry',
                        onButtonTap: _controller.loadAll,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBackButton() {
    return Semantics(
      button: true,
      label: 'Go back',
      child: Material(
        color: Colors.black.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(12.r),
        child: InkWell(
          borderRadius: BorderRadius.circular(12.r),
          onTap: () => Get.back(),
          child: Container(
            height: 44.w,
            width: 44.w,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.15),
              ),
            ),
            child: Icon(
              Icons.arrow_back_ios_new,
              color: AppColors.pureWhite,
              size: 16.sp,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBookmarkButton() {
    return Obx(() {
      final inWatchlist = _controller.isInWatchlist.value;
      final isBusy = _controller.isWatchlistBusy.value;

      return Semantics(
        button: true,
        label: inWatchlist ? 'Remove from watchlist' : 'Add to watchlist',
        child: Material(
          color: Colors.black.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(12.r),
          child: InkWell(
            borderRadius: BorderRadius.circular(12.r),
            onTap: isBusy ? null : _controller.toggleWatchlist,
            child: Container(
              height: 44.w,
              width: 44.w,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: inWatchlist
                      ? AppColors.primary.withValues(alpha: 0.65)
                      : Colors.white.withValues(alpha: 0.15),
                ),
              ),
              child: Center(
                child: isBusy
                    ? SizedBox(
                        height: 16.w,
                        width: 16.w,
                        child: const CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.primary,
                        ),
                      )
                    : Icon(
                        inWatchlist
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        color: inWatchlist
                            ? AppColors.primary
                            : AppColors.pureWhite,
                        size: 20.sp,
                      ),
              ),
            ),
          ),
        ),
      );
    });
  }

  Widget _buildTopHeader(MovieDetailModel movie) {
    final backdropSource = (movie.backdropUrl != null &&
            movie.backdropUrl!.trim().isNotEmpty)
        ? movie.backdropUrl!.trim()
        : (movie.posterUrl != null && movie.posterUrl!.trim().isNotEmpty
            ? movie.posterUrl!.trim()
            : null);

    return SizedBox(
      height: 300.h,
      child: Stack(
        children: [
          // Backdrop Image + Fade
          SizedBox(
            height: 235.h,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (backdropSource != null)
                  Image.network(
                    backdropSource,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Image.asset(
                      AppAssets.trendingPosterCard,
                      fit: BoxFit.cover,
                    ),
                  )
                else
                  Image.asset(
                    AppAssets.trendingPosterCard,
                    fit: BoxFit.cover,
                  ),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        AppColors.background.withValues(alpha: 0.25),
                        AppColors.background.withValues(alpha: 0.72),
                        AppColors.background,
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Back & Bookmark Buttons
          SafeArea(
            bottom: false,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildBackButton(),
                  _buildBookmarkButton(),
                ],
              ),
            ),
          ),

          // Poster + Title + Rating
          Positioned(
            left: 20.w,
            right: 20.w,
            bottom: 0,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  height: 145.h,
                  width: 100.w,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14.r),
                    border: Border.all(color: AppColors.borderGrey),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: (movie.posterUrl != null &&
                          movie.posterUrl!.trim().isNotEmpty)
                      ? Image.network(
                          movie.posterUrl!.trim(),
                          fit: BoxFit.cover,
                          semanticLabel: '${movie.title} poster',
                          errorBuilder: (_, _, _) => Image.asset(
                            AppAssets.trendingPosterCard,
                            fit: BoxFit.cover,
                          ),
                        )
                      : Image.asset(
                          AppAssets.trendingPosterCard,
                          fit: BoxFit.cover,
                          semanticLabel: '${movie.title} poster',
                        ),
                ),
                SizedBox(width: 14.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        movie.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.pureWhite,
                          fontSize: 21.sp,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (movie.tagline.isNotEmpty) ...[
                        SizedBox(height: 4.h),
                        Text(
                          movie.tagline,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppColors.mutedGrey,
                            fontSize: 12.sp,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                      SizedBox(height: 10.h),
                      MergeSemantics(
                        child: Row(
                          children: [
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 8.w,
                                vertical: 4.h,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.star_rounded,
                                    color: AppColors.darkInk,
                                    size: 14.sp,
                                  ),
                                  SizedBox(width: 3.w),
                                  Text(
                                    movie.rating.toStringAsFixed(1),
                                    style: TextStyle(
                                      color: AppColors.darkInk,
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: 10.w),
                            Flexible(
                              child: Text(
                                _controller.formatVotes(movie.voteCount),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: AppColors.mutedGrey,
                                  fontSize: 12.sp,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 6.h),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCastList(List<CastMemberModel> cast) {
    return SizedBox(
      height: 112.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: cast.length,
        separatorBuilder: (_, _) => SizedBox(width: 14.w),
        itemBuilder: (context, index) {
          final member = cast[index];
          final avatarColor = _colorForName(member.name);
          final hasPhoto = member.profileUrl != null &&
              member.profileUrl!.trim().isNotEmpty;

          return MergeSemantics(
            child: SizedBox(
              width: 70.w,
              child: Column(
                children: [
                  Container(
                    height: 54.w,
                    width: 54.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: avatarColor,
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.7),
                        width: 1.5,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: hasPhoto
                        ? Image.network(
                            member.profileUrl!.trim(),
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Center(
                              child: Text(
                                member.initials,
                                style: TextStyle(
                                  color: AppColors.pureWhite,
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          )
                        : Center(
                            child: Text(
                              member.initials,
                              style: TextStyle(
                                color: AppColors.pureWhite,
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    member.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.pureWhite,
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (member.character.isNotEmpty)
                    Text(
                      member.character,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.mutedGrey,
                        fontSize: 10.sp,
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildRatingSummary() {
    return Obx(() {
      final avg = _controller.averageRating.value;
      final count = _controller.reviewCount.value;
      final roundedStars = avg.round().clamp(0, 5);
      final countLabel = count == 1
          ? 'Based on 1 review'
          : 'Based on $count reviews';

      return MergeSemantics(
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: AppColors.borderGrey),
          ),
          child: Row(
            children: [
              Text(
                count > 0 ? avg.toStringAsFixed(1) : '0.0',
                style: TextStyle(
                  color: AppColors.pureWhite,
                  fontSize: 32.sp,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: List.generate(
                        5,
                        (index) => Icon(
                          Icons.star_rounded,
                          color: index < roundedStars
                              ? AppColors.primary
                              : AppColors.borderGrey,
                          size: 18.sp,
                        ),
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      count > 0 ? countLabel : 'No reviews yet',
                      style: TextStyle(
                        color: AppColors.mutedGrey,
                        fontSize: 11.sp,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildReviewsList() {
    return Obx(() {
      if (_controller.isLoadingReviews.value && _controller.reviews.isEmpty) {
        return Padding(
          padding: EdgeInsets.symmetric(vertical: 20.h),
          child: const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
        );
      }

      if (_controller.reviewsError.value.isNotEmpty &&
          _controller.reviews.isEmpty) {
        return Container(
          width: double.infinity,
          padding: EdgeInsets.all(14.w),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: AppColors.borderGrey),
          ),
          child: Column(
            children: [
              Text(
                _controller.reviewsError.value,
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.red, fontSize: 12.sp),
              ),
              SizedBox(height: 10.h),
              TextButton(
                onPressed: _controller.fetchReviews,
                child: const Text(
                  'Retry',
                  style: TextStyle(color: AppColors.primary),
                ),
              ),
            ],
          ),
        );
      }

      if (_controller.reviews.isEmpty) {
        return Container(
          width: double.infinity,
          padding: EdgeInsets.all(18.w),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: AppColors.borderGrey),
          ),
          child: Text(
            'Be the first to share your thoughts on this movie.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.mutedGrey,
              fontSize: 12.sp,
            ),
          ),
        );
      }

      return ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _controller.reviews.length,
        separatorBuilder: (_, _) => SizedBox(height: 10.h),
        itemBuilder: (context, index) {
          final review = _controller.reviews[index];
          return _ReviewCard(
            review: review,
            avatarColor: _colorForName(review.userName),
            formattedDate: _controller.formatReviewDate(review.createdAt),
          );
        },
      );
    });
  }

  void _openWriteReviewSheet(BuildContext context) {
    _controller.prepareReviewForm();

    Get.bottomSheet(
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22.r)),
      ),
      Padding(
        padding: EdgeInsets.fromLTRB(
          20.w,
          16.h,
          20.w,
          MediaQuery.of(context).viewInsets.bottom + 20.h,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: AppColors.borderGrey,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
              ),
              SizedBox(height: 16.h),
              Text(
                'Write a Review',
                style: TextStyle(
                  color: AppColors.pureWhite,
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 6.h),
              Text(
                'Tap a star to rate this movie',
                style: TextStyle(
                  color: AppColors.mutedGrey,
                  fontSize: 12.sp,
                ),
              ),
              SizedBox(height: 12.h),
              Obx(() {
                final selected = _controller.selectedReviewRating.value;
                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    final value = index + 1;
                    final isFilled = value <= selected;
                    return Semantics(
                      button: true,
                      selected: isFilled,
                      label: '$value ${value == 1 ? 'star' : 'stars'}',
                      child: IconButton(
                        onPressed: () =>
                            _controller.selectedReviewRating.value = value,
                        iconSize: 34.sp,
                        icon: Icon(
                          Icons.star_rounded,
                          color: isFilled
                              ? AppColors.primary
                              : AppColors.borderGrey,
                        ),
                      ),
                    );
                  }),
                );
              }),
              SizedBox(height: 10.h),
              TextField(
                controller: _controller.reviewCommentController,
                maxLines: 4,
                maxLength: 500,
                style: TextStyle(
                  color: AppColors.pureWhite,
                  fontSize: 13.sp,
                ),
                cursorColor: AppColors.primary,
                decoration: InputDecoration(
                  hintText: 'Share what you liked or didn\'t like...',
                  hintStyle: TextStyle(
                    color: AppColors.mutedGrey,
                    fontSize: 13.sp,
                  ),
                  filled: true,
                  fillColor: AppColors.background,
                  counterStyle: TextStyle(
                    color: AppColors.mutedGrey,
                    fontSize: 11.sp,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14.r),
                    borderSide: const BorderSide(color: AppColors.borderGrey),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14.r),
                    borderSide: const BorderSide(color: AppColors.primary),
                  ),
                ),
              ),
              Obx(() {
                final err = _controller.reviewFormError.value;
                if (err.isEmpty) return const SizedBox.shrink();
                return Padding(
                  padding: EdgeInsets.only(top: 6.h),
                  child: Text(
                    err,
                    style: TextStyle(
                      color: AppColors.red,
                      fontSize: 12.sp,
                    ),
                  ),
                );
              }),
              SizedBox(height: 14.h),
              Obx(
                () => CustomButton(
                  buttonText: 'Submit Review',
                  isLoading: _controller.isSubmittingReview.value,
                  onButtonTap: _controller.submitReview,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  final IconData icon;
  final String text;
  const _InfoPill({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.borderGrey),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: AppColors.primary, size: 14.sp),
          SizedBox(width: 6.w),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.pureWhite,
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GenreBadge extends StatelessWidget {
  final String label;
  const _GenreBadge({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.35),
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: AppColors.primary,
          fontSize: 11.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final ReviewModel review;
  final Color avatarColor;
  final String formattedDate;

  const _ReviewCard({
    required this.review,
    required this.avatarColor,
    required this.formattedDate,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.borderGrey),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 36.w,
                width: 36.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: avatarColor,
                ),
                child: Center(
                  child: Text(
                    review.initials,
                    style: TextStyle(
                      color: AppColors.pureWhite,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            review.userName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: AppColors.pureWhite,
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (review.isMine) ...[
                          SizedBox(width: 6.w),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 6.w,
                              vertical: 1.h,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(6.r),
                            ),
                            child: Text(
                              'You',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontSize: 9.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (formattedDate.isNotEmpty)
                      Text(
                        formattedDate,
                        style: TextStyle(
                          color: AppColors.mutedGrey,
                          fontSize: 11.sp,
                        ),
                      ),
                  ],
                ),
              ),
              Semantics(
                label: '${review.rating} out of 5 stars',
                child: Row(
                  children: List.generate(
                    5,
                    (index) => Icon(
                      Icons.star_rounded,
                      color: index < review.rating
                          ? AppColors.primary
                          : AppColors.borderGrey,
                      size: 14.sp,
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Text(
            review.comment,
            style: TextStyle(
              color: AppColors.labelGrey,
              fontSize: 12.sp,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
