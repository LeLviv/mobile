import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/config/app_config.dart';
import '../../core/constants/app_assets.dart';
import '../../core/constants/app_strings.dart';
import '../../core/network/complaints_service.dart';
import '../../core/storage/token_storage.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';

class ComplaintScreen extends StatefulWidget {
  const ComplaintScreen({super.key});

  @override
  State<ComplaintScreen> createState() => _ComplaintScreenState();
}

class _ComplaintScreenState extends State<ComplaintScreen> {
  final _topicController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _picker = ImagePicker();

  final List<File> _attachments = [];
  String? _location;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _topicController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
      imageQuality: 85,
    );
    if (picked == null || !mounted) return;
    setState(() => _attachments.add(File(picked.path)));
  }

  Future<void> _pickLocation() async {
    final controller = TextEditingController(text: _location ?? '');
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.homeCard,
        title: const Text(
          'Локація',
          style: TextStyle(color: AppColors.homePrimary),
        ),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Вкажіть адресу або місце',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Скасувати'),
          ),
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text('Зберегти'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (result != null && result.isNotEmpty && mounted) {
      setState(() => _location = result);
    }
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;

    final topic = _topicController.text.trim();
    final description = _descriptionController.text.trim();
    if (topic.isEmpty && description.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Будь ласка, опишіть скаргу')),
      );
      return;
    }

    final token = await TokenStorage().read();
    if (!mounted) return;
    if (token == null || token.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Потрібна авторизація')));
      return;
    }

    final parts = <String>[
      if (topic.isNotEmpty) topic,
      if (description.isNotEmpty) description,
      if (_location != null && _location!.isNotEmpty) 'Локація: $_location',
    ];

    setState(() => _isSubmitting = true);
    final result = await ComplaintsService.submitComplaint(
      token: token,
      complain: parts.join('\n'),
      latitude: AppConfig.defaultLatitude,
      longitude: AppConfig.defaultLongitude,
      photo: _attachments.isNotEmpty ? _attachments.first : null,
    );
    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (result.success) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Скаргу надіслано')));
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.error ?? 'Не вдалося надіслати скаргу')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.homeBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(
                    Icons.arrow_back_ios_new,
                    color: AppColors.homePrimary,
                    size: 28,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              const Padding(
                padding: EdgeInsets.only(left: 20, bottom: 6),
                child: Text(
                  AppStrings.complaintTopicLabel,
                  style: TextStyle(color: AppColors.homePrimary, fontSize: 15),
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.homeCard,
                  borderRadius: BorderRadius.circular(AppDimens.fieldRadius),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                child: TextField(
                  controller: _topicController,
                  decoration: const InputDecoration(
                    hintText: AppStrings.complaintHint,
                    hintStyle: TextStyle(color: Colors.black38),
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    isCollapsed: true,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Padding(
                padding: EdgeInsets.only(left: 20, bottom: 6),
                child: Text(
                  AppStrings.complaintDescriptionLabel,
                  style: TextStyle(color: AppColors.homePrimary, fontSize: 15),
                ),
              ),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.homeCard,
                    borderRadius: BorderRadius.circular(AppDimens.fieldRadius),
                  ),
                  padding: const EdgeInsets.fromLTRB(20, 16, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _descriptionController,
                          maxLines: null,
                          expands: true,
                          textAlignVertical: TextAlignVertical.top,
                          decoration: const InputDecoration(
                            hintText: AppStrings.complaintHint,
                            hintStyle: TextStyle(color: Colors.black38),
                            filled: false,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            isCollapsed: true,
                          ),
                        ),
                      ),
                      if (_attachments.isNotEmpty || _location != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              if (_location != null)
                                Chip(
                                  label: Text(
                                    _location!,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  onDeleted: () =>
                                      setState(() => _location = null),
                                ),
                              for (var i = 0; i < _attachments.length; i++)
                                Chip(
                                  label: Text(
                                    _attachments[i].path.split('/').last,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  onDeleted: () =>
                                      setState(() => _attachments.removeAt(i)),
                                ),
                            ],
                          ),
                        ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          IconButton(
                            onPressed: _pickPhoto,
                            icon: SvgPicture.asset(
                              AppAssets.complaintPhoto,
                              width: 24,
                              height: 24,
                            ),
                          ),
                          IconButton(
                            onPressed: _pickLocation,
                            icon: SvgPicture.asset(
                              AppAssets.complaintLocation,
                              width: 24,
                              height: 24,
                              colorFilter: _location != null
                                  ? const ColorFilter.mode(
                                      AppColors.homePrimary,
                                      BlendMode.srcIn,
                                    )
                                  : null,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(
                    AppDimens.fieldRadiusPill,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.homeShadow,
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Material(
                  color: AppColors.homePrimary,
                  borderRadius: BorderRadius.circular(
                    AppDimens.fieldRadiusPill,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: _isSubmitting ? null : _submit,
                    borderRadius: BorderRadius.circular(
                      AppDimens.fieldRadiusPill,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: _isSubmitting
                          ? const Center(
                              child: SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.homeOnPrimary,
                                ),
                              ),
                            )
                          : const Text(
                              AppStrings.complaintSubmitButton,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.homeOnPrimary,
                                fontSize: 18,
                                fontWeight: FontWeight.w500,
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
