import 'package:aero_messenger/app/localization/app_localizations.dart';
import 'package:aero_messenger/core/widgets/aero_widgets.dart';
import 'package:aero_messenger/features/presence/domain/presence_status.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ChatsScreen extends StatefulWidget {
  const ChatsScreen({super.key});
  @override
  State<ChatsScreen> createState() => _ChatsState();
}

class _ChatsState extends State<ChatsScreen> {
  final search = TextEditingController();
  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final names = ['Jeanie', 'Luna', 'SkyWalker', 'PixelDream'];
    return Scaffold(
        body: AeroBackground(
            child: Column(children: [
          Row(children: [
            Expanded(
                child: AeroSearchBar(
                    controller: search,
                    hint: l.search,
                    onChanged: (_) => setState(() {}))),
            IconButton(
                onPressed: () => context.go('/settings'),
                icon: const AeroAvatarFrame(
                    status: PresenceStatus.connected, radius: 23))
          ]),
          const SizedBox(height: 12),
          Expanded(
              child: AeroPanel(
                  padding: const EdgeInsets.all(8),
                  child: ListView.separated(
                      itemCount: names
                          .where((n) => n
                              .toLowerCase()
                              .contains(search.text.toLowerCase()))
                          .length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final shown = names
                            .where((n) => n
                                .toLowerCase()
                                .contains(search.text.toLowerCase()))
                            .toList();
                        final name = shown[index];
                        return ListTile(
                            onTap: () => context.go('/chats/demo-$index'),
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 8),
                            leading: AeroAvatarFrame(
                                status: index == 2
                                    ? PresenceStatus.away
                                    : PresenceStatus.connected),
                            title: Text(name,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                            subtitle: Text(
                                index == 0 ? 'Suena perfecto 😎' : l.connected,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis),
                            trailing: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text('09:${42 - index * 3}'),
                                  if (index < 2)
                                    Badge(label: Text('${index + 1}'))
                                ]));
                      }))),
        ])),
        floatingActionButton: FloatingActionButton(
            onPressed: () => context.go('/search-users'),
            child: const Icon(Icons.edit)));
  }
}

class ConversationScreen extends StatefulWidget {
  const ConversationScreen({required this.chatId, super.key});
  final String chatId;
  @override
  State<ConversationScreen> createState() => _ConversationState();
}

class _ConversationState extends State<ConversationScreen> {
  final input = TextEditingController(), scroll = ScrollController();
  final messages = <String>[
    '¡Hola! 😊\n¿Qué tal?',
    '¡Hola Jeanie! 😊\nTodo bien, gracias.',
    'Qué bueno 😊\n¿Qué planes tienes hoy?'
  ];
  @override
  void dispose() {
    input.dispose();
    scroll.dispose();
    super.dispose();
  }

  void send() {
    final text = input.text.trim();
    if (text.isEmpty) return;
    setState(() => messages.add(text));
    input.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) => scroll.animateTo(
        scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
        appBar: AppBar(
            title: const Row(children: [
          AeroAvatarFrame(status: PresenceStatus.connected, radius: 20),
          SizedBox(width: 12),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text('Jeanie'),
                Text('Conectado', style: TextStyle(fontSize: 12))
              ]))
        ])),
        body: AeroBackground(
            child: Column(children: [
          Expanded(
              child: ListView.builder(
                  controller: scroll,
                  itemCount: messages.length,
                  itemBuilder: (context, index) => AeroChatBubble(
                      text: messages[index], mine: index.isOdd))),
          const SizedBox(height: 8),
          AeroPanel(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Row(children: [
                IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.add_circle_outline)),
                IconButton(onPressed: () {}, icon: const Icon(Icons.mic_none)),
                Expanded(
                    child: TextField(
                        controller: input,
                        onSubmitted: (_) => send(),
                        decoration: InputDecoration(
                            hintText: l.messageHint,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            filled: false))),
                IconButton(
                    tooltip: l.send,
                    onPressed: send,
                    icon: const Icon(Icons.send, color: Colors.blue))
              ]))
        ])));
  }
}

class AeroChatBubble extends StatelessWidget {
  const AeroChatBubble({required this.text, required this.mine, super.key});
  final String text;
  final bool mine;
  @override
  Widget build(BuildContext context) => Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Semantics(
          label: text,
          child: Container(
              constraints: const BoxConstraints(maxWidth: 340),
              margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
              padding: const EdgeInsets.fromLTRB(16, 12, 14, 8),
              decoration: BoxDecoration(
                  gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: mine
                          ? [const Color(0xfff5fff0), const Color(0xffd8f2cf)]
                          : [Colors.white, const Color(0xffdbefff)]),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                      color: mine
                          ? const Color(0xff82c76b)
                          : const Color(0xff71baff)),
                  boxShadow: const [
                    BoxShadow(
                        color: Color(0x1f004b80),
                        blurRadius: 7,
                        offset: Offset(0, 3))
                  ]),
              child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Flexible(child: Text(text)),
                    const SizedBox(width: 10),
                    Text('09:42',
                        style: Theme.of(context).textTheme.labelSmall),
                    if (mine)
                      const Icon(Icons.done_all, size: 16, color: Colors.blue)
                  ]))));
}
