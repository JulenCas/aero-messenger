import 'package:aero_messenger/app/localization/app_localizations.dart';
import 'package:aero_messenger/core/widgets/aero_widgets.dart';
import 'package:aero_messenger/features/auth/domain/registration_validator.dart';
import 'package:aero_messenger/features/presence/domain/presence_status.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginState();
}

class _LoginState extends State<LoginScreen> {
  final email = TextEditingController(), password = TextEditingController();
  bool remember = true;
  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
        body: AeroBackground(
            child: Center(
                child: SingleChildScrollView(
                    child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 520),
                        child: AeroPanel(
                            child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                              const _Brand(),
                              Text(l.taglineLogin),
                              const SizedBox(height: 20),
                              const AeroAvatarFrame(
                                  status: PresenceStatus.connected, radius: 52),
                              const SizedBox(height: 24),
                              AeroTextField(
                                  controller: email,
                                  label: l.emailOrUsername,
                                  icon: Icons.person_outline),
                              const SizedBox(height: 12),
                              AeroTextField(
                                  controller: password,
                                  label: l.password,
                                  icon: Icons.lock_outline,
                                  obscure: true),
                              Row(children: [
                                Checkbox(
                                    value: remember,
                                    onChanged: (v) =>
                                        setState(() => remember = v ?? false)),
                                Text(l.rememberMe),
                                const Spacer(),
                                TextButton(
                                    onPressed: () {},
                                    child: Text(l.forgotPassword))
                              ]),
                              AeroPrimaryButton(
                                  label: l.signIn,
                                  onPressed: () => context.go('/chats')),
                              const SizedBox(height: 10),
                              AeroSecondaryButton(
                                  label: l.createAccount,
                                  onPressed: () => context.go('/register')),
                              TextButton.icon(
                                  onPressed: () {},
                                  icon: const Icon(Icons.g_mobiledata),
                                  label: Text(l.google)),
                              const Divider(),
                              const AeroPresenceSelector(),
                              const SizedBox(height: 12),
                              Semantics(
                                  label: l.secureConnection,
                                  child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        const Icon(Icons.lock, size: 16),
                                        const SizedBox(width: 6),
                                        Text(l.secureConnection)
                                      ]))
                            ])))))));
  }
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterState();
}

class _RegisterState extends State<RegisterScreen> {
  final username = TextEditingController(),
      email = TextEditingController(),
      password = TextEditingController(),
      confirmation = TextEditingController();
  bool terms = false, news = false;
  String? error;
  @override
  void dispose() {
    username.dispose();
    email.dispose();
    password.dispose();
    confirmation.dispose();
    super.dispose();
  }

  void submit() {
    final errors = validateRegistration(
        username: username.text,
        email: email.text,
        password: password.text,
        confirmation: confirmation.text,
        acceptedTerms: terms);
    setState(() => error =
        errors.isEmpty ? null : AppLocalizations.of(context).invalidForm);
    if (errors.isEmpty) context.go('/chats');
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
        body: AeroBackground(
            child: Center(
                child: SingleChildScrollView(
                    child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 540),
                        child: AeroPanel(
                            child: Column(children: [
                          const _Brand(),
                          Text(l.taglineRegister),
                          const SizedBox(height: 18),
                          AeroTextField(
                              controller: username,
                              label: l.username,
                              icon: Icons.person),
                          const SizedBox(height: 10),
                          AeroTextField(
                              controller: email,
                              label: l.email,
                              icon: Icons.email_outlined),
                          const SizedBox(height: 10),
                          AeroTextField(
                              controller: password,
                              label: l.password,
                              icon: Icons.lock,
                              obscure: true),
                          const SizedBox(height: 10),
                          AeroTextField(
                              controller: confirmation,
                              label: l.confirmPassword,
                              icon: Icons.lock_outline,
                              obscure: true),
                          CheckboxListTile(
                              value: terms,
                              onChanged: (v) =>
                                  setState(() => terms = v ?? false),
                              title: Text(l.acceptTerms),
                              controlAffinity: ListTileControlAffinity.leading),
                          CheckboxListTile(
                              value: news,
                              onChanged: (v) =>
                                  setState(() => news = v ?? false),
                              title: Text(l.news),
                              controlAffinity: ListTileControlAffinity.leading),
                          if (error != null)
                            Text(error!,
                                style: TextStyle(
                                    color:
                                        Theme.of(context).colorScheme.error)),
                          AeroPrimaryButton(
                              label: l.createAccount, onPressed: submit),
                          TextButton(
                              onPressed: () => context.go('/login'),
                              child: Text(l.haveAccount)),
                          const AeroPresenceSelector()
                        ])))))));
  }
}

class _Brand extends StatelessWidget {
  const _Brand();
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
                color: Colors.lightBlue.shade50,
                borderRadius: BorderRadius.circular(18)),
            child:
                const Icon(Icons.bubble_chart, size: 42, color: Colors.blue)),
        const SizedBox(width: 12),
        Flexible(
            child: Text('Aero Messenger',
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium
                    ?.copyWith(fontWeight: FontWeight.bold)))
      ]));
}

class AeroPresenceSelector extends StatefulWidget {
  const AeroPresenceSelector({super.key});
  @override
  State<AeroPresenceSelector> createState() => _PresenceState();
}

class _PresenceState extends State<AeroPresenceSelector> {
  PresenceStatus value = PresenceStatus.connected;
  @override
  Widget build(BuildContext context) => DropdownButtonFormField<PresenceStatus>(
      initialValue: value,
      decoration: InputDecoration(
          labelText: AppLocalizations.of(context).initialStatus,
          prefixIcon: const Icon(Icons.public)),
      items: PresenceStatus.values
          .map((s) => DropdownMenuItem(
              value: s,
              child: Row(children: [
                AeroStatusDot(s),
                const SizedBox(width: 8),
                Text(s.name)
              ])))
          .toList(),
      onChanged: (v) => setState(() => value = v ?? value));
}
