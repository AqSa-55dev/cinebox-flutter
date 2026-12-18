import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../controller/watchlist_controller.dart';
import '../../../models/watchlist_item_model.dart';
import '../../../utils/app_assets.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/app_routes.dart';

class WatchlistScreen extends StatelessWidget {
  const WatchlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final WatchlistController controller = Get.put(WatchlistController());

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          backgroundColor: AppColors.surface,
          onRefresh: () => controller.fetchWatchlist(showLoader: false),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Semantics(
                            header: true,
                            child: Text(
                              'My Watchlist',
                              style: TextStyle(
                                color: AppColors.pureWhite,
                                fontSize: 26.sp,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            'Movies you saved to watch later',
                            style: TextStyle(
                              color: AppColors.mutedGrey,
                              fontSize: 12.sp,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Obx(
                      () => Semantics(
                        label: '${controller.items.length} saved movies',
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 10.w,
                            vertical: 6.h,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(
                              color: AppColors.primary.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.bookmark_border_rounded,
                                color: AppColors.primary,
                                size: 15.sp,
                              ),
                              SizedBox(width: 4.w),
                              Text(
                                '${controller.items.length}',
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20.h),

                // Content
                Obx(() {
                  if (controller.isLoading.value && controller.items.isEmpty) {
                    return Padding(
                      padding: EdgeInsets.symmetric(vertical: 80.h),
                      child: const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      ),
                    );
                  }

                  if (controller.errorMessage.value.isNotEmpty &&
                      controller.items.isEmpty) {
                    return _buildErrorState(
                      message: controller.errorMessage.value,
                      onRetry: controller.fetchWatchlist,
                    );
                  }

                  if (controller.items.isEmpty) {
                    return _buildEmptyState();
                  }

                  return ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: controller.items.length,
                    separatorBuilder: (_, _) => SizedBox(height: 12.h),
                    itemBuilder: (context, index) {
                      final item = controller.items[index];
                      return Obx(() {
                        final isRemoving = controller.removingIds.contains(
                          item.movieId.toString(),
                        );
                        return _WatchlistCard(
                          item: item,
                          isRemoving: isRemoving,
                          onTap: () async {
                            await Get.toNamed(
                              AppRoutes.movieDetail,
                              arguments: item.movieId,
                            );
                            controller.fetchWatchlist(showLoader: false);
                          },
                          onRemove: () =>
                              controller.removeFromWatchlist(item.movieId),
                        );
                      });
                    },
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState({
    required String message,
    required VoidCallback onRetry,
  }) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(top: 40.h),
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.borderGrey),
      ),
      child: Column(
        children: [
          Icon(
            Icons.error_outline_rounded,
            color: AppColors.red,
            size: 40.sp,
          ),
          SizedBox(height: 10.h),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.pureWhite,
              fontSize: 13.sp,
            ),
          ),
          SizedBox(height: 12.h),
          ElevatedButton(
            onPressed: onRetry,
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

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(top: 50.h),
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 36.h),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.borderGrey),
      ),
      child: Column(
        children: [
          Icon(
            Icons.bookmark_border_rounded,
            color: AppColors.mutedGrey,
            size: 48.sp,
          ),
          SizedBox(height: 12.h),
          Text(
            'Your watchlist is empty',
            style: TextStyle(
              color: AppColors.pureWhite,
              fontSize: 16.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            'Tap any movie and save it to keep track of what you want to watch.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.mutedGrey,
              fontSize: 12.sp,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _WatchlistCard extends StatelessWidget {
  final WatchlistItemModel item;
  final bool isRemoving;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  const _WatchlistCard({
    required this.item,
    required this.isRemoving,
    required this.onTap,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final hasPoster =
        item.posterUrl != null && item.posterUrl!.trim().isNotEmpty;

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(16.r),
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: AppColors.borderGrey),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10.r),
                child: SizedBox(
                  height: 86.h,
                  width: 62.w,
                  child: hasPoster
                      ? Image.network(
                          item.posterUrl!.trim(),
                          fit: BoxFit.cover,
                          semanticLabel: '${item.title} poster',
                          errorBuilder: (_, _, _) => Image.asset(
                            AppAssets.trendingPosterCard,
                            fit: BoxFit.cover,
                          ),
                        )
                      : Image.asset(
                          AppAssets.trendingPosterCard,
                          fit: BoxFit.cover,
                          semanticLabel: '${item.title} poster',
                        ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.pureWhite,
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (item.genresText.isNotEmpty) ...[
                      SizedBox(height: 3.h),
                      Text(
                        item.genresText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.mutedGrey,
                          fontSize: 12.sp,
                        ),
                      ),
                    ],
                    SizedBox(height: 6.h),
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 6.w,
                            vertical: 2.h,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(6.r),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.star_rounded,
                                color: AppColors.primary,
                                size: 13.sp,
                              ),
                              SizedBox(width: 3.w),
                              Text(
                                item.rating.toStringAsFixed(1),
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 11.sp,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (item.durationAndYear.isNotEmpty) ...[
                          SizedBox(width: 8.w),
                          Icon(
                            Icons.access_time,
                            color: AppColors.mutedGrey,
                            size: 12.sp,
                          ),
                          SizedBox(width: 4.w),
                          Flexible(
                            child: Text(
                              item.durationAndYear,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: AppColors.mutedGrey,
                                fontSize: 11.sp,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (item.addedRelativeText.isNotEmpty) ...[
                      SizedBox(height: 6.h),
                      Text(
                        item.addedRelativeText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.mutedGrey,
                          fontSize: 11.sp,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              Semantics(
                button: true,
                label: 'Remove ${item.title} from watchlist',
                child: Material(
                  color: AppColors.red.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10.r),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10.r),
                    onTap: isRemoving ? null : onRemove,
                    child: SizedBox(
                      height: 44.w,
                      width: 44.w,
                      child: Center(
                        child: isRemoving
                            ? SizedBox(
                                height: 16.w,
                                width: 16.w,
                                child: const CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.red,
                                ),
                              )
                            : Icon(
                                Icons.delete_outline_rounded,
                                color: AppColors.red,
                                size: 19.sp,
                              ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
