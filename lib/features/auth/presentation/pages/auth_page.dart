import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/bottle_art.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../bloc/auth_bloc.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key, required this.signUp, this.from});
  final bool signUp;
  final String? from;

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  late bool _signUp = widget.signUp;
  bool _obscure = true;

  static final _emailRe = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  @override
  void dispose() {
    for (final c in [_name, _email, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    final bloc = context.read<AuthBloc>();
    bloc.add(_signUp
        ? AuthSignUpRequested(_name.text, _email.text, _password.text)
        : AuthSignInRequested(_email.text, _password.text));
  }

  void _forgot() {
    final l = context.l10n;
    if (!_emailRe.hasMatch(_email.text.trim())) {
      context.showSnack(l.invalidEmail, icon: Icons.info_outline_rounded);
      return;
    }
    context.read<AuthBloc>().add(AuthPasswordResetRequested(_email.text));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;

    final form = Form(
      key: _form,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Center(child: BrandLogo()),
            const SizedBox(height: 24),
            AnimatedSwitcher(
              duration: 300.ms,
              child: Text(
                _signUp ? l.joinUs : l.welcomeBack,
                key: ValueKey(_signUp),
                style: t.headlineSmall,
                textAlign: TextAlign.center,
              ),
            ),
            if (widget.from == '/checkout') ...[
              const SizedBox(height: 8),
              Text(l.signInToCheckout, textAlign: TextAlign.center, style: t.bodyMedium),
            ],
            const SizedBox(height: 24),
            AnimatedSize(
              duration: 300.ms,
              curve: Curves.easeOutCubic,
              child: _signUp
                  ? Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: TextFormField(
                        controller: _name,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.name],
                        decoration: InputDecoration(
                            labelText: l.fullName, prefixIcon: const Icon(Icons.person_outline)),
                        validator: (v) => (v ?? '').trim().isEmpty ? l.fieldRequired : null,
                      ),
                    )
                  : const SizedBox(width: double.infinity),
            ),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              decoration: InputDecoration(labelText: l.email, prefixIcon: const Icon(Icons.alternate_email_rounded)),
              validator: (v) => _emailRe.hasMatch((v ?? '').trim()) ? null : l.invalidEmail,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _password,
              obscureText: _obscure,
              textInputAction: _signUp ? TextInputAction.next : TextInputAction.done,
              autofillHints: [_signUp ? AutofillHints.newPassword : AutofillHints.password],
              onFieldSubmitted: (_) => _signUp ? null : _submit(),
              decoration: InputDecoration(
                labelText: l.password,
                prefixIcon: const Icon(Icons.lock_outline_rounded),
                suffixIcon: IconButton(
                  onPressed: () => setState(() => _obscure = !_obscure),
                  icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                ),
              ),
              validator: (v) => (v ?? '').length < 6 ? l.passwordTooShort : null,
            ),
            AnimatedSize(
              duration: 300.ms,
              curve: Curves.easeOutCubic,
              child: _signUp
                  ? Padding(
                      padding: const EdgeInsets.only(top: 14),
                      child: TextFormField(
                        controller: _confirm,
                        obscureText: _obscure,
                        onFieldSubmitted: (_) => _submit(),
                        decoration: InputDecoration(
                            labelText: l.confirmPassword, prefixIcon: const Icon(Icons.lock_outline_rounded)),
                        validator: (v) => v != _password.text ? l.passwordsDontMatch : null,
                      ),
                    )
                  : Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: TextButton(onPressed: _forgot, child: Text(l.forgotPassword)),
                    ),
            ),
            const SizedBox(height: 20),
            BlocBuilder<AuthBloc, AuthState>(
              buildWhen: (a, b) => a.isSubmitting != b.isSubmitting,
              builder: (context, state) => FilledButton(
                onPressed: state.isSubmitting ? null : _submit,
                child: AnimatedSwitcher(
                  duration: 200.ms,
                  child: state.isSubmitting
                      ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
                      : Text(_signUp ? l.signUp : l.signIn),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () {
                _form.currentState?.reset();
                setState(() => _signUp = !_signUp);
              },
              child: Text(_signUp ? l.haveAccount : l.noAccount),
            ),
          ],
        ),
      ),
    );

    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (a, b) => a.formStatus != b.formStatus,
      listener: (context, state) {
        switch (state.formStatus) {
          case AuthFormStatus.failure:
            context.showSnack(context.failureText(state.failure), icon: Icons.error_outline_rounded);
          case AuthFormStatus.resetSent:
            context.showSnack(context.l10n.resetEmailSent, icon: Icons.mark_email_read_outlined);
          case AuthFormStatus.success:
            // Router redirect also handles this; go explicitly for safety.
            context.go(widget.from ?? '/account');
          default:
            break;
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: l.close,
            icon: const Icon(Icons.close_rounded),
            onPressed: () => context.canPop() ? context.pop() : context.go('/'),
          ),
          actions: const [LanguageToggle()],
        ),
        body: Row(
          children: [
            if (context.isWide) const Expanded(child: _AuthArt()),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(context.gutter),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: form.reveal(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AuthArt extends StatelessWidget {
  const _AuthArt();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(gradient: AppColors.oliveGradient, borderRadius: BorderRadius.circular(32)),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(painter: OliveBranchPainter(color: Colors.white.withValues(alpha: .08), leaves: 10)),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 260, child: BottleArt(oilColor: Color(0xFF9AA33A)))
                    .animate(onPlay: (c) => c.repeat(reverse: true))
                    .moveY(begin: -8, end: 8, duration: 2400.ms, curve: Curves.easeInOut),
                const SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Text(
                    context.l10n.tagline,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
