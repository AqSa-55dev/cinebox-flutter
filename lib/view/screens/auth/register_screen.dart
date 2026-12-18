import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../controller/auth_controller.dart';
import '../../../utils/app_colors.dart';
import '../../components/custom_button.dart';
import '../../components/custom_text_field.dart';

class RegisterScreen extends StatelessWidget {
  RegisterScreen({super.key});

  final AuthController authController = Get.put(AuthController());
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Back button
                InkWell(
                  borderRadius: BorderRadius.circular(12.r),
                  onTap: () => Get.back(),
                  child: Container(
                    height: 40.w,
                    width: 40.w,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(color: AppColors.borderGrey),
                    ),
                    child: Icon(
                      Icons.arrow_back_ios_new,
                      color: AppColors.pureWhite,
                      size: 16.sp,
                    ),
                  ),
                ),
                SizedBox(height: 24.h),

                Text(
                  "Create account",
                  style: TextStyle(
                    color: AppColors.pureWhite,
                    fontSize: 28.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  "Join CineBox to build your watchlist and share reviews.",
                  style: TextStyle(
                    color: AppColors.mutedGrey,
                    fontSize: 14.sp,
                  ),
                ),
                SizedBox(height: 28.h),

                // Full Name
                Text(
                  "Full name",
                  style: TextStyle(
                    color: AppColors.labelGrey,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 8.h),
                CustomTextField(
                  hintText: "Ali Khan",
                  prefixIcon: Icons.person_outline,
                  controller: authController.nameController,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Please enter your full name";
                    }
                    return null;
                  },
                ),
                SizedBox(height: 16.h),

                // Email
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
                  hintText: "ali@test.com",
                  prefixIcon: Icons.mail_outline,
                  keyboardType: TextInputType.emailAddress,
                  controller: authController.emailController,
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
                SizedBox(height: 16.h),

                // Password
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
                    isObscure: authController.isPasswordObscure.value,
                    suffixIcon: authController.isPasswordObscure.value
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    onSuffixTap: () => authController.isPasswordObscure.value =
                        !authController.isPasswordObscure.value,
                    controller: authController.passwordController,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Please enter a password";
                      }
                      if (value.length < 6) {
                        return "Password must be at least 6 characters";
                      }
                      return null;
                    },
                  ),
                ),
                SizedBox(height: 16.h),

                // Confirm Password (must match)
                Text(
                  "Confirm password",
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
                    isObscure: authController.isConfirmPasswordObscure.value,
                    suffixIcon: authController.isConfirmPasswordObscure.value
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    onSuffixTap: () =>
                        authController.isConfirmPasswordObscure.value =
                            !authController.isConfirmPasswordObscure.value,
                    controller: authController.confirmPasswordController,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Please confirm your password";
                      }
                      if (value != authController.passwordController.text) {
                        return "Passwords do not match";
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
                    padding:
                        EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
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

                // Create account button
                Obx(
                  () => CustomButton(
                    buttonText: "Create account",
                    isLoading: authController.isLoading.value,
                    onButtonTap: () {
                      if (_formKey.currentState!.validate()) {
                        authController.register();
                      }
                    },
                  ),
                ),
                SizedBox(height: 24.h),

                // Already have an account? Log in
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Already have an account? ",
                      style: TextStyle(
                        color: AppColors.mutedGrey,
                        fontSize: 14.sp,
                      ),
                    ),
                    InkWell(
                      onTap: () => Get.back(),
                      child: Text(
                        "Log in",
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
        ),
      ),
    );
  }
}
