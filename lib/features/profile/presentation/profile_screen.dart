import 'dart:io';

import 'package:aero_messenger/app/localization/app_localizations.dart';
import 'package:aero_messenger/core/widgets/aero_widgets.dart';
import 'package:aero_messenger/features/presence/domain/presence_status.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  File? _previewAvatar;

  Future<void> _pickAvatarForPreview() async {
    final selected = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1600,
      maxHeight: 1600,
    );
    if (selected == null || !mounted) return;
    setState(() => _previewAvatar = File(selected.path));

    // BACKEND DISABLED FOR UI PREVIEW.
    // Restore the imports for FirebaseAuth, FirebaseFirestore,
    // mediaStorageRepositoryProvider and MediaStorageException, then upload
    // the selected file with the existing repository and persist avatarUrl:
    //
    // final user = FirebaseAuth.instance.currentUser;
    // final storage = ref.read(mediaStorageRepositoryProvider);
    // final publicUrl = await storage!.uploadAvatar(
    //   file: File(selected.path),
    //   uid: user!.uid,
    //   mimeType: selected.mimeType ?? _mimeTypeForPath(selected.path),
    // );
    // await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
    //   'avatarUrl': publicUrl,
    //   'updatedAt': FieldValue.serverTimestamp(),
    // });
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
                    onTap: _pickAvatarForPreview,
                    borderRadius: BorderRadius.circular(64),
                    child: Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        CircleAvatar(
                          radius: 55,
                          backgroundImage: _previewAvatar == null
                              ? null
                              : FileImage(_previewAvatar!),
                          child: _previewAvatar == null
                              ? const Icon(Icons.person, size: 55)
                              : null,
                        ),
                        const AeroStatusDot(
                          PresenceStatus.connected,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                ),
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
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
