import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../widgets/app_message.dart';

import '../../features/splash/splash_screen.dart';
import '../config/app_config.dart';
import '../constants/app_routes.dart';
import '../constants/feature_flags.dart';
import '../storage/token_storage.dart';
import 'dev_logger.dart';
import 'dev_route_observer.dart';
import 'dev_tools_service.dart';

Future<void> showDevMenu(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => const _DevMenuSheet(),
  );
}

class _DevMenuSheet extends StatefulWidget {
  const _DevMenuSheet();

  @override
  State<_DevMenuSheet> createState() => _DevMenuSheetState();
}

class _DevMenuSheetState extends State<_DevMenuSheet> {
  final _service = DevToolsService.instance;
  late final TextEditingController _urlController;
  late final TextEditingController _presetNameController;
  late final TextEditingController _topicController;
  late final TextEditingController _logSearchController;
  String? _urlError;

  String? _fcmToken;
  bool _loadingFcm = false;

  String? _authToken;
  bool _loadingAuth = false;

  List<String> _topics = <String>[];
  DevLogLevel? _logFilter;
  String _logSearchQuery = '';

  @override
  void initState() {
    super.initState();
    _urlController = TextEditingController(text: AppConfig.apiBaseUrl);
    _presetNameController = TextEditingController();
    _topicController = TextEditingController();
    _logSearchController = TextEditingController();
    _loadTokensAndTopics();
  }

  @override
  void dispose() {
    _urlController.dispose();
    _presetNameController.dispose();
    _topicController.dispose();
    _logSearchController.dispose();
    super.dispose();
  }

  Future<void> _loadTokensAndTopics() async {
    setState(() {
      _loadingFcm = true;
      _loadingAuth = true;
    });

    final fcm = await _service.getFcmToken();
    final auth = await _service.readCurrentAuthToken();
    final topics = await _service.getTrackedTopics();
    if (!mounted) return;

    setState(() {
      _fcmToken = fcm;
      _authToken = auth;
      _topics = topics;
      _loadingFcm = false;
      _loadingAuth = false;
    });
  }

  void _showSnack(String message) {
    if (!mounted) return;
    showAppMessage(
      context,
      message,
      duration: const Duration(seconds: 2),
    );
  }

  Future<void> _copyToClipboard(String label, String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    _showSnack('$label скопійовано');
  }

  void _onPresetSelected(DevUrlPreset preset) {
    setState(() {
      _urlError = null;
      _urlController.text = preset.url;
    });
  }

  Future<void> _saveCurrentAsPreset() async {
    final raw = _urlController.text;
    final error = _service.validateUrl(raw);
    if (error != null) {
      setState(() => _urlError = error);
      return;
    }

    setState(() => _urlError = null);
    await _service.saveCustomPreset(name: _presetNameController.text, url: raw);
    _presetNameController.clear();
    if (!mounted) return;
    setState(() {});
    _showSnack('Варіант URL збережено');
  }

  Future<void> _applyUrl() async {
    final raw = _urlController.text;
    final error = _service.validateUrl(raw);
    if (error != null) {
      setState(() => _urlError = error);
      return;
    }

    setState(() => _urlError = null);
    await _service.applyBaseUrl(raw);
    if (!mounted) return;
    await _reloadAfterUrlChange();
  }

  Future<void> _resetUrl() async {
    await _service.resetBaseUrl();
    if (!mounted) return;
    await _reloadAfterUrlChange();
  }

  Future<void> _reloadAfterUrlChange() async {
    final previousRoute = DevRouteObserver.instance.lastRouteName;
    final targetRoute = await SplashScreen.resolveInitialRoute();
    if (!mounted) return;

    final navigator = Navigator.of(context);
    navigator.pop();
    navigator.pushNamedAndRemoveUntil(targetRoute, (_) => false);

    if (targetRoute == AppRoutes.home &&
        previousRoute != null &&
        previousRoute != AppRoutes.home &&
        previousRoute != AppRoutes.splash &&
        previousRoute != AppRoutes.login &&
        previousRoute != AppRoutes.register) {
      navigator.pushNamed(previousRoute);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: FractionallySizedBox(
        heightFactor: 0.9,
        child: DefaultTabController(
          length: 6,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Row(
                  children: [
                    const Icon(Icons.bug_report_outlined),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Dev Tools',
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                    Chip(
                      label: Text(
                        'DEV',
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
              ),
              const TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                tabs: [
                  Tab(icon: Icon(Icons.dns_outlined), text: 'API / Env'),
                  Tab(icon: Icon(Icons.flag_outlined), text: 'Flags'),
                  Tab(icon: Icon(Icons.article_outlined), text: 'Логи / HTTP'),
                  Tab(icon: Icon(Icons.info_outline), text: 'Інфо'),
                  Tab(
                    icon: Icon(Icons.notifications_outlined),
                    text: 'Токени / Push',
                  ),
                  Tab(
                    icon: Icon(Icons.cleaning_services_outlined),
                    text: 'Кеш',
                  ),
                ],
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    _buildEnvironmentTab(theme),
                    _buildFeatureFlagsTab(theme),
                    _buildLogsTab(theme),
                    _buildDeviceInfoTab(theme),
                    _buildTokensAndPushTab(theme),
                    _buildCacheTab(theme),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEnvironmentTab(ThemeData theme) {
    final currentText = _urlController.text.trim().replaceAll(
      RegExp(r'/+$'),
      '',
    );
    final envPresets = _service.envPresets;
    final savedPresets = _service.savedPresets;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Поточний активний Base URL', style: theme.textTheme.labelLarge),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(8),
          ),
          child: SelectableText(
            AppConfig.apiBaseUrl,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
          ),
        ),
        if (envPresets.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text('Варіанти з .env', style: theme.textTheme.labelLarge),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: envPresets.map((preset) {
              return ChoiceChip(
                label: Text(preset.name),
                selected: currentText == preset.url,
                onSelected: (_) => _onPresetSelected(preset),
              );
            }).toList(),
          ),
        ],
        if (savedPresets.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text('Збережені варіанти', style: theme.textTheme.labelLarge),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: savedPresets.map((preset) {
              return InputChip(
                label: Text(preset.name),
                selected: currentText == preset.url,
                onPressed: () => _onPresetSelected(preset),
                onDeleted: () async {
                  await _service.removeCustomPreset(preset);
                  if (mounted) setState(() {});
                },
              );
            }).toList(),
          ),
        ],
        const SizedBox(height: 16),
        TextField(
          controller: _urlController,
          decoration: InputDecoration(
            labelText: 'Base URL',
            hintText: 'https://api.example.com/api/v1',
            errorText: _urlError,
            border: const OutlineInputBorder(),
          ),
          keyboardType: TextInputType.url,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _presetNameController,
                decoration: const InputDecoration(
                  labelText: 'Назва для збереження (опційно)',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
            ),
            const SizedBox(width: 8),
            OutlinedButton.icon(
              onPressed: _saveCurrentAsPreset,
              icon: const Icon(Icons.bookmark_add_outlined, size: 18),
              label: const Text('Зберегти'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: _applyUrl,
                icon: const Icon(Icons.check),
                label: const Text('Застосувати'),
              ),
            ),
            const SizedBox(width: 8),
            OutlinedButton(onPressed: _resetUrl, child: const Text('Скинути')),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          'У .env можна задати наперед визначені варіанти через '
          'DEV_API_URL_PRESETS=Staging=https://.../api/v1,Local=http://10.0.2.2:8080/api/v1',
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }

  Widget _buildFeatureFlagsTab(ThemeData theme) {
    return ValueListenableBuilder<int>(
      valueListenable: _service.flagsVersion,
      builder: (context, _, _) {
        final values = FeatureFlags.allValues;
        final defaults = FeatureFlags.defaultValues;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Runtime Feature Flags',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                TextButton.icon(
                  onPressed: () async {
                    await _service.resetFeatureFlags();
                    _showSnack('FeatureFlags скинуто до дефолтних');
                  },
                  icon: const Icon(Icons.restore, size: 18),
                  label: const Text('Скинути'),
                ),
              ],
            ),
            Text(
              'Зміни зберігаються локально. Для оновлення вже побудованих екранів перейдіть на інший екран або перезапустіть навігацію.',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            ...values.entries.map((entry) {
              final defaultVal = defaults[entry.key] ?? false;
              final isOverridden = entry.value != defaultVal;
              return SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(entry.key),
                subtitle: Text(
                  isOverridden
                      ? 'Перевизначено (дефолт: $defaultVal)'
                      : 'Дефолт: $defaultVal',
                ),
                value: entry.value,
                onChanged: (val) => _service.setFeatureFlag(entry.key, val),
              );
            }),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context)
                    .pushNamedAndRemoveUntil(AppRoutes.home, (_) => false);
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Перевідкрити Home з новими прапорцями'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTokensAndPushTab(ThemeData theme) {
    final authToken = _authToken;
    final hasAuth = authToken != null && authToken.isNotEmpty;
    final isExpired = hasAuth && TokenStorage.isJwtExpired(authToken);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Швидкі дії для сповіщень', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        FilledButton.icon(
          onPressed: () async {
            try {
              await _service.sendTestNotification();
              _showSnack('Тестове сповіщення надіслано');
            } catch (e) {
              _showSnack('Помилка сповіщення: $e');
            }
          },
          icon: const Icon(Icons.notifications_active_outlined),
          label: const Text('Надіслати тестове локальне сповіщення'),
        ),
        const SizedBox(height: 16),
        Text('FCM топіки', style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _topicController,
                decoration: const InputDecoration(
                  labelText: 'Назва топіку (напр. air_raid)',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton.tonal(
              onPressed: () async {
                final topic = _topicController.text.trim();
                if (topic.isEmpty) return;
                await _service.subscribeTopic(topic);
                _topicController.clear();
                await _loadTokensAndTopics();
                _showSnack('Підписано на "$topic"');
              },
              child: const Text('Підписатись'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (_topics.isNotEmpty)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _topics.map((topic) {
              return InputChip(
                label: Text(topic),
                avatar: const Icon(Icons.sync, size: 16),
                onPressed: () async {
                  await _service.subscribeTopic(topic);
                  _showSnack('Перепідписано на "$topic"');
                },
                onDeleted: () async {
                  await _service.unsubscribeTopic(topic);
                  await _loadTokensAndTopics();
                  _showSnack('Відписано від "$topic"');
                },
              );
            }).toList(),
          ),
        const Divider(height: 28),
        Row(
          children: [
            Expanded(
              child: Text('FCM Token', style: theme.textTheme.titleMedium),
            ),
            IconButton(
              onPressed: _loadingFcm ? null : _loadTokensAndTopics,
              icon: const Icon(Icons.refresh),
              tooltip: 'Оновити',
            ),
            IconButton(
              onPressed: _fcmToken == null
                  ? null
                  : () => _copyToClipboard('FCM токен', _fcmToken!),
              icon: const Icon(Icons.copy),
              tooltip: 'Копіювати',
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(8),
          ),
          child: _loadingFcm
              ? const Center(child: CircularProgressIndicator())
              : SelectableText(
                  _fcmToken ??
                      'Недоступно (не Android або Firebase не ініціалізовано)',
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: Text(
                'Auth JWT (${!hasAuth
                    ? 'відсутній'
                    : isExpired
                    ? 'прострочений'
                    : 'активний'})',
                style: theme.textTheme.titleMedium,
              ),
            ),
            IconButton(
              onPressed: !hasAuth
                  ? null
                  : () => _copyToClipboard('JWT токен', authToken),
              icon: const Icon(Icons.copy),
              tooltip: 'Копіювати',
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(8),
          ),
          child: _loadingAuth
              ? const Center(child: CircularProgressIndicator())
              : SelectableText(
                  hasAuth
                      ? authToken
                      : 'Не авторизовано для поточного Base URL',
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                  maxLines: 6,
                ),
        ),
      ],
    );
  }

  Widget _buildCacheTab(ThemeData theme) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ListTile(
          leading: const Icon(Icons.key_off_outlined),
          title: const Text('Очистити Auth-токени'),
          subtitle: const Text('Видаляє всі JWT з FlutterSecureStorage'),
          onTap: () async {
            await _service.clearAuthTokens();
            await _loadTokensAndTopics();
            _showSnack('Auth-токени очищено');
          },
        ),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.storage_outlined),
          title: const Text('Очистити SharedPreferences'),
          subtitle: const Text('Зберігає поточний dev Base URL override'),
          onTap: () async {
            await _service.clearSharedPreferences(keepDevOverride: true);
            _showSnack('SharedPreferences очищено');
          },
        ),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.image_not_supported_outlined),
          title: const Text('Очистити кеш зображень'),
          subtitle: const Text('Скидає Flutter ImageCache у памʼяті'),
          onTap: () {
            _service.clearImageCache();
            _showSnack('Кеш зображень очищено');
          },
        ),
        const Divider(),
        const SizedBox(height: 12),
        FilledButton.tonalIcon(
          onPressed: () async {
            await _service.clearAllCache(keepDevOverride: true);
            if (!mounted) return;
            Navigator.of(context).pop();
            Navigator.of(context)
                .pushNamedAndRemoveUntil(AppRoutes.splash, (_) => false);
          },
          icon: const Icon(Icons.delete_forever_outlined),
          label: const Text('Очистити все та перейти на Splash'),
        ),
      ],
    );
  }

  Widget _buildLogsTab(ThemeData theme) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
          child: TextField(
            controller: _logSearchController,
            decoration: InputDecoration(
              hintText: 'Пошук по логах...',
              prefixIcon: const Icon(Icons.search, size: 20),
              suffixIcon: _logSearchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 18),
                      onPressed: () {
                        _logSearchController.clear();
                        setState(() => _logSearchQuery = '');
                      },
                    )
                  : null,
              border: const OutlineInputBorder(),
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
            ),
            onChanged: (value) =>
                setState(() => _logSearchQuery = value.trim().toLowerCase()),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
          child: Row(
            children: [
              ChoiceChip(
                label: const Text('Всі'),
                selected: _logFilter == null,
                onSelected: (_) => setState(() => _logFilter = null),
              ),
              const SizedBox(width: 6),
              ChoiceChip(
                label: const Text('HTTP'),
                selected: _logFilter == DevLogLevel.network,
                onSelected: (_) =>
                    setState(() => _logFilter = DevLogLevel.network),
              ),
              const SizedBox(width: 6),
              ChoiceChip(
                label: const Text('Error'),
                selected: _logFilter == DevLogLevel.error,
                onSelected: (_) =>
                    setState(() => _logFilter = DevLogLevel.error),
              ),
              const Spacer(),
              IconButton(
                onPressed: () =>
                    _copyToClipboard('Логи', DevLogger.instance.exportAll()),
                icon: const Icon(Icons.copy),
                tooltip: 'Копіювати всі логи',
              ),
              IconButton(
                onPressed: DevLogger.instance.clear,
                icon: const Icon(Icons.delete_outline),
                tooltip: 'Очистити логи',
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: ValueListenableBuilder<int>(
            valueListenable: DevLogger.instance.version,
            builder: (context, _, _) {
              final all = DevLogger.instance.entries.reversed;
              final filtered = all.where((e) {
                if (_logFilter != null && e.level != _logFilter) return false;
                if (_logSearchQuery.isNotEmpty) {
                  final haystack = e.toFormattedString().toLowerCase();
                  if (!haystack.contains(_logSearchQuery)) return false;
                }
                return true;
              }).toList();

              if (filtered.isEmpty) {
                return const Center(child: Text('Логів немає'));
              }

              return ListView.separated(
                padding: const EdgeInsets.all(12),
                itemCount: filtered.length,
                separatorBuilder: (_, _) => const Divider(height: 8),
                itemBuilder: (context, index) {
                  final entry = filtered[index];
                  final color = switch (entry.level) {
                    DevLogLevel.error => theme.colorScheme.error,
                    DevLogLevel.warning => Colors.orange,
                    DevLogLevel.network => theme.colorScheme.primary,
                    DevLogLevel.info => theme.colorScheme.onSurface,
                  };
                  final hasDetails =
                      entry.details != null && entry.details!.isNotEmpty;

                  if (hasDetails) {
                    return ExpansionTile(
                      tilePadding: EdgeInsets.zero,
                      childrenPadding: const EdgeInsets.only(bottom: 8),
                      title: Text(
                        '[${entry.formattedTime}][${entry.level.name.toUpperCase()}] ${entry.message}',
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 12,
                          color: color,
                        ),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.copy, size: 16),
                        onPressed: () => _copyToClipboard(
                          'Запис логу',
                          entry.toFormattedString(),
                        ),
                      ),
                      children: [
                        SelectableText(
                          entry.details!,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 11,
                          ),
                        ),
                      ],
                    );
                  }

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: SelectableText(
                          entry.toFormattedString(),
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 12,
                            color: color,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.copy, size: 16),
                        visualDensity: VisualDensity.compact,
                        onPressed: () => _copyToClipboard(
                          'Запис логу',
                          entry.toFormattedString(),
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDeviceInfoTab(ThemeData theme) {
    final mq = MediaQuery.of(context);
    final buildMode = kReleaseMode
        ? 'release'
        : kProfileMode
        ? 'profile'
        : 'debug';
    const appVersion = String.fromEnvironment(
      'APP_VERSION',
      defaultValue: '0.1.0+1',
    );

    final rows = <MapEntry<String, String>>[
      MapEntry('Flavor', appFlavor ?? 'dev'),
      MapEntry('Build mode', buildMode),
      const MapEntry('App version', appVersion),
      MapEntry('Active API_BASE_URL', AppConfig.apiBaseUrl),
      const MapEntry('Default API_BASE_URL', AppConfig.defaultApiBaseUrl),
      MapEntry('Platform', kIsWeb ? 'web' : defaultTargetPlatform.name),
      MapEntry(
        'Screen size (dp)',
        '${mq.size.width.toStringAsFixed(1)} × ${mq.size.height.toStringAsFixed(1)}',
      ),
      MapEntry(
        'Physical size (px)',
        '${(mq.size.width * mq.devicePixelRatio).round()} × ${(mq.size.height * mq.devicePixelRatio).round()}',
      ),
      MapEntry('Device pixel ratio', mq.devicePixelRatio.toStringAsFixed(2)),
      MapEntry('Text scale', mq.textScaler.scale(1.0).toStringAsFixed(2)),
      MapEntry('Platform brightness', mq.platformBrightness.name),
    ];

    final exportText = rows.map((e) => '${e.key}: ${e.value}').join('\n');

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Інфо про збірку та пристрій',
                style: theme.textTheme.titleMedium,
              ),
            ),
            IconButton(
              onPressed: () =>
                  _copyToClipboard('Інфо про пристрій', exportText),
              icon: const Icon(Icons.copy),
              tooltip: 'Копіювати все',
            ),
          ],
        ),
        const SizedBox(height: 8),
        ...rows.map(
          (row) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 150,
                  child: Text(
                    row.key,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Expanded(
                  child: SelectableText(
                    row.value,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
