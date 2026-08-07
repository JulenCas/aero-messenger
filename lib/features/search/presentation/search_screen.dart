import 'dart:async';

import 'package:aero_messenger/app/localization/app_localizations.dart';
import 'package:aero_messenger/core/widgets/aero_widgets.dart';
import 'package:aero_messenger/features/presence/domain/presence_status.dart';
import 'package:flutter/material.dart';

class UserSearchScreen extends StatefulWidget {
  const UserSearchScreen({super.key});
  @override
  State<UserSearchScreen> createState() => _SearchState();
}

class _SearchState extends State<UserSearchScreen> {
  final query = TextEditingController();
  Timer? debounce;
  bool loading = false;
  @override
  void dispose() {
    debounce?.cancel();
    query.dispose();
    super.dispose();
  }

  void changed(String value) {
    debounce?.cancel();
    setState(() => loading = true);
    debounce = Timer(const Duration(milliseconds: 350),
        () => mounted ? setState(() => loading = false) : null);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
        appBar: AppBar(title: Text(l.findUsers)),
        body: AeroBackground(
            child: Column(children: [
          AeroSearchBar(controller: query, hint: l.search, onChanged: changed),
          if (loading) const LinearProgressIndicator(),
          const SizedBox(height: 12),
          Expanded(
              child: AeroPanel(
                  child: query.text.trim().length < 3
                      ? Center(child: Text(l.findUsers))
                      : const ListTile(
                          leading:
                              AeroAvatarFrame(status: PresenceStatus.connected),
                          title: Text('AeroFriend'),
                          subtitle: Text('@aerofriend'),
                          trailing: Icon(Icons.chat_bubble_outline))))
        ])));
  }
}
