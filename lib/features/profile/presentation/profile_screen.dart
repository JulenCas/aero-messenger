import 'dart:io';

import 'package:aero_messenger/app/localization/app_localizations.dart';
import 'package:aero_messenger/core/widgets/aero_widgets.dart';
import 'package:aero_messenger/features/messaging/data/media_storage_providers.dart';
import 'package:aero_messenger/features/messaging/domain/media_exceptions.dart';
import 'package:aero_messenger/features/presence/domain/presence_status.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  double? _uploadProgress;
  bool _saving = false;

  Future<void> _pickAndUploadAvatar() async {
    final user = FirebaseAuth.instance.currentUser;
    final storage = ref.read(mediaStorageRepositoryProvider);
    if (user == null || storage == null || _saving) return;
    final selected = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1600,
      maxHeight: 1600,
    );
    if (selected == null || !mounted) return;
    final mimeType = selected.mimeType ?? _mimeTypeForPath(selected.path);
    setState(() {
      _saving = true;
      _uploadProgress = 0;
    });
    try {
      final publicUrl = await storage.uploadAvatar(
        file: File(selected.path),
        uid: user.uid,
        mimeType: mimeType,
        onProgress: (progress) {
          if (mounted) setState(() => _uploadProgress = progress);
        },
      );
      await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
        'avatarUrl': publicUrl,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } on MediaStorageException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).invalidForm)),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
          _uploadProgress = null;
        });
      }
    }
  }

  String _mimeTypeForPath(String path) {
    final value = path.toLowerCase();
    if (value.endsWith('.png')) return 'image/png';
    if (value.endsWith('.webp')) return 'image/webp';
    return 'image/jpeg';
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(localizations.profile)),
      body: AeroBackground(
        child: SingleChildScrollView(
          child: AeroPanel(
            child: Column(
              children: [
                Semantics(
                  button: true,
                  label: localizations.profile,
                  child: InkWell(
                    onTap: _pickAndUploadAvatar,
                    borderRadius: BorderRadius.circular(64),
                    child: const AeroAvatarFrame(
                      status: PresenceStatus.connected,
                      radius: 55,
                    ),
                  ),
                ),
                if (_uploadProgress != null) ...[
                  const SizedBox(height: 12),
                  LinearProgressIndicator(value: _uploadProgress),
                ],
                const SizedBox(height: 16),
                TextFormField(
                  decoration: InputDecoration(labelText: localizations.displayName),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  decoration: InputDecoration(labelText: localizations.username),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  decoration: InputDecoration(
                    labelText: localizations.statusMessage,
                  ),
                ),
                SwitchListTile(
                  value: true,
                  onChanged: (_) {},
                  title: Text(localizations.allowEmailSearch),
                ),
                AeroPrimaryButton(
                  label: localizations.save,
                  onPressed: _saving ? null : () {},
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
