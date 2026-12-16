import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;

import '../../core/widgets/app_message.dart';
import '../../core/profile/profile_controller.dart';
import '../../core/constants/app_routes.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/feature_flags.dart';
import '../../core/network/api_endpoints.dart';
import '../../core/network/user_info_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_scale.dart';
import '../../core/storage/token_storage.dart';
import 'auth_widgets.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _tokenStorage = TokenStorage();
  static const Duration _loginTimeout = Duration(seconds: 10);

  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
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

  String? _validateRequired(String? value) {
    if ((value ?? '').trim().isEmpty) return AppStrings.fieldRequired;
    return null;
  }

  Future<void> _fetchProfilePhoto(
    String token,
    ProfileController profile,
  ) async {
    final info = await UserInfoService.fetchUserInfo(token);
    if (info.username != null && info.username!.isNotEmpty) {
      profile.setName(info.username!);
    }
    if (info.photoUrl != null && info.photoUrl!.isNotEmpty) {
      profile.setAvatarUrl(info.photoUrl);
    } else {
      final photoUrl = await UserInfoService.fetchPhotoUrl(token);
      if (photoUrl != null && photoUrl.isNotEmpty) {
        profile.setAvatarUrl(photoUrl);
      }
    }
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final response = await http
          .post(
            ApiEndpoints.authenticate,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'email': _emailController.text.trim(),
              'password': _passwordController.text,
            }),
          )
          .timeout(_loginTimeout);

      if (!mounted) return;

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data =
            jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;

        final token =
            (data['token'] ?? data['accessToken'] ?? data['access_token'])
                as String?;

        if (token == null || token.isEmpty) {
          debugPrint('Login: токен не знайдено у відповіді');
          _showMessage(AppStrings.loginError, isError: true);
          return;
        }

        await _tokenStorage.save(token);

        if (!mounted) return;

        final profile = ProfileController.instance;
        profile.setToken(token);
        profile.setEmail(_emailController.text.trim());

        unawaited(_fetchProfilePhoto(token, profile));

        final navigator = Navigator.of(context, rootNavigator: true);
        navigator.pushNamedAndRemoveUntil(AppRoutes.home, (route) => false);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (navigator.mounted) {
            showAppMessage(navigator.context, AppStrings.loginSuccess);
          }
        });
      } else {
        debugPrint('Login failed: ${response.statusCode}');
        final isUnauthorized =
            response.statusCode == 401 || response.statusCode == 403;
        _showMessage(
          isUnauthorized
              ? AppStrings.loginErrorCredentials
              : AppStrings.loginError,
          isError: true,
        );
      }
    } catch (e) {
      debugPrint('Login exception: $e');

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
        .font(AppDimens.authLoginTitleScale)
        .clamp(AppDimens.authLoginTitleMin, AppDimens.authLoginTitleMax);
    final fieldPaddingV = (h * AppDimens.authLoginFieldPaddingVFactor).clamp(
      AppDimens.authLoginFieldPaddingVMin,
      AppDimens.authLoginFieldPaddingVMax,
    );
    final fieldGap = (h * AppDimens.authLoginFieldGapFactor).clamp(
      AppDimens.authLoginFieldGapMin,
      AppDimens.authLoginFieldGapMax,
    );
    final sectionGap = (h * AppDimens.authLoginSectionGapFactor).clamp(
      AppDimens.authLoginSectionGapMin,
      AppDimens.authLoginSectionGapMax,
    );
    final buttonHeight = (h * AppDimens.authLoginButtonHeightFactor).clamp(
      AppDimens.authLoginButtonHeightMin,
      AppDimens.authLoginButtonHeightMax,
    );

    return AuthScaffold(
      headerTopFactor: AppDimens.authLoginHeaderTopFactor,
      formTopFactor: AppDimens.authLoginFormTopFactor,
      maxFormTopHeightFactor: AppDimens.authLoginMaxFormTopHeightFactor,
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              AppStrings.loginTitle,
              style: TextStyle(fontSize: titleSize, color: AppColors.text),
            ),
            SizedBox(height: fieldGap),
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textCapitalization: TextCapitalization.none,
              autocorrect: false,
              validator: _validateRequired,
              decoration: InputDecoration(
                hintText: AppStrings.emailaddress,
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
              validator: _validateRequired,
              decoration: InputDecoration(
                hintText: AppStrings.passwordHint,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: AppDimens.fieldPaddingH,
                  vertical: fieldPaddingV,
                ),
              ),
            ),
            SizedBox(height: sectionGap),
            AuthPrimaryButton(
              label: AppStrings.loginButton,
              height: buttonHeight,
              isLoading: _isLoading,
              onPressed: _login,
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
                        AppStrings.loginWithGoogle,
                        style: TextStyle(fontSize: s.font(0.04)),
                      ),
                    ),
                  ),
                ),
              ),
            ],
            SizedBox(height: sectionGap),
            Align(
              alignment: Alignment.centerLeft,
              child: GestureDetector(
                onTap: () async {
                  final registered = await Navigator.pushNamed(
                    context,
                    AppRoutes.register,
                  );
                  if (registered == true && mounted) {
                    _showMessage(AppStrings.registerSuccess);
                  }
                },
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
                              '${AppStrings.noAccountQuestion}\n'
                              '${AppStrings.noAccountTap} ',
                        ),
                        TextSpan(
                          text: AppStrings.noAccountRegister,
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
