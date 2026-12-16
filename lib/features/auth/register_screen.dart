import 'dart:convert';

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/app_strings.dart';
import '../../core/constants/feature_flags.dart';
import '../../core/network/api_endpoints.dart';
import '../../core/profile/profile_controller.dart';
import '../../core/storage/token_storage.dart';
import '../../core/constants/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_scale.dart';
import '../../core/widgets/app_message.dart';
import 'auth_widgets.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  late final TapGestureRecognizer _privacyTapRecognizer = TapGestureRecognizer()
    ..onTap = _openPrivacyPolicy;

  static final _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  bool _isLoading = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    _privacyTapRecognizer.dispose();
    super.dispose();
  }

  Future<void> _openPrivacyPolicy() async {
    final uri = Uri.parse(AppStrings.privacyPolicyUrl);
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && mounted) {
        _showMessage(AppStrings.privacyPolicyOpenError, isError: true);
      }
    } catch (e) {
      debugPrint('Failed to launch privacy policy: $e');
      if (mounted) {
        _showMessage(AppStrings.privacyPolicyOpenError, isError: true);
      }
    }
  }

  void _showMessage(String text, {bool isError = false}) {
    showAppMessage(
      context,
      text,
      variant: isError
          ? AppMessageVariant.errorThreePaws
          : AppMessageVariant.standard,
    );
  }

  String? _validateUsername(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return AppStrings.fieldRequired;
    if (text.length < 2) return AppStrings.usernameTooShort;
    return null;
  }

  String? _validateEmail(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return AppStrings.fieldRequired;
    if (!_emailRegex.hasMatch(text)) return AppStrings.emailInvalid;
    return null;
  }

  String? _validatePassword(String? value) {
    final text = value ?? '';
    if (text.isEmpty) return AppStrings.fieldRequired;
    if (text.length < 8) return AppStrings.passwordTooShort;
    return null;
  }

  String? _validateConfirm(String? value) {
    final text = value ?? '';
    if (text.isEmpty) return AppStrings.fieldRequired;
    if (text != _passwordController.text) return AppStrings.passwordsDontMatch;
    return null;
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final response = await http.post(
        ApiEndpoints.register,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': _usernameController.text.trim(),
          'email': _emailController.text.trim(),
          'password': _passwordController.text,
        }),
      );

      if (!mounted) return;

      if (response.statusCode == 200 || response.statusCode == 201) {
        String? token;
        if (response.body.isNotEmpty) {
          final data = jsonDecode(response.body);
          if (data is Map<String, dynamic>) {
            token = data['token'] as String?;
          }
        }

        if (token != null && token.isNotEmpty) {
          await TokenStorage().save(token);
          if (!mounted) return;
          final profile = ProfileController.instance;
          profile.setToken(token);
          profile.setEmail(_emailController.text.trim());
          profile.setName(_usernameController.text.trim());

          final navigator = Navigator.of(context, rootNavigator: true);
          navigator.pushNamedAndRemoveUntil(AppRoutes.home, (route) => false);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (navigator.mounted) {
              ScaffoldMessenger.of(navigator.context).showSnackBar(
                const SnackBar(content: Text(AppStrings.registerSuccess)),
              );
            }
          });
        } else {
          Navigator.pop(context, true);
        }
      } else {
        debugPrint('Register failed: ${response.statusCode} ${response.body}');
        final isEmailExists =
            response.statusCode == 403 || response.statusCode == 409;
        _showMessage(
          isEmailExists
              ? AppStrings.registerEmailExists
              : AppStrings.registerError,
          isError: true,
        );
      }
    } catch (e) {
      debugPrint('Register exception: $e');
      if (!mounted) return;
      _showMessage(AppStrings.connectionError, isError: true);
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScale(context);
    final h = s.height;
    final titleSize = s
        .font(AppDimens.authRegisterTitleScale)
        .clamp(AppDimens.authRegisterTitleMin, AppDimens.authRegisterTitleMax);
    final fieldPaddingV = (h * AppDimens.authRegisterFieldPaddingVFactor).clamp(
      AppDimens.authRegisterFieldPaddingVMin,
      AppDimens.authRegisterFieldPaddingVMax,
    );
    final fieldGap = (h * AppDimens.authRegisterFieldGapFactor).clamp(
      AppDimens.authRegisterFieldGapMin,
      AppDimens.authRegisterFieldGapMax,
    );
    final sectionGap = (h * AppDimens.authRegisterSectionGapFactor).clamp(
      AppDimens.authRegisterSectionGapMin,
      AppDimens.authRegisterSectionGapMax,
    );
    final buttonHeight = (h * AppDimens.authRegisterButtonHeightFactor).clamp(
      AppDimens.authRegisterButtonHeightMin,
      AppDimens.authRegisterButtonHeightMax,
    );

    return AuthScaffold(
      headerTopFactor: AppDimens.authRegisterHeaderTopFactor,
      formTopFactor: AppDimens.authRegisterFormTopFactor,
      maxFormTopHeightFactor: AppDimens.authRegisterMaxFormTopHeightFactor,
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              AppStrings.registerTitle,
              style: TextStyle(fontSize: titleSize, color: AppColors.text),
            ),
            SizedBox(height: fieldGap),
            TextFormField(
              controller: _usernameController,
              validator: _validateUsername,
              decoration: InputDecoration(
                hintText: AppStrings.usernameHint,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: AppDimens.fieldPaddingH,
                  vertical: fieldPaddingV,
                ),
              ),
            ),
            SizedBox(height: fieldGap),
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              validator: _validateEmail,
              decoration: InputDecoration(
                hintText: AppStrings.emailHint,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: AppDimens.fieldPaddingH,
                  vertical: fieldPaddingV,
                ),
              ),
            ),
            SizedBox(height: fieldGap),
            TextFormField(
              controller: _passwordController,
              obscureText: true,
              validator: _validatePassword,
              decoration: InputDecoration(
                hintText: AppStrings.passwordHint,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: AppDimens.fieldPaddingH,
                  vertical: fieldPaddingV,
                ),
              ),
            ),
            SizedBox(height: fieldGap),
            TextFormField(
              controller: _confirmController,
              obscureText: true,
              validator: _validateConfirm,
              decoration: InputDecoration(
                hintText: AppStrings.confirmPasswordHint,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: AppDimens.fieldPaddingH,
                  vertical: fieldPaddingV,
                ),
              ),
            ),
            if (FeatureFlags.showGoogleAuth) ...[
              SizedBox(height: sectionGap),
              FractionallySizedBox(
                widthFactor: 0.55,
                child: SizedBox(
                  height: s.w(0.12),
                  child: OutlinedButton(
                    onPressed: () {},
                    style:
                        OutlinedButton.styleFrom(
                          backgroundColor: AppColors.fieldFill,
                          foregroundColor: AppColors.primary,
                          shape: const StadiumBorder(),
                        ).copyWith(
                          side: WidgetStateProperty.resolveWith((states) {
                            if (states.contains(WidgetState.pressed) ||
                                states.contains(WidgetState.focused)) {
                              return const BorderSide(
                                color: AppColors.primary,
                                width: 2,
                              );
                            }
                            return BorderSide.none;
                          }),
                        ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        AppStrings.registerWithGoogle,
                        style: TextStyle(fontSize: s.font(0.04)),
                      ),
                    ),
                  ),
                ),
              ),
            ],
            SizedBox(height: sectionGap),
            AuthPrimaryButton(
              label: AppStrings.registerButton,
              height: buttonHeight,
              isLoading: _isLoading,
              onPressed: _register,
            ),
            SizedBox(height: s.w(0.03)),
            Text.rich(
              TextSpan(
                style: TextStyle(
                  fontSize: s.font(0.036),
                  color: AppColors.loginAccent,
                ),
                children: [
                  const TextSpan(text: AppStrings.registerPrivacyPrefix),
                  TextSpan(
                    text: AppStrings.registerPrivacyLink,
                    style: const TextStyle(
                      color: AppColors.blue,
                      decoration: TextDecoration.underline,
                      decorationColor: AppColors.blue,
                    ),
                    recognizer: _privacyTapRecognizer,
                  ),
                ],
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: sectionGap),
            Align(
              alignment: Alignment.centerLeft,
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text.rich(
                    TextSpan(
                      style: TextStyle(
                        fontSize: s.font(AppDimens.authSwitchTextScale),
                        color: AppColors.loginAccent,
                      ),
                      children: [
                        const TextSpan(
                          text:
                              '${AppStrings.haveAccountQuestion}\n'
                              '${AppStrings.haveAccountTap} ',
                        ),
                        TextSpan(
                          text: AppStrings.haveAccountLogin,
                          style: const TextStyle(color: AppColors.blue),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
