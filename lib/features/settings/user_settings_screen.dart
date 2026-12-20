import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/services.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:mobile/features/air_raid/air_raid_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/app_strings.dart';
import '../../core/constants/feature_flags.dart';
import '../../core/localization/locale_controller.dart';
import '../../core/profile/profile_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_scale.dart';
import '../../core/widgets/edit_sheets.dart';
import '../../core/widgets/app_message.dart';
import '../../core/widgets/language_pill_button.dart';
import '../../core/network/user_info_service.dart';
import '../../core/widgets/profile_avatar.dart';
import '../../core/constants/app_routes.dart';
import '../../core/storage/token_storage.dart';

class UserSettingsScreen extends StatefulWidget {
  const UserSettingsScreen({super.key});

  @override
  State<UserSettingsScreen> createState() => _UserSettingsScreenState();
}

class _UserSettingsScreenState extends State<UserSettingsScreen> {
  final _picker = ImagePicker();
  final _profile = ProfileController.instance;
  final _airRaidService = AirRaidNotificationService.instance;

  bool _airAlert = false;
  bool _isLoadingAirAlert = true;
  bool _isUpdatingAirAlert = false;
  bool _sirenSound = false;
  bool _isLoadingSiren = true;
  bool _isUpdatingSiren = false;
  bool _outages = true;
  bool _skipSplash = false;

  static final _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  @override
  void initState() {
    super.initState();
    _loadNotificationSettings();
  }

  Future<void> _loadNotificationSettings() async {
    try {
      final enabled = await _airRaidService.isAirAlertEnabled();
      final sirenEnabled = await _airRaidService.isSirenEnabled();
      final prefs = await SharedPreferences.getInstance();
      final skipSplash = prefs.getBool('skip_splash_screen') ?? false;
      if (!mounted) return;
      setState(() {
        _airAlert = enabled;
        _sirenSound = sirenEnabled;
        _skipSplash = skipSplash;
        _isLoadingAirAlert = false;
        _isLoadingSiren = false;
      });
    } catch (e) {
      debugPrint('Failed to load air alert setting: $e');
      if (!mounted) return;
      setState(() {
        _isLoadingAirAlert = false;
        _isLoadingSiren = false;
      });
    }
  }

  Future<void> _toggleAirAlert(bool value) async {
    if (_isLoadingAirAlert || _isUpdatingAirAlert) return;

    final previous = _airAlert;
    setState(() {
      _airAlert = value;
      _isUpdatingAirAlert = true;
    });

    try {
      // Requests OS permission if value == true; returns false if denied
      final actualState = await _airRaidService.setAirAlertEnabled(value);
      if (!mounted) return;
      setState(() => _airAlert = actualState);
    } catch (e) {
      debugPrint('Failed to update air alert subscription: $e');
      if (!mounted) return;
      setState(() => _airAlert = previous);
    } finally {
      if (mounted) {
        setState(() => _isUpdatingAirAlert = false);
      }
    }
  }

  Future<void> _toggleSkipSplash(bool value) async {
    setState(() => _skipSplash = value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('skip_splash_screen', value);
  }

  Future<void> _toggleSirenSound(bool value) async {
    if (_isLoadingSiren || _isUpdatingSiren) return;

    final previous = _sirenSound;
    setState(() {
      _sirenSound = value;
      _isUpdatingSiren = true;
    });

    try {
      await _airRaidService.setSirenEnabled(value);
    } catch (e) {
      debugPrint('Failed to update siren sound setting: $e');
      if (!mounted) return;
      setState(() => _sirenSound = previous);
    } finally {
      if (mounted) {
        setState(() => _isUpdatingSiren = false);
      }
    }
  }

  Future<void> _pickAvatar() async {
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        imageQuality: 85,
      );

      if (picked == null) return;
      final file = File(picked.path);
      _profile.setAvatar(file);

      final token = _profile.token;
      if (token != null && token.isNotEmpty) {
        final photoUrl = await UserInfoService.uploadPhoto(token, file);
        if (photoUrl != null && photoUrl.isNotEmpty) {
          _profile.setAvatarUrl(photoUrl);
        } else {
          _showAvatarError();
        }
      }
    } on PlatformException catch (e) {
      debugPrint('Pick avatar failed: ${e.code} ${e.message}');
      _showAvatarError();
    } catch (e) {
      debugPrint('Pick avatar exception: $e');
      _showAvatarError();
    }
  }

  void _showAvatarError() {
    if (!mounted) return;
    showAppMessage(
      context,
      AppStrings.avatarPickError,
      variant: AppMessageVariant.errorThreePaws,
    );
  }

  Future<void> _editName() async {
    final result = await showEditSheet(
      context,
      title: AppStrings.settingsEditName,
      initial: _profile.name,
      validator: (v) =>
          (v ?? '').trim().length < 2 ? AppStrings.usernameTooShort : null,
    );

    if (result != null) _profile.setName(result);
  }

  Future<void> _editPhone() async {
    final phoneMask = MaskTextInputFormatter(
      mask: '+380 (##) ###-##-##',
      filter: {"#": RegExp(r'[0-9]')},
      initialText: _profile.phone,
    );

    final result = await showEditSheet(
      context,
      title: AppStrings.settingsPhone,
      initial: phoneMask.getMaskedText(),
      keyboard: TextInputType.phone,
      inputFormatters: [phoneMask],
      validator: (v) {
        final unmasked = phoneMask.getUnmaskedText();
        if (unmasked.isEmpty) return null;
        if (unmasked.length != 9) {
          return LocaleController.instance.isEnglish
              ? 'Enter the full phone number'
              : 'Введіть номер повністю';
        }
        return null;
      },
    );

    if (result != null) {
      final unmasked = phoneMask.getUnmaskedText();

      _profile.setPhone(unmasked.isEmpty ? '' : result.trim());
    }
  }

  Future<void> _editEmail() async {
    final result = await showEditSheet(
      context,
      title: AppStrings.settingsEmail,
      initial: _profile.email,
      keyboard: TextInputType.emailAddress,
      validator: (v) => _emailRegex.hasMatch((v ?? '').trim())
          ? null
          : AppStrings.emailInvalid,
    );

    if (result != null) _profile.setEmail(result);
  }

  Future<void> _clearSessionAndNavigateToLogin() async {
    try {
      await AirRaidNotificationService.instance.resetOnLogout();
    } catch (e) {
      debugPrint('Error resetting notifications on logout: $e');
    }
    await TokenStorage().clearAll();
    await _profile.clear();

    if (!mounted) return;

    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.login,
      (route) => false,
    );
  }

  Future<void> _logout() async {
    final ok = await showConfirmDialog(
      context,
      title: AppStrings.settingsLogoutConfirm,
    );

    if (!ok || !mounted) return;
    await _clearSessionAndNavigateToLogin();
  }

  Future<void> _deleteAccount() async {
    final ok = await showConfirmDialog(
      context,
      title: AppStrings.settingsDeleteConfirmTitle,
      text: AppStrings.settingsDeleteConfirmText,
    );

    if (!ok || !mounted) return;
    await _openExternalUrl(
      AppStrings.deleteAccountUrl,
      AppStrings.deleteAccountOpenError,
    );
  }

  Future<void> _editGroup() async {
    final result = await showGroupSheet(context, _profile.outageGroups);
    if (result != null) {
      _profile.setOutageGroups(result);
    }
  }

  Future<void> _openPrivacyPolicy() async {
    await _openExternalUrl(
      AppStrings.privacyPolicyUrl,
      AppStrings.privacyPolicyOpenError,
    );
  }

  Future<void> _openExternalUrl(String url, String errorMessage) async {
    final uri = Uri.parse(url);
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && mounted) {
        showAppMessage(
          context,
          errorMessage,
          variant: AppMessageVariant.errorThreePaws,
        );
      }
    } catch (e) {
      debugPrint('Failed to launch $url: $e');
      if (mounted) {
        showAppMessage(
          context,
          errorMessage,
          variant: AppMessageVariant.errorThreePaws,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LocaleController.instance,
      builder: (context, _) {
        final s = AppScale(context);
        final avatarSize = s.w(0.46);

        return Scaffold(
          backgroundColor: AppColors.fieldSolid,
          appBar: AppBar(
            backgroundColor: AppColors.fieldSolid,
            elevation: 0,
            scrolledUnderElevation: 0,
            leading: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(
                Icons.arrow_back_ios_new,
                color: AppColors.loginAccent,
              ),
            ),
          ),
          body: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: s.w(0.07)),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: ListenableBuilder(
                    listenable: _profile,
                    builder: (context, _) {
                      return Column(
                        children: [
                          SizedBox(
                            width: avatarSize,
                            height: avatarSize,
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                ProfileAvatar(
                                  size: avatarSize,
                                  avatar: _profile.avatar,
                                  avatarUrl: _profile.avatarUrl,
                                  shadow: true,
                                ),
                                Positioned(
                                  right: 0,
                                  bottom: 0,
                                  child: GestureDetector(
                                    onTap: _pickAvatar,
                                    child: Container(
                                      width: avatarSize * 0.26,
                                      height: avatarSize * 0.26,
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: AppColors.loginAccent,
                                        ),
                                      ),
                                      child: Icon(
                                        Icons.photo_camera_outlined,
                                        size: avatarSize * 0.13,
                                        color: AppColors.loginAccent,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: s.w(0.03)),
                          GestureDetector(
                            onTap: _editName,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Flexible(
                                  child: Text(
                                    _profile.name.isEmpty
                                        ? AppStrings.settingsDefaultName
                                        : _profile.name,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: s.font(0.075),
                                      color: AppColors.loginAccent,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Icon(
                                  Icons.edit_outlined,
                                  size: 20,
                                  color: AppColors.loginAccent,
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: s.w(0.06)),
                          _Card(
                            child: Column(
                              children: [
                                if (FeatureFlags.showPhone)
                                  _InfoRow(
                                    label: AppStrings.settingsPhone,
                                    value: _profile.phone.isEmpty
                                        ? AppStrings.settingsAddPhone
                                        : _profile.phone,
                                    muted: _profile.phone.isEmpty,
                                    fontScale: s,
                                    onTap: _editPhone,
                                  ),
                                _InfoRow(
                                  label: AppStrings.settingsEmail,
                                  value: _profile.email.isEmpty
                                      ? AppStrings.settingsAddEmail
                                      : _profile.email,
                                  muted: _profile.email.isEmpty,
                                  fontScale: s,
                                  onTap: _editEmail,
                                ),
                                _InfoRow(
                                  label: AppStrings.settingsOutageGroup,
                                  value: _profile.outageGroups.isEmpty
                                      ? AppStrings.settingsChooseGroup
                                      : _profile.outageGroups.join(', '),
                                  muted: _profile.outageGroups.isEmpty,
                                  fontScale: s,
                                  onTap: _editGroup,
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: s.w(0.07)),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              AppStrings.settingsNotifications,
                              style: TextStyle(
                                fontSize: s.font(0.065),
                                color: AppColors.loginAccent,
                              ),
                            ),
                          ),
                          SizedBox(height: s.w(0.025)),
                          _Card(
                            child: Column(
                              children: [
                                _SwitchRow(
                                  label: AppStrings.settingsAirAlert,
                                  value: _airAlert,
                                  fontScale: s,
                                  onChanged:
                                      (_isLoadingAirAlert ||
                                          _isUpdatingAirAlert)
                                      ? null
                                      : _toggleAirAlert,
                                ),
                                _SwitchRow(
                                  label: AppStrings.settingsSiren,
                                  value: _sirenSound,
                                  fontScale: s,
                                  onChanged:
                                      (_isLoadingSiren || _isUpdatingSiren)
                                      ? null
                                      : _toggleSirenSound,
                                ),
                                _SwitchRow(
                                  label: AppStrings.settingsOutages,
                                  value: _outages,
                                  fontScale: s,
                                  onChanged: (v) =>
                                      setState(() => _outages = v),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: s.w(0.07)),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              AppStrings.settingsAppSettings,
                              style: TextStyle(
                                fontSize: s.font(0.065),
                                color: AppColors.loginAccent,
                              ),
                            ),
                          ),
                          SizedBox(height: s.w(0.025)),
                          _Card(
                            child: Column(
                              children: [
                                _SwitchRow(
                                  label: AppStrings.settingsDisableSplash,
                                  value: _skipSplash,
                                  fontScale: s,
                                  onChanged: _toggleSkipSplash,
                                ),
                                Padding(
                                  padding: EdgeInsets.symmetric(
                                    vertical: s.font(0.018),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          AppStrings.settingsLanguage,
                                          style: TextStyle(
                                            color: AppColors.loginAccent,
                                            fontSize: s.font(0.046),
                                          ),
                                        ),
                                      ),
                                      LanguagePillButton(
                                        width: s.w(0.15),
                                        height: s.w(0.08),
                                        fontSize: s.font(0.042),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: s.w(0.05)),
                          _Card(
                            child: _LinkRow(
                              label: AppStrings.settingsPrivacyPolicy,
                              fontScale: s,
                              onTap: _openPrivacyPolicy,
                            ),
                          ),
                          SizedBox(height: s.w(0.07)),
                          SizedBox(
                            width: double.infinity,
                            height: s.w(0.13),
                            child: OutlinedButton(
                              onPressed: _logout,
                              style: OutlinedButton.styleFrom(
                                backgroundColor: AppColors.fieldSolid,
                                foregroundColor: AppColors.loginAccent,
                                shape: const StadiumBorder(),
                                side: const BorderSide(
                                  color: AppColors.loginAccent,
                                  width: 2,
                                ),
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  AppStrings.settingsLogout,
                                  style: TextStyle(fontSize: s.font(0.055)),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: s.w(0.03)),
                          SizedBox(
                            width: double.infinity,
                            height: s.w(0.13),
                            child: ElevatedButton(
                              onPressed: _deleteAccount,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.loginAccent,
                                foregroundColor: Colors.white,
                                shape: const StadiumBorder(),
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  AppStrings.settingsDeleteAccount,
                                  style: TextStyle(fontSize: s.font(0.055)),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: s.w(0.08)),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.homeCard,
        borderRadius: BorderRadius.circular(28),
      ),
      child: child,
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    required this.fontScale,
    required this.onTap,
    this.muted = false,
  });

  final String label;
  final String value;
  final AppScale fontScale;
  final VoidCallback onTap;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: fontScale.font(0.035),
                      color: Colors.black,
                    ),
                  ),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: fontScale.font(0.055),
                      color: muted
                          ? AppColors.loginAccent.withValues(alpha: 0.5)
                          : AppColors.loginAccent,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.black),
          ],
        ),
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.label,
    required this.value,
    required this.fontScale,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final AppScale fontScale;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: fontScale.font(0.055),
                color: AppColors.loginAccent,
              ),
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: Colors.white,
            activeTrackColor: AppColors.loginAccent,
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: AppColors.fieldSolid,
            trackOutlineColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.disabled)) {
                return AppColors.loginAccent.withValues(alpha: 0.4);
              }
              return AppColors.loginAccent;
            }),
          ),
        ],
      ),
    );
  }
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({
    required this.label,
    required this.fontScale,
    required this.onTap,
  });

  final String label;
  final AppScale fontScale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: fontScale.font(0.055),
                  color: AppColors.loginAccent,
                ),
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.black),
          ],
        ),
      ),
    );
  }
}
