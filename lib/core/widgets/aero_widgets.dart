import 'package:aero_messenger/app/theme/aero_theme.dart';
import 'package:aero_messenger/features/presence/domain/presence_status.dart';
import 'package:flutter/material.dart';

class AeroBackground extends StatelessWidget {
  const AeroBackground({required this.child, super.key});
  final Widget child;
  @override
  Widget build(BuildContext context) => DecoratedBox(
      decoration: const BoxDecoration(gradient: AeroGradients.sky),
      child: SafeArea(
          child: Padding(padding: const EdgeInsets.all(12), child: child)));
}

class AeroPanel extends StatelessWidget {
  const AeroPanel(
      {required this.child,
      this.padding = const EdgeInsets.all(20),
      super.key});
  final Widget child;
  final EdgeInsets padding;
  @override
  Widget build(BuildContext context) => Container(
      padding: padding,
      decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface.withValues(alpha: .91),
          borderRadius: BorderRadius.circular(AeroRadii.large),
          border:
              Border.all(color: Colors.white.withValues(alpha: .8), width: 1.5),
          boxShadow: AeroShadows.soft),
      child: child);
}

class AeroGlassCard extends AeroPanel {
  const AeroGlassCard({required super.child, super.padding, super.key});
}

class AeroPrimaryButton extends StatelessWidget {
  const AeroPrimaryButton(
      {required this.label, required this.onPressed, super.key});
  final String label;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) => SizedBox(
      width: double.infinity,
      child: FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
              padding: const EdgeInsets.all(17),
              backgroundColor: AeroColors.blue,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18))),
          child: Text(label)));
}

class AeroSecondaryButton extends StatelessWidget {
  const AeroSecondaryButton(
      {required this.label, required this.onPressed, super.key});
  final String label;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) => SizedBox(
      width: double.infinity,
      child: OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(padding: const EdgeInsets.all(15)),
          child: Text(label)));
}

class AeroTextField extends StatelessWidget {
  const AeroTextField(
      {required this.controller,
      required this.label,
      this.icon,
      this.obscure = false,
      this.onSubmitted,
      super.key});
  final TextEditingController controller;
  final String label;
  final IconData? icon;
  final bool obscure;
  final ValueChanged<String>? onSubmitted;
  @override
  Widget build(BuildContext context) => TextField(
      controller: controller,
      obscureText: obscure,
      onSubmitted: onSubmitted,
      decoration: InputDecoration(
          labelText: label, prefixIcon: icon == null ? null : Icon(icon)));
}

class AeroStatusDot extends StatelessWidget {
  const AeroStatusDot(this.status, {this.size = 12, super.key});
  final PresenceStatus status;
  final double size;
  @override
  Widget build(BuildContext context) => Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: status.color,
          border: Border.all(color: Colors.white),
          boxShadow: [
            BoxShadow(color: status.color.withValues(alpha: .5), blurRadius: 4)
          ]));
}

class AeroAvatarFrame extends StatelessWidget {
  const AeroAvatarFrame(
      {this.url,
      this.status = PresenceStatus.offline,
      this.radius = 28,
      super.key});
  final String? url;
  final PresenceStatus status;
  final double radius;
  @override
  Widget build(BuildContext context) =>
      Stack(clipBehavior: Clip.none, children: [
        CircleAvatar(
            radius: radius,
            backgroundColor: const Color(0xffdcefff),
            backgroundImage:
                url == null || url!.isEmpty ? null : NetworkImage(url!),
            child: url == null || url!.isEmpty
                ? Icon(Icons.person, size: radius)
                : null),
        Positioned(
            right: -2,
            bottom: -2,
            child: AeroStatusDot(status, size: radius * .42))
      ]);
}

class AeroSearchBar extends StatelessWidget {
  const AeroSearchBar(
      {required this.controller,
      required this.hint,
      this.onChanged,
      super.key});
  final TextEditingController controller;
  final String hint;
  final ValueChanged<String>? onChanged;
  @override
  Widget build(BuildContext context) => SearchBar(
      controller: controller,
      hintText: hint,
      onChanged: onChanged,
      leading: const Icon(Icons.search));
}

class AeroSettingsTile extends StatelessWidget {
  const AeroSettingsTile(
      {required this.icon,
      required this.title,
      this.subtitle,
      this.trailing,
      this.onTap,
      super.key});
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => ListTile(
      onTap: onTap,
      leading: Icon(icon, color: AeroColors.blue),
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle!),
      trailing: trailing ?? const Icon(Icons.chevron_right));
}

class AeroMediaMessage extends StatelessWidget {
  const AeroMediaMessage({required this.child, this.progress, super.key});
  final Widget child;
  final double? progress;
  @override
  Widget build(BuildContext context) =>
      Stack(alignment: Alignment.center, children: [
        ClipRRect(borderRadius: BorderRadius.circular(18), child: child),
        if (progress != null) CircularProgressIndicator(value: progress)
      ]);
}

class AeroAudioMessage extends StatelessWidget {
  const AeroAudioMessage(
      {required this.duration, required this.onPlay, super.key});
  final Duration duration;
  final VoidCallback onPlay;
  @override
  Widget build(BuildContext context) =>
      Row(mainAxisSize: MainAxisSize.min, children: [
        IconButton(onPressed: onPlay, icon: const Icon(Icons.play_arrow)),
        Flexible(child: Slider(value: 0, onChanged: (_) {})),
        Text(
            '${duration.inMinutes}:${(duration.inSeconds % 60).toString().padLeft(2, '0')}')
      ]);
}
