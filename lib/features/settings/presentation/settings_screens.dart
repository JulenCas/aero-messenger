import 'package:aero_messenger/app/localization/app_localizations.dart';
import 'package:aero_messenger/core/widgets/aero_widgets.dart';
import 'package:aero_messenger/features/presence/domain/presence_status.dart';
import 'package:aero_messenger/features/settings/presentation/preferences.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart' as ph;

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context),
        prefs = ref.watch(preferencesProvider);
    return Scaffold(
        body: AeroBackground(
            child: ListView(children: [
      Text(l.settings,
          style: Theme.of(context)
              .textTheme
              .displaySmall
              ?.copyWith(color: Colors.blue, fontWeight: FontWeight.bold)),
      const SizedBox(height: 18),
      AeroPanel(
          child: Column(children: [
        const ListTile(
            leading:
                AeroAvatarFrame(status: PresenceStatus.connected, radius: 36),
            title: Text('Demo Usuario',
                style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('● Disponible')),
        AeroSettingsTile(
            icon: Icons.person,
            title: l.profile,
            onTap: () => context.go('/settings/profile')),
        AeroSettingsTile(
            icon: Icons.shield,
            title: l.permissions,
            onTap: () => context.go('/settings/permissions')),
        AeroSettingsTile(
            icon: Icons.brush,
            title: l.theme,
            trailing: SegmentedButton<ThemeMode>(
                segments: [
                  ButtonSegment(value: ThemeMode.light, label: Text(l.light)),
                  ButtonSegment(value: ThemeMode.dark, label: Text(l.dark))
                ],
                selected: {
                  prefs.themeMode == ThemeMode.dark
                      ? ThemeMode.dark
                      : ThemeMode.light
                },
                onSelectionChanged: (v) =>
                    ref.read(preferencesProvider.notifier).theme(v.first))),
        AeroSettingsTile(
            icon: Icons.notifications,
            title: l.notifications,
            trailing: Switch(value: true, onChanged: (_) {})),
        AeroSettingsTile(
            icon: Icons.lock,
            title: l.privacy,
            onTap: () => context.go('/settings/privacy')),
        AeroSettingsTile(
            icon: Icons.language,
            title: l.language,
            onTap: () => context.go('/settings/language'))
      ])),
      const SizedBox(height: 18),
      AeroPanel(
          child: AeroSettingsTile(
              icon: Icons.logout,
              title: l.logout,
              onTap: () => context.go('/login')))
    ])));
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return _FormPage(title: l.profile, children: [
      const Center(
          child: AeroAvatarFrame(status: PresenceStatus.connected, radius: 55)),
      TextFormField(decoration: InputDecoration(labelText: l.displayName)),
      TextFormField(decoration: InputDecoration(labelText: l.username)),
      TextFormField(decoration: InputDecoration(labelText: l.statusMessage)),
      SwitchListTile(
          value: true, onChanged: (_) {}, title: Text(l.allowEmailSearch)),
      AeroPrimaryButton(label: l.save, onPressed: () {})
    ]);
  }
}

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return _FormPage(title: l.privacy, children: [
      SwitchListTile(
          value: true, onChanged: (_) {}, title: Text(l.allowEmailSearch)),
      SwitchListTile(
          value: true, onChanged: (_) {}, title: Text(l.readReceipts)),
      SwitchListTile(value: true, onChanged: (_) {}, title: Text(l.lastSeen)),
      const ListTile(
          leading: Icon(Icons.devices),
          title: Text('Tokens FCM / dispositivos')),
      ListTile(
          textColor: Colors.red,
          leading: const Icon(Icons.delete_forever),
          title: Text(l.logout))
    ]);
  }
}

class PermissionsScreen extends StatefulWidget {
  const PermissionsScreen({super.key});
  @override
  State<PermissionsScreen> createState() => _PermissionsState();
}

class _PermissionsState extends State<PermissionsScreen> {
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return _FormPage(title: l.permissions, children: [
      _permission(l.notifications, ph.Permission.notification),
      _permission(l.camera, ph.Permission.camera),
      _permission(l.photos, ph.Permission.photos),
      _permission(l.microphone, ph.Permission.microphone),
      AeroSecondaryButton(label: l.openSettings, onPressed: ph.openAppSettings)
    ]);
  }

  Widget _permission(String name, ph.Permission permission) =>
      FutureBuilder<ph.PermissionStatus>(
          future: permission.status,
          builder: (context, snapshot) => ListTile(
              title: Text(name),
              subtitle: Text(snapshot.data?.name ?? '—'),
              trailing: FilledButton(
                  onPressed: () async {
                    await permission.request();
                    setState(() {});
                  },
                  child: const Icon(Icons.security))));
}

class LanguageScreen extends ConsumerWidget {
  const LanguageScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context),
        locale = ref.watch(preferencesProvider).locale?.languageCode;
    return _FormPage(title: l.language, children: [
      RadioListTile<String?>(
          value: null,
          groupValue: locale,
          onChanged: (v) => ref.read(preferencesProvider.notifier).language(v),
          title: Text(l.system)),
      RadioListTile<String?>(
          value: 'es',
          groupValue: locale,
          onChanged: (v) => ref.read(preferencesProvider.notifier).language(v),
          title: Text(l.spanish)),
      RadioListTile<String?>(
          value: 'en',
          groupValue: locale,
          onChanged: (v) => ref.read(preferencesProvider.notifier).language(v),
          title: Text(l.english))
    ]);
  }
}

class _FormPage extends StatelessWidget {
  const _FormPage({required this.title, required this.children});
  final String title;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: Text(title)),
      body: AeroBackground(
          child: SingleChildScrollView(
              child: AeroPanel(
                  child: Column(
                      children: children
                          .map((e) => Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: e))
                          .toList())))));
}
