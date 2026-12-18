import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../controller/auth_controller.dart';
import '../../../utils/app_assets.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/app_routes.dart';
import '../../components/custom_button.dart';
import '../../components/custom_text_field.dart';

class LoginScreen extends StatelessWidget {
  LoginScreen({super.key});

  final AuthController authController = Get.put(AuthController());
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top poster collage with bottom fade into background
              SizedBox(
                height: 350.h,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      AppAssets.loginImage,
                      fit: BoxFit.cover,
                    ),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: const [0.0, 0.55, 1.0],
                          colors: [
                            AppColors.background.withValues(alpha: 0.15),
                            AppColors.background.withValues(alpha: 0.75),
                            AppColors.background,
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 24.w,
                      bottom: 12.h,
                      child: Row(
                        children: [
                          Container(
                            height: 38.w,
                            width: 38.w,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10.r),
                              gradient: const LinearGradient(
                                colors: [
                                  AppColors.primaryStart,
                                  AppColors.primaryEnd,
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                            ),
                            child: Icon(
                              Icons.theaters_outlined,
                              color: AppColors.darkInk,
                              size: 22.sp,
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Text(
                            "CineBox",
                            style: TextStyle(
                              color: AppColors.pureWhite,
                              fontSize: 20.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Form Content
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 8.h),
                    Text(
                      "Welcome back",
                      style: TextStyle(
                        color: AppColors.pureWhite,
                        fontSize: 28.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      "Log in to continue your movie journey.",
                      style: TextStyle(
                        color: AppColors.mutedGrey,
                        fontSize: 14.sp,
                      ),
                    ),
                    SizedBox(height: 24.h),

                    // Email Field
                    Text(
                      "Email",
                      style: TextStyle(
                        color: AppColors.labelGrey,
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    CustomTextField(
                      hintText: "demo@cinebox.com",
                      prefixIcon: Icons.mail_outline,
                      keyboardType: TextInputType.emailAddress,
                      controller: authController.loginEmailController,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return "Please enter your email";
                        }
                        if (!GetUtils.isEmail(value.trim())) {
                          return "Please enter a valid email";
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 18.h),

                    // Password Field
                    Text(
                      "Password",
                      style: TextStyle(
                        color: AppColors.labelGrey,
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Obx(
                      () => CustomTextField(
                        hintText: "•••••••••",
                        prefixIcon: Icons.lock_outline,
                        isObscure: authController.isLoginObscure.value,
                        suffixIcon: authController.isLoginObscure.value
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        onSuffixTap: () => authController.isLoginObscure.value =
                            !authController.isLoginObscure.value,
                        controller: authController.loginPasswordController,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Please enter your password";
                          }
                          if (value.length < 6) {
                            return "Password must be at least 6 characters";
                          }
                          return null;
                        },
                      ),
                    ),

                    // API Error on Screen
                    Obx(() {
                      if (authController.errorMessage.value.isEmpty) {
                        return SizedBox(height: 24.h);
                      }
                      return Container(
                        width: double.infinity,
                        margin: EdgeInsets.only(top: 14.h, bottom: 16.h),
                        padding: EdgeInsets.symmetric(
                            horizontal: 12.w, vertical: 10.h),
                        decoration: BoxDecoration(
                          color: AppColors.red.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10.r),
                          border: Border.all(color: AppColors.red),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.error_outline,
                                color: AppColors.red, size: 18.sp),
                            SizedBox(width: 8.w),
                            Expanded(
                              child: Text(
                                authController.errorMessage.value,
                                style: TextStyle(
                                  color: AppColors.red,
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),

                    // Log in Button with Loader
                    Obx(
                      () => CustomButton(
                        buttonText: "Log in",
                        isLoading: authController.isLoading.value,
                        onButtonTap: () {
                          if (_formKey.currentState!.validate()) {
                            authController.login();
                          }
                        },
                      ),
                    ),
                    SizedBox(height: 24.h),

                    // Sign up Link
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Don't have an account? ",
                          style: TextStyle(
                            color: AppColors.mutedGrey,
                            fontSize: 14.sp,
                          ),
                        ),
                        InkWell(
                          onTap: () {
                            authController.errorMessage.value = '';
                            Get.toNamed(AppRoutes.register);
                          },
                          child: Text(
                            "Sign up",
                            style: TextStyle(
                              color: AppColors.primary,
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 24.h),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
