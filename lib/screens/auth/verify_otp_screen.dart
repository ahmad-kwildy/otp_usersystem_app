import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_text_styles.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/loading_overlay.dart';
import '../../utils/validators.dart';
import '../../utils/toast_helper.dart';

class VerifyOTPScreen extends StatefulWidget {
  const VerifyOTPScreen({super.key});

  @override
  State<VerifyOTPScreen> createState() => _VerifyOTPScreenState();
}

class _VerifyOTPScreenState extends State<VerifyOTPScreen> {
  final _formKey = GlobalKey<FormState>();
  final _otpController = TextEditingController();

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _handleVerifyOTP() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider>();
    authProvider.clearError();

    final success = await authProvider.verifyOTP(
      code: _otpController.text.trim(),
    );

    if (mounted) {
      if (success) {
        ToastHelper.showSuccess('Account verified successfully!');
        Navigator.pushReplacementNamed(context, '/home');
      } else if (authProvider.errorMessage != null) {
        ToastHelper.showError(authProvider.errorMessage!);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<AuthProvider>(
        builder: (context, authProvider, child) {
          return LoadingOverlay(
            isLoading: authProvider.isLoading,
            message: 'Verifying OTP...',
            child: Container(
              decoration: const BoxDecoration(
                gradient: AppColors.backgroundGradient,
              ),
              child: SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 60),
                        _buildHeader(),
                        const SizedBox(height: 40),
                        _buildOTPForm(),
                        const SizedBox(height: 32),
                        _buildVerifyButton(),
                        const SizedBox(height: 16),
                        _buildSkipButton(),
                        const SizedBox(height: 24),
                        _buildResendPrompt(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryOpacity30,
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: const Icon(
            Icons.security_outlined,
            size: 40,
            color: AppColors.onPrimary,
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'Verify OTP',
          style: AppTextStyles.h1,
        ),
        const SizedBox(height: 8),
        Consumer<AuthProvider>(
          builder: (context, authProvider, child) {
            return Text(
              'We sent a verification code to\n${authProvider.user?.phone ?? 'your phone'}',
              style: AppTextStyles.bodyLarge.copyWith(
                color: AppColors.grey600,
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildOTPForm() {
    return Column(
      children: [
        CustomTextField(
          label: 'Verification Code',
          hint: 'Enter 6-digit code',
          controller: _otpController,
          keyboardType: TextInputType.number,
          validator: Validators.otpCode,
          prefixIcon: const Icon(
            Icons.pin_outlined,
            color: AppColors.grey500,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.infoOpacity10,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.infoOpacity30,
            ),
          ),
          child: Row(
            children: [
              Icon(
                Icons.info_outline,
                color: AppColors.info,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'تم إرسال رمز التحقق عبر SMS. في حالة عدم وصول الرسالة، استخدم الرمز التجريبي: 1234',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.info,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildVerifyButton() {
    return CustomButton(
      text: 'Verify Code',
      onPressed: _handleVerifyOTP,
    );
  }

  Widget _buildSkipButton() {
    return CustomButton(
      text: 'Skip Verification (For Testing)',
      type: ButtonType.outline,
      onPressed: () async {
        final authProvider = context.read<AuthProvider>();
        // تحديث المستخدم كمتحقق منه للاختبار
        if (authProvider.user != null) {
          final verifiedUser = authProvider.user!.copyWith(isVerified: true);
          authProvider.setUser(verifiedUser);
          await authProvider.saveUserToPrefs(verifiedUser);
          authProvider.setState(AuthState.authenticated);
          
          if (mounted) {
            ToastHelper.showSuccess('Verification skipped for testing!');
            Navigator.pushReplacementNamed(context, '/home');
          }
        }
      },
    );
  }

  Widget _buildResendPrompt() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          "Didn't receive the code? ",
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.grey600,
          ),
        ),
        TextButton(
          onPressed: () {
            ToastHelper.showInfo('Resend functionality will be implemented');
          },
          child: Text(
            'Resend',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
