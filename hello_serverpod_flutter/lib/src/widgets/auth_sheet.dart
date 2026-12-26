import 'package:flutter/material.dart';
import 'package:hello_serverpod_client/hello_serverpod_client.dart';

import '../core/app_constants.dart';
import '../data/vocabulary_repository.dart';
import '../theme/lexicon_theme.dart';

/// Modes supported by [AuthPanel] and [showAuthDialog].
enum AuthMode {
  signIn,
  signUp,
  resetPassword,
}

/// Opens a modal editorial authentication dialog for signing in, creating an
/// account, or resetting a password.
///
/// Returns `true` if authentication succeeded during this dialog session.
Future<bool> showAuthDialog(
  BuildContext context,
  VocabularyRepository repository, {
  AuthMode initialMode = AuthMode.signIn,
  String? subtitle,
}) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: true,
    builder: (dialogContext) {
      return Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: AuthPanel(
              repository: repository,
              initialMode: initialMode,
              subtitle: subtitle,
              onAuthenticated: () => Navigator.of(dialogContext).pop(true),
              onCancel: () => Navigator.of(dialogContext).pop(false),
            ),
          ),
        ),
      );
    },
  );
  return result ?? false;
}

/// Embeddable editorial Sign-In / Sign-Up / Reset Password panel.
///
/// Used both inside [showAuthDialog] and inline on unauthenticated Collection
/// or Saved-word surfaces.
class AuthPanel extends StatefulWidget {
  const AuthPanel({
    super.key,
    required this.repository,
    this.initialMode = AuthMode.signIn,
    this.onAuthenticated,
    this.onCancel,
    this.showHeader = true,
    this.subtitle,
  });

  final VocabularyRepository repository;
  final AuthMode initialMode;
  final VoidCallback? onAuthenticated;
  final VoidCallback? onCancel;
  final bool showHeader;
  final String? subtitle;

  @override
  State<AuthPanel> createState() => _AuthPanelState();
}

class _AuthPanelState extends State<AuthPanel> {
  late AuthMode _mode;

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _codeController = TextEditingController();

  bool _isBusy = false;
  bool _obscurePassword = true;
  String? _errorMessage;
  String? _infoMessage;

  UuidValue? _accountRequestId;
  String? _registrationToken;

  UuidValue? _passwordResetRequestId;
  String? _resetToken;

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  void _switchMode(
    AuthMode nextMode, {
    String? infoMessage,
    bool preserveEmail = true,
  }) {
    setState(() {
      _mode = nextMode;
      _errorMessage = null;
      _infoMessage = infoMessage;
      _isBusy = false;
      _passwordController.clear();
      _codeController.clear();
      _accountRequestId = null;
      _registrationToken = null;
      _passwordResetRequestId = null;
      _resetToken = null;
      if (!preserveEmail) {
        _emailController.clear();
      }
    });
  }

  bool _isValidEmail(String email) {
    final trimmed = email.trim();
    if (trimmed.isEmpty || !trimmed.contains('@')) return false;
    final parts = trimmed.split('@');
    if (parts.length != 2) return false;
    return parts[0].isNotEmpty && parts[1].contains('.');
  }

  Future<void> _handleSignIn() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (!_isValidEmail(email)) {
      setState(() => _errorMessage = 'Please enter a valid email address.');
      return;
    }
    if (password.isEmpty) {
      setState(() => _errorMessage = 'Please enter your password.');
      return;
    }

    setState(() {
      _isBusy = true;
      _errorMessage = null;
      _infoMessage = null;
    });

    try {
      await widget.repository.login(email: email, password: password);
      if (!mounted) return;
      setState(() => _isBusy = false);
      widget.onAuthenticated?.call();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isBusy = false;
        _errorMessage = formatFriendlyError(e);
      });
    }
  }

  Future<void> _handleStartRegistration() async {
    final email = _emailController.text.trim();
    if (!_isValidEmail(email)) {
      setState(() => _errorMessage = 'Please enter a valid email address.');
      return;
    }

    setState(() {
      _isBusy = true;
      _errorMessage = null;
      _infoMessage = null;
    });

    try {
      final requestId = await widget.repository.startRegistration(email);
      if (!mounted) return;
      setState(() {
        _isBusy = false;
        _accountRequestId = requestId;
        _registrationToken = null;
        _codeController.clear();
        _passwordController.clear();
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isBusy = false;
        _errorMessage = formatFriendlyError(e);
      });
    }
  }

  Future<void> _handleFinishRegistration() async {
    final requestId = _accountRequestId;
    if (requestId == null) {
      await _handleStartRegistration();
      return;
    }

    final code = _codeController.text.trim();
    final password = _passwordController.text;

    if (_registrationToken == null && code.isEmpty) {
      setState(
        () => _errorMessage = 'Please enter the verification code.',
      );
      return;
    }
    if (password.length < 8) {
      setState(
        () => _errorMessage = 'Choose a password of at least 8 characters.',
      );
      return;
    }

    setState(() {
      _isBusy = true;
      _errorMessage = null;
      _infoMessage = null;
    });

    try {
      var token = _registrationToken;
      if (token == null) {
        token = await widget.repository.verifyRegistrationCode(
          accountRequestId: requestId,
          verificationCode: code,
        );
        _registrationToken = token;
      }

      await widget.repository.finishRegistration(
        registrationToken: token,
        password: password,
      );
      if (!mounted) return;
      setState(() => _isBusy = false);
      widget.onAuthenticated?.call();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isBusy = false;
        _errorMessage = formatFriendlyError(e);
      });
    }
  }

  Future<void> _handleStartPasswordReset() async {
    final email = _emailController.text.trim();
    if (!_isValidEmail(email)) {
      setState(() => _errorMessage = 'Please enter a valid email address.');
      return;
    }

    setState(() {
      _isBusy = true;
      _errorMessage = null;
      _infoMessage = null;
    });

    try {
      final requestId = await widget.repository.startPasswordReset(email);
      if (!mounted) return;
      setState(() {
        _isBusy = false;
        _passwordResetRequestId = requestId;
        _resetToken = null;
        _codeController.clear();
        _passwordController.clear();
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isBusy = false;
        _errorMessage = formatFriendlyError(e);
      });
    }
  }

  Future<void> _handleFinishPasswordReset() async {
    final requestId = _passwordResetRequestId;
    if (requestId == null) {
      await _handleStartPasswordReset();
      return;
    }

    final code = _codeController.text.trim();
    final newPassword = _passwordController.text;

    if (_resetToken == null && code.isEmpty) {
      setState(
        () => _errorMessage = 'Please enter the password reset code.',
      );
      return;
    }
    if (newPassword.length < 8) {
      setState(
        () => _errorMessage = 'Choose a new password of at least 8 characters.',
      );
      return;
    }

    setState(() {
      _isBusy = true;
      _errorMessage = null;
      _infoMessage = null;
    });

    try {
      var token = _resetToken;
      if (token == null) {
        token = await widget.repository.verifyPasswordResetCode(
          passwordResetRequestId: requestId,
          verificationCode: code,
        );
        _resetToken = token;
      }

      await widget.repository.finishPasswordReset(
        finishPasswordResetToken: token,
        newPassword: newPassword,
      );
      if (!mounted) return;
      _switchMode(
        AuthMode.signIn,
        infoMessage: 'Password updated. Sign in with your new password.',
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isBusy = false;
        _errorMessage = formatFriendlyError(e);
      });
    }
  }

  Future<void> _handleSignOut() async {
    setState(() {
      _isBusy = true;
      _errorMessage = null;
    });
    try {
      await widget.repository.signOut();
      if (!mounted) return;
      setState(() {
        _isBusy = false;
        _infoMessage = 'You have been signed out.';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isBusy = false;
        _errorMessage = formatFriendlyError(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.repository.authListenable,
      builder: (context, _) {
        if (widget.repository.isAuthenticated) {
          return _buildSignedInSummary(context);
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (widget.showHeader) ...<Widget>[
              _buildHeader(context),
              const SizedBox(height: 18),
            ],
            _ModeSegmentedRow(
              currentMode: _mode,
              onSelectMode: (mode) => _switchMode(mode),
            ),
            const SizedBox(height: 18),
            if (_infoMessage != null) ...<Widget>[
              _NoticeBanner(
                message: _infoMessage!,
                isError: false,
              ),
              const SizedBox(height: 14),
            ],
            if (_errorMessage != null) ...<Widget>[
              _NoticeBanner(
                message: _errorMessage!,
                isError: true,
              ),
              const SizedBox(height: 14),
            ],
            switch (_mode) {
              AuthMode.signIn => _buildSignInForm(context),
              AuthMode.signUp => _buildSignUpForm(context),
              AuthMode.resetPassword => _buildResetPasswordForm(context),
            },
          ],
        );
      },
    );
  }

  Widget _buildSignedInSummary(BuildContext context) {
    final email = widget.repository.currentUserEmail;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: LexiconColors.emeraldSage.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.verified_user_rounded,
                color: LexiconColors.emeraldSage,
                size: 22,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Signed in to $appName',
                    style: LexiconTheme.serifStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (email != null && email.isNotEmpty)
                    Text(
                      email,
                      style: LexiconTheme.monoStyle(
                        fontSize: 12.5,
                        color: LexiconColors.slateInk,
                      ),
                    ),
                ],
              ),
            ),
            if (widget.onCancel != null)
              IconButton(
                tooltip: 'Close',
                onPressed: widget.onCancel,
                icon: const Icon(Icons.close_rounded),
              ),
          ],
        ),
        const SizedBox(height: 18),
        if (_errorMessage != null) ...<Widget>[
          _NoticeBanner(message: _errorMessage!, isError: true),
          const SizedBox(height: 14),
        ],
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: <Widget>[
            if (widget.onCancel != null) ...<Widget>[
              OutlinedButton(
                onPressed: widget.onCancel,
                child: const Text('Done'),
              ),
              const SizedBox(width: 10),
            ],
            FilledButton.icon(
              key: const ValueKey<String>('auth_sign_out_button'),
              onPressed: _isBusy ? null : _handleSignOut,
              style: FilledButton.styleFrom(
                backgroundColor: LexiconColors.obsidianInk,
              ),
              icon: const Icon(Icons.logout_rounded, size: 18),
              label: Text(_isBusy ? 'Signing out…' : 'Sign Out'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context) {
    final title = switch (_mode) {
      AuthMode.signIn => 'Welcome back',
      AuthMode.signUp => 'Start your $appName journal',
      AuthMode.resetPassword => 'Reset your password',
    };
    final subtitle =
        widget.subtitle ??
        switch (_mode) {
          AuthMode.signIn =>
            'Sign in to save words, personal notes, discovery history, and quiz streaks.',
          AuthMode.signUp =>
            'Create an account to sync your personal vocabulary vault across sessions.',
          AuthMode.resetPassword =>
            'Verify your email with a one-time code to set a new password.',
        };

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                '${appName.toUpperCase()} · ACCOUNT',
                style: LexiconTheme.monoStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: LexiconColors.terracotta,
                  letterSpacing: 0.7,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                title,
                style: LexiconTheme.serifStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w600,
                  color: LexiconColors.obsidianInk,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: LexiconTheme.sansStyle(
                  fontSize: 13.5,
                  color: LexiconColors.slateInk,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
        if (widget.onCancel != null)
          IconButton(
            tooltip: 'Close',
            onPressed: _isBusy ? null : widget.onCancel,
            icon: const Icon(
              Icons.close_rounded,
              color: LexiconColors.slateInk,
            ),
          ),
      ],
    );
  }

  Widget _buildSignInForm(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        TextField(
          key: const ValueKey<String>('auth_email_input'),
          controller: _emailController,
          enabled: !_isBusy,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const <String>[AutofillHints.email],
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(
            labelText: 'Email address',
            hintText: 'you@example.com',
            prefixIcon: Icon(Icons.mail_outline_rounded),
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          key: const ValueKey<String>('auth_password_input'),
          controller: _passwordController,
          enabled: !_isBusy,
          obscureText: _obscurePassword,
          autofillHints: const <String>[AutofillHints.password],
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _handleSignIn(),
          decoration: InputDecoration(
            labelText: 'Password',
            prefixIcon: const Icon(Icons.lock_outline_rounded),
            suffixIcon: IconButton(
              tooltip: _obscurePassword ? 'Show password' : 'Hide password',
              onPressed: () {
                setState(() => _obscurePassword = !_obscurePassword);
              },
              icon: Icon(
                _obscurePassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: _isBusy
                ? null
                : () => _switchMode(AuthMode.resetPassword),
            child: const Text('Forgot / Reset Password?'),
          ),
        ),
        const SizedBox(height: 8),
        FilledButton(
          key: const ValueKey<String>('auth_submit_button'),
          onPressed: _isBusy ? null : _handleSignIn,
          child: _isBusy
              ? const _BusyButtonContent(label: 'Signing in…')
              : const Text('Sign In'),
        ),
      ],
    );
  }

  Widget _buildSignUpForm(BuildContext context) {
    final awaitingCode = _accountRequestId != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        TextField(
          key: const ValueKey<String>('auth_email_input'),
          controller: _emailController,
          enabled: !_isBusy && !awaitingCode,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const <String>[AutofillHints.email],
          textInputAction: awaitingCode
              ? TextInputAction.next
              : TextInputAction.done,
          onSubmitted: awaitingCode ? null : (_) => _handleStartRegistration(),
          decoration: InputDecoration(
            labelText: 'Email address',
            hintText: 'you@example.com',
            prefixIcon: const Icon(Icons.mail_outline_rounded),
            suffixIcon: awaitingCode
                ? IconButton(
                    tooltip: 'Change email',
                    onPressed: _isBusy
                        ? null
                        : () {
                            setState(() {
                              _accountRequestId = null;
                              _registrationToken = null;
                              _codeController.clear();
                              _errorMessage = null;
                            });
                          },
                    icon: const Icon(Icons.edit_outlined, size: 18),
                  )
                : null,
          ),
        ),
        if (awaitingCode) ...<Widget>[
          const SizedBox(height: 14),
          _DevConsoleVerificationNotice(
            onSignInTap: _isBusy ? null : () => _switchMode(AuthMode.signIn),
            onResetTap: _isBusy
                ? null
                : () => _switchMode(AuthMode.resetPassword),
          ),
          const SizedBox(height: 14),
          TextField(
            key: const ValueKey<String>('auth_code_input'),
            controller: _codeController,
            enabled: !_isBusy && _registrationToken == null,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: 'Verification code',
              hintText: 'Enter code from server console or email',
              prefixIcon: const Icon(Icons.pin_outlined),
              helperText: _registrationToken != null
                  ? 'Code verified — set your password below.'
                  : null,
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            key: const ValueKey<String>('auth_password_input'),
            controller: _passwordController,
            enabled: !_isBusy,
            obscureText: _obscurePassword,
            autofillHints: const <String>[AutofillHints.newPassword],
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _handleFinishRegistration(),
            decoration: InputDecoration(
              labelText: 'Create password (min 8 chars)',
              prefixIcon: const Icon(Icons.lock_outline_rounded),
              suffixIcon: IconButton(
                tooltip: _obscurePassword ? 'Show password' : 'Hide password',
                onPressed: () {
                  setState(() => _obscurePassword = !_obscurePassword);
                },
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            key: const ValueKey<String>('auth_submit_button'),
            onPressed: _isBusy ? null : _handleFinishRegistration,
            child: _isBusy
                ? const _BusyButtonContent(label: 'Creating account…')
                : const Text('Verify & Create Account'),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: _isBusy ? null : _handleStartRegistration,
            child: const Text('Resend verification code'),
          ),
        ] else ...<Widget>[
          const SizedBox(height: 12),
          Text(
            'In local development without SMTP, your verification code is '
            'logged cleanly to the Serverpod server console.',
            style: LexiconTheme.sansStyle(
              fontSize: 12.5,
              color: LexiconColors.slateInk,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            key: const ValueKey<String>('auth_submit_button'),
            onPressed: _isBusy ? null : _handleStartRegistration,
            child: _isBusy
                ? const _BusyButtonContent(label: 'Sending code…')
                : const Text('Send Verification Code'),
          ),
        ],
      ],
    );
  }

  Widget _buildResetPasswordForm(BuildContext context) {
    final awaitingCode = _passwordResetRequestId != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        TextField(
          key: const ValueKey<String>('auth_email_input'),
          controller: _emailController,
          enabled: !_isBusy && !awaitingCode,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const <String>[AutofillHints.email],
          textInputAction: awaitingCode
              ? TextInputAction.next
              : TextInputAction.done,
          onSubmitted: awaitingCode ? null : (_) => _handleStartPasswordReset(),
          decoration: InputDecoration(
            labelText: 'Account email',
            hintText: 'you@example.com',
            prefixIcon: const Icon(Icons.mail_outline_rounded),
            suffixIcon: awaitingCode
                ? IconButton(
                    tooltip: 'Change email',
                    onPressed: _isBusy
                        ? null
                        : () {
                            setState(() {
                              _passwordResetRequestId = null;
                              _resetToken = null;
                              _codeController.clear();
                              _errorMessage = null;
                            });
                          },
                    icon: const Icon(Icons.edit_outlined, size: 18),
                  )
                : null,
          ),
        ),
        if (awaitingCode) ...<Widget>[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: LexiconColors.warmSand.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: LexiconColors.hairlineRule),
            ),
            child: Text(
              'If an account exists for this email, a reset verification code '
              'was logged to the Serverpod server console (in local dev without '
              'SMTP).',
              style: LexiconTheme.sansStyle(
                fontSize: 12.5,
                color: LexiconColors.obsidianInk,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            key: const ValueKey<String>('auth_code_input'),
            controller: _codeController,
            enabled: !_isBusy && _resetToken == null,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: 'Reset verification code',
              prefixIcon: const Icon(Icons.pin_outlined),
              helperText: _resetToken != null
                  ? 'Code verified — enter your new password below.'
                  : null,
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            key: const ValueKey<String>('auth_password_input'),
            controller: _passwordController,
            enabled: !_isBusy,
            obscureText: _obscurePassword,
            autofillHints: const <String>[AutofillHints.newPassword],
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _handleFinishPasswordReset(),
            decoration: InputDecoration(
              labelText: 'New password (min 8 chars)',
              prefixIcon: const Icon(Icons.lock_reset_rounded),
              suffixIcon: IconButton(
                tooltip: _obscurePassword ? 'Show password' : 'Hide password',
                onPressed: () {
                  setState(() => _obscurePassword = !_obscurePassword);
                },
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            key: const ValueKey<String>('auth_submit_button'),
            onPressed: _isBusy ? null : _handleFinishPasswordReset,
            child: _isBusy
                ? const _BusyButtonContent(label: 'Updating password…')
                : const Text('Update Password'),
          ),
        ] else ...<Widget>[
          const SizedBox(height: 16),
          FilledButton(
            key: const ValueKey<String>('auth_submit_button'),
            onPressed: _isBusy ? null : _handleStartPasswordReset,
            child: _isBusy
                ? const _BusyButtonContent(label: 'Sending reset code…')
                : const Text('Send Reset Code'),
          ),
        ],
      ],
    );
  }
}

class _ModeSegmentedRow extends StatelessWidget {
  const _ModeSegmentedRow({
    required this.currentMode,
    required this.onSelectMode,
  });

  final AuthMode currentMode;
  final ValueChanged<AuthMode> onSelectMode;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: LexiconColors.warmSand,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: LexiconColors.hairlineRule),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: _ModeTabButton(
              key: const ValueKey<String>('auth_mode_sign_in'),
              label: 'Sign In',
              selected: currentMode == AuthMode.signIn,
              onTap: () => onSelectMode(AuthMode.signIn),
            ),
          ),
          Expanded(
            child: _ModeTabButton(
              key: const ValueKey<String>('auth_mode_sign_up'),
              label: 'Sign Up',
              selected: currentMode == AuthMode.signUp,
              onTap: () => onSelectMode(AuthMode.signUp),
            ),
          ),
          Expanded(
            child: _ModeTabButton(
              key: const ValueKey<String>('auth_mode_reset'),
              label: 'Reset',
              selected: currentMode == AuthMode.resetPassword,
              onTap: () => onSelectMode(AuthMode.resetPassword),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeTabButton extends StatelessWidget {
  const _ModeTabButton({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(9),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: selected ? LexiconColors.paperElevated : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
            boxShadow: selected
                ? <BoxShadow>[
                    BoxShadow(
                      color: LexiconColors.obsidianInk.withValues(alpha: 0.06),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: LexiconTheme.sansStyle(
              fontSize: 13.5,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
              color: selected
                  ? LexiconColors.terracotta
                  : LexiconColors.slateInk,
            ),
          ),
        ),
      ),
    );
  }
}

class _DevConsoleVerificationNotice extends StatelessWidget {
  const _DevConsoleVerificationNotice({
    this.onSignInTap,
    this.onResetTap,
  });

  final VoidCallback? onSignInTap;
  final VoidCallback? onResetTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: LexiconColors.warmSand.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: LexiconColors.antiqueBrass.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'If this email is new, a verification code was logged to the '
            'Serverpod server console (in local dev without SMTP). Already '
            'have an account?',
            style: LexiconTheme.sansStyle(
              fontSize: 12.5,
              color: LexiconColors.obsidianInk,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: <Widget>[
              TextButton(
                key: const ValueKey<String>('auth_notice_sign_in_button'),
                onPressed: onSignInTap,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  minimumSize: const Size(0, 32),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text('Sign In'),
              ),
              TextButton(
                key: const ValueKey<String>('auth_notice_reset_button'),
                onPressed: onResetTap,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  minimumSize: const Size(0, 32),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text('Forgot / Reset Password'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NoticeBanner extends StatelessWidget {
  const _NoticeBanner({
    required this.message,
    required this.isError,
  });

  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final accent = isError
        ? LexiconColors.errorCrimson
        : LexiconColors.emeraldSage;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            isError
                ? Icons.error_outline_rounded
                : Icons.check_circle_outline_rounded,
            size: 18,
            color: accent,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: LexiconTheme.sansStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: LexiconColors.obsidianInk,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BusyButtonContent extends StatelessWidget {
  const _BusyButtonContent({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        const SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: LexiconColors.paperElevated,
          ),
        ),
        const SizedBox(width: 10),
        Text(label),
      ],
    );
  }
}
