import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../controller/watchlist_controller.dart';
import '../../utils/app_colors.dart';
import 'main_screens/home_screen.dart';
import 'main_screens/profile_screen.dart';
import 'main_screens/search_screen.dart';
import 'main_screens/watchlist_screen.dart';

class BottomNavScreen extends StatefulWidget {
  final int initialIndex;

  const BottomNavScreen({
    super.key,
    this.initialIndex = 0,
  });

  @override
  State<BottomNavScreen> createState() => _BottomNavScreenState();
}

class _BottomNavScreenState extends State<BottomNavScreen> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    if (index == 2 && Get.isRegistered<WatchlistController>()) {
      Get.find<WatchlistController>().fetchWatchlist(showLoader: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> listOfScreens = [
      HomeScreen(
        onSearchTap: () {
          _onItemTapped(1);
        },
      ),
      const SearchScreen(),
      const WatchlistScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(
        index: _selectedIndex,
        children: listOfScreens,
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          height: 54.h,
          margin: EdgeInsets.fromLTRB(18.w, 4.h, 18.w, 10.h),
          padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 6.h),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18.r),
            border: Border.all(color: AppColors.borderGrey),
          ),
          child: Row(
            children: [
              _buildNavItem(
                index: 0,
                icon: Icons.home_outlined,
                selectedIcon: Icons.home_rounded,
                label: 'Home',
              ),
              _buildNavItem(
                index: 1,
                icon: Icons.search_rounded,
                selectedIcon: Icons.search_rounded,
                label: 'Search',
              ),
              _buildNavItem(
                index: 2,
                icon: Icons.bookmark_border_rounded,
                selectedIcon: Icons.bookmark_rounded,
                label: 'Watchlist',
              ),
              _buildNavItem(
                index: 3,
                icon: Icons.person_outline_rounded,
                selectedIcon: Icons.person_rounded,
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required IconData selectedIcon,
    required String label,
  }) {
    final bool isSelected = _selectedIndex == index;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(14.r),
        onTap: () => _onItemTapped(index),
        child: Container(
          height: double.infinity,
          margin: EdgeInsets.symmetric(horizontal: 2.w),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primary.withValues(alpha: 0.18)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(13.r),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isSelected ? selectedIcon : icon,
                size: 19.sp,
                color: isSelected ? AppColors.primary : AppColors.mutedGrey,
              ),
              if (isSelected) ...[
                SizedBox(width: 5.w),
                Text(
                  label,
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
