import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/data/models.dart';
import '../../core/data/providers.dart';
import '../../core/theme/hema_colors.dart';
import '../../core/widgets/fruit_backdrop.dart';
import '../../core/widgets/hema_widgets.dart';
import '../../l10n/app_localizations.dart';
import 'auth_messages.dart';
import 'auth_repository.dart';

class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  String? _church;
  String _language = 'en';
  bool _consent = false;
  bool _busy = false;
  bool _obscure = true;
  String? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _language = Localizations.localeOf(context).languageCode == 'sw' ? 'sw' : 'en';
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l = AppLocalizations.of(context);
    if (_busy || !(_form.currentState?.validate() ?? false)) return;
    if (!_consent) {
      setState(() => _error = l.consentRequired);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final signedIn = await ref.read(authRepositoryProvider).signUp(
            email: _email.text,
            password: _password.text,
            fullName: _name.text,
            homeOrgId: _church,
            language: _language,
          );
      if (!signedIn && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.checkEmail)));
        context.pushReplacement('/sign-in');
      }
    } catch (e) {
      if (mounted) setState(() => _error = authFailureText(l, e));
    } finally {
      _password.clear();
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final churches = (ref.watch(organizationsProvider).asData?.value ?? const <Organization>[])
        .where((o) => o.isCongregation)
        .toList();

    return Scaffold(
      appBar: AppBar(),
      extendBodyBehindAppBar: true,
      body: FruitBackdrop(
        intensity: 0.5,
        child: SafeArea(
          child: Form(
            key: _form,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(28, 16, 28, 28),
              children: [
                const Center(child: HemaMark(size: 60)),
                const SizedBox(height: 16),
                Text(l.signUp, style: Theme.of(context).textTheme.headlineMedium, textAlign: TextAlign.center),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  autofillHints: const [AutofillHints.name],
                  textInputAction: TextInputAction.next,
                  inputFormatters: [LengthLimitingTextInputFormatter(120)],
                  decoration: InputDecoration(labelText: l.fullName, prefixIcon: const Icon(Icons.person_outline_rounded)),
                  validator: (v) => (v ?? '').trim().length < 2 ? l.fieldRequired : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  autocorrect: false,
                  enableSuggestions: false,
                  textInputAction: TextInputAction.next,
                  inputFormatters: [LengthLimitingTextInputFormatter(254)],
                  decoration: InputDecoration(labelText: l.email, prefixIcon: const Icon(Icons.mail_outline_rounded)),
                  validator: (v) => AuthRepository.isValidEmail(v ?? '') ? null : l.emailInvalid,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _password,
                  obscureText: _obscure,
                  autofillHints: const [AutofillHints.newPassword],
                  autocorrect: false,
                  enableSuggestions: false,
                  inputFormatters: [LengthLimitingTextInputFormatter(128)],
                  decoration: InputDecoration(
                    labelText: l.password,
                    helperText: l.passwordRule,
                    helperMaxLines: 2,
                    prefixIcon: const Icon(Icons.lock_outline_rounded),
                    suffixIcon: IconButton(
                      tooltip: l.password,
                      icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                  validator: (v) => AuthRepository.isStrongPassword(v ?? '') ? null : l.passwordRule,
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: _church,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l.chooseChurch, prefixIcon: const Icon(Icons.church_outlined)),
                  hint: Text(l.chooseChurchHint),
                  items: [
                    for (final c in churches)
                      DropdownMenuItem(value: c.id, child: Text(c.name, overflow: TextOverflow.ellipsis)),
                  ],
                  onChanged: (v) => setState(() => _church = v),
                ),
                const SizedBox(height: 14),
                SegmentedButton<String>(
                  segments: [
                    ButtonSegment(value: 'en', label: Text(l.english)),
                    ButtonSegment(value: 'sw', label: Text(l.swahili)),
                  ],
                  selected: {_language},
                  onSelectionChanged: (s) => setState(() => _language = s.first),
                ),
                const SizedBox(height: 10),
                CheckboxListTile(
                  value: _consent,
                  onChanged: (v) => setState(() => _consent = v ?? false),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                  title: Text(l.consent, style: Theme.of(context).textTheme.bodyMedium),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Semantics(
                    liveRegion: true,
                    child: Text(_error!, style: const TextStyle(color: HemaColors.danger), textAlign: TextAlign.center),
                  ),
                ],
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: _busy ? null : _submit,
                  child: _busy
                      ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                      : Text(l.signUp),
                ),
                const SizedBox(height: 8),
                TextButton(
                  style: TextButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                  onPressed: () => context.pushReplacement('/sign-in'),
                  child: Text(l.haveAccount),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
