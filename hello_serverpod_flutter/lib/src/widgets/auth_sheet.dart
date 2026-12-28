import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

/// Verified Serverpod 4.2.0 `ServerpodCloudEmailIdpConfig` default code lengths.
const int kOtpLoginCodeLength = 6; // numeric digits (defaultOtpVerificationCodeGenerator)
const int kRegistrationCodeLength = 8; // lowercase alphanumeric (defaultVerificationCodeGenerator)
const int kPasswordResetCodeLength = 8; // lowercase alphanumeric (defaultVerificationCodeGenerator)

/// Opens a modal editorial authentication dialog for signing in, creating an
/// account, resetting a password, or launching Judge / Explorer Demo Mode.
///
/// Returns `true` if real authentication OR Demo Mode activation succeeded.
Future<bool> showAuthDialog(
  BuildContext context,
  VocabularyRepository repository, {
  AuthMode initialMode = AuthMode.signUp,
  String? subtitle,
}) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: true,
    builder: (dialogContext) {
      return Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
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

/// Embeddable editorial Sign-In / Sign-Up / Reset Password / Demo Mode panel.
///
/// Supports:
/// - Email + Password sign-in
/// - Passwordless 6-digit Email OTP sign-in (and OTP account creation)
/// - Email + 8-char verification code + Password registration
/// - Email + 8-char reset code password reset with automatic sign-in
/// - One-click isolated local **Explore Demo Mode** for hackathon judges
class AuthPanel extends StatefulWidget {
  const AuthPanel({
    super.key,
    required this.repository,
    this.initialMode = AuthMode.signUp,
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
  bool _signInWithOtp = false;
  bool _showRealAuthWhileDemo = false;

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _codeController = TextEditingController();

  bool _isBusy = false;
  bool _obscurePassword = true;
  String? _errorMessage;
  String? _infoMessage;

  UuidValue? _accountRequestId;
  String? _registrationToken;

  UuidValue? _otpRequestId;

  UuidValue? _passwordResetRequestId;
  String? _resetToken;

  Timer? _resendTimer;
  int _resendCooldownSeconds = 0;

  bool get _showDevConsoleHint =>
      kDebugMode || widget.repository.isLocalDevServer;

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    _emailController.dispose();
    _passwordController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  void _startResendCooldown() {
    _resendTimer?.cancel();
    setState(() => _resendCooldownSeconds = 30);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendCooldownSeconds <= 1) {
        timer.cancel();
        setState(() => _resendCooldownSeconds = 0);
      } else {
        setState(() => _resendCooldownSeconds -= 1);
      }
    });
  }

  void _switchMode(
    AuthMode nextMode, {
    String? infoMessage,
    bool preserveEmail = true,
    bool useOtp = false,
  }) {
    _resendTimer?.cancel();
    setState(() {
      _mode = nextMode;
      _signInWithOtp = useOtp;
      _errorMessage = null;
      _infoMessage = infoMessage;
      _isBusy = false;
      _resendCooldownSeconds = 0;
      _passwordController.clear();
      _codeController.clear();
      _accountRequestId = null;
      _registrationToken = null;
      _otpRequestId = null;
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

  void _handleEnterDemoMode() {
    widget.repository.enterDemoMode();
    widget.onAuthenticated?.call();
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
      setState(() {
        _isBusy = false;
        _showRealAuthWhileDemo = false;
      });
      widget.onAuthenticated?.call();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isBusy = false;
        _errorMessage = formatFriendlyError(e);
      });
    }
  }

  Future<void> _handleStartOtpLogin() async {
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
      final requestId = await widget.repository.startOtpLogin(email);
      if (!mounted) return;
      setState(() {
        _isBusy = false;
        _otpRequestId = requestId;
        _codeController.clear();
      });
      _startResendCooldown();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isBusy = false;
        _errorMessage = formatFriendlyError(e);
      });
    }
  }

  Future<void> _handleVerifyOtpLogin() async {
    final requestId = _otpRequestId;
    if (requestId == null) {
      await _handleStartOtpLogin();
      return;
    }

    final code = _codeController.text.trim();
    if (code.length != kOtpLoginCodeLength) {
      setState(
        () => _errorMessage =
            'Please enter the $kOtpLoginCodeLength-digit verification code.',
      );
      return;
    }

    setState(() {
      _isBusy = true;
      _errorMessage = null;
      _infoMessage = null;
    });

    try {
      final verification = await widget.repository.verifyOtpLoginCode(
        otpLoginRequestId: requestId,
        verificationCode: code,
      );
      if (verification.accountExists) {
        await widget.repository.finishOtpLogin(
          otpLoginToken: verification.token,
        );
      } else {
        await widget.repository.finishOtpRegistration(
          otpLoginToken: verification.token,
        );
      }
      if (!mounted) return;
      setState(() {
        _isBusy = false;
        _showRealAuthWhileDemo = false;
      });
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
      _startResendCooldown();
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

    if (_registrationToken == null && code.length != kRegistrationCodeLength) {
      setState(
        () => _errorMessage =
            'Please enter the $kRegistrationCodeLength-character verification code.',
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
      setState(() {
        _isBusy = false;
        _showRealAuthWhileDemo = false;
      });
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
      _startResendCooldown();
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

    final email = _emailController.text.trim();
    final code = _codeController.text.trim();
    final newPassword = _passwordController.text;

    if (_resetToken == null && code.length != kPasswordResetCodeLength) {
      setState(
        () => _errorMessage =
            'Please enter the $kPasswordResetCodeLength-character reset code.',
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

      // Automatically sign in with the newly updated password.
      try {
        await widget.repository.login(email: email, password: newPassword);
        if (!mounted) return;
        setState(() {
          _isBusy = false;
          _showRealAuthWhileDemo = false;
        });
        widget.onAuthenticated?.call();
      } catch (_) {
        if (!mounted) return;
        _switchMode(
          AuthMode.signIn,
          infoMessage: 'Password updated. Sign in with your new password.',
        );
      }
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
        if (widget.repository.isDemoMode && !_showRealAuthWhileDemo) {
          return _buildDemoActiveSummary(context);
        }

        if (widget.repository.isAuthenticated &&
            !widget.repository.isDemoMode) {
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
              AuthMode.signIn =>
                _signInWithOtp
                    ? _buildOtpSignInForm(context)
                    : _buildSignInForm(context),
              AuthMode.signUp => _buildSignUpForm(context),
              AuthMode.resetPassword => _buildResetPasswordForm(context),
            },
            if (!widget.repository.isDemoMode) ...<Widget>[
              const SizedBox(height: 18),
              _OrDivider(),
              const SizedBox(height: 14),
              _DemoModeCard(onStartDemo: _handleEnterDemoMode),
            ],
          ],
        );
      },
    );
  }

  Widget _buildDemoActiveSummary(BuildContext context) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: palette.highlightBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: palette.highlightBorder),
              ),
              child: Icon(
                Icons.auto_awesome_rounded,
                color: palette.sparkle,
                size: 22,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Demo Mode Active',
                    style: LexiconTheme.serifStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: palette.headingInk,
                    ),
                  ),
                  Text(
                    'Temporary preview data — never alters real accounts.',
                    style: LexiconTheme.sansStyle(
                      fontSize: 12.5,
                      color: palette.bodyInk,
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
        Wrap(
          spacing: 10,
          runSpacing: 10,
          alignment: WrapAlignment.end,
          children: <Widget>[
            OutlinedButton.icon(
              key: const ValueKey<String>('auth_exit_demo_button'),
              onPressed: () {
                widget.repository.exitDemoMode();
                widget.onCancel?.call();
              },
              icon: const Icon(Icons.logout_rounded, size: 17),
              label: const Text('Exit Demo'),
            ),
            FilledButton.icon(
              key: const ValueKey<String>('auth_demo_sign_in_button'),
              onPressed: () {
                setState(() => _showRealAuthWhileDemo = true);
              },
              icon: const Icon(Icons.mail_outline_rounded, size: 17),
              label: const Text('Sign In with Email'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSignedInSummary(BuildContext context) {
    final palette = context.palette;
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
                color: palette.successBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.verified_user_rounded,
                color: palette.successFg,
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
                      color: palette.headingInk,
                    ),
                  ),
                  if (email != null && email.isNotEmpty)
                    Text(
                      email,
                      style: LexiconTheme.monoStyle(
                        fontSize: 12.5,
                        color: palette.mutedInk,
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
                backgroundColor: palette.headingInk,
                foregroundColor: palette.surface,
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
      AuthMode.signIn =>
        _signInWithOtp ? 'Sign in with email code' : 'Welcome back',
      AuthMode.signUp => 'Start your $appName journal',
      AuthMode.resetPassword => 'Reset your password',
    };
    final subtitle =
        widget.subtitle ??
        switch (_mode) {
          AuthMode.signIn =>
            _signInWithOtp
                ? 'We will email a 6-digit one-time code to your inbox.'
                : 'Sign in to save words, personal notes, discovery history, and quiz streaks.',
          AuthMode.signUp =>
            'Create an account with an email verification code to sync your personal vault.',
          AuthMode.resetPassword =>
            'Verify your email with an 8-character code to set a new password.',
        };

    final palette = context.palette;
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
                  color: palette.isMonochrome
                      ? palette.mutedInk
                      : LexiconColors.cobalt,
                  letterSpacing: 0.7,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                title,
                style: LexiconTheme.serifStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w600,
                  color: palette.headingInk,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: LexiconTheme.sansStyle(
                  fontSize: 13.5,
                  color: palette.mutedInk,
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
            icon: Icon(
              Icons.close_rounded,
              color: palette.mutedInk,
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
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          runSpacing: 4,
          children: <Widget>[
            TextButton(
              key: const ValueKey<String>('auth_use_otp_button'),
              onPressed: _isBusy
                  ? null
                  : () => _switchMode(AuthMode.signIn, useOtp: true),
              child: const Text('Use one-time email code'),
            ),
            TextButton(
              onPressed: _isBusy
                  ? null
                  : () => _switchMode(AuthMode.resetPassword),
              child: const Text('Forgot password?'),
            ),
          ],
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

  Widget _buildOtpSignInForm(BuildContext context) {
    final awaitingCode = _otpRequestId != null;
    final email = _emailController.text.trim();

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
          onSubmitted: awaitingCode ? null : (_) => _handleStartOtpLogin(),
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
                            _resendTimer?.cancel();
                            setState(() {
                              _otpRequestId = null;
                              _resendCooldownSeconds = 0;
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
          _CodeSentHelperBanner(
            email: email,
            showDevConsoleHint: _showDevConsoleHint,
          ),
          const SizedBox(height: 14),
          TextField(
            key: const ValueKey<String>('auth_code_input'),
            controller: _codeController,
            enabled: !_isBusy,
            keyboardType: TextInputType.number,
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(kOtpLoginCodeLength),
            ],
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _handleVerifyOtpLogin(),
            decoration: const InputDecoration(
              labelText: '6-digit email code',
              hintText: '000000',
              prefixIcon: Icon(Icons.pin_outlined),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            key: const ValueKey<String>('auth_submit_button'),
            onPressed: _isBusy ? null : _handleVerifyOtpLogin,
            child: _isBusy
                ? const _BusyButtonContent(label: 'Verifying code…')
                : const Text('Verify & Sign In'),
          ),
          const SizedBox(height: 8),
          _ResendCodeButton(
            isBusy: _isBusy,
            cooldownSeconds: _resendCooldownSeconds,
            onResend: _handleStartOtpLogin,
          ),
        ] else ...<Widget>[
          const SizedBox(height: 14),
          FilledButton(
            key: const ValueKey<String>('auth_submit_button'),
            onPressed: _isBusy ? null : _handleStartOtpLogin,
            child: _isBusy
                ? const _BusyButtonContent(label: 'Sending code…')
                : const Text('Send 6-Digit Code'),
          ),
        ],
        const SizedBox(height: 6),
        Center(
          child: TextButton(
            onPressed: _isBusy
                ? null
                : () => _switchMode(AuthMode.signIn, useOtp: false),
            child: const Text('Sign in with password instead'),
          ),
        ),
      ],
    );
  }

  Widget _buildSignUpForm(BuildContext context) {
    final awaitingCode = _accountRequestId != null;
    final email = _emailController.text.trim();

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
                            _resendTimer?.cancel();
                            setState(() {
                              _accountRequestId = null;
                              _registrationToken = null;
                              _resendCooldownSeconds = 0;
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
          _CodeSentHelperBanner(
            email: email,
            showDevConsoleHint: _showDevConsoleHint,
            extraHint: 'Already have an account? Switch to Sign In or Reset.',
          ),
          const SizedBox(height: 14),
          TextField(
            key: const ValueKey<String>('auth_code_input'),
            controller: _codeController,
            enabled: !_isBusy && _registrationToken == null,
            inputFormatters: <TextInputFormatter>[
              LengthLimitingTextInputFormatter(kRegistrationCodeLength),
            ],
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: 'Verification code ($kRegistrationCodeLength chars)',
              hintText: '8-character code from email',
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
          _ResendCodeButton(
            isBusy: _isBusy,
            cooldownSeconds: _resendCooldownSeconds,
            onResend: _handleStartRegistration,
          ),
        ] else ...<Widget>[
          if (_showDevConsoleHint) ...<Widget>[
            const SizedBox(height: 12),
            Text(
              'Local dev mode: verification codes are logged to the Serverpod '
              'server console instead of sending email.',
              style: LexiconTheme.sansStyle(
                fontSize: 12,
                color: LexiconColors.slateInk,
                height: 1.4,
              ),
            ),
          ],
          const SizedBox(height: 16),
          FilledButton(
            key: const ValueKey<String>('auth_submit_button'),
            onPressed: _isBusy ? null : _handleStartRegistration,
            child: _isBusy
                ? const _BusyButtonContent(label: 'Sending code…')
                : const Text('Send Verification Code on Email'),
          ),
        ],
      ],
    );
  }

  Widget _buildResetPasswordForm(BuildContext context) {
    final awaitingCode = _passwordResetRequestId != null;
    final email = _emailController.text.trim();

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
                            _resendTimer?.cancel();
                            setState(() {
                              _passwordResetRequestId = null;
                              _resetToken = null;
                              _resendCooldownSeconds = 0;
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
          _CodeSentHelperBanner(
            email: email,
            showDevConsoleHint: _showDevConsoleHint,
            extraHint: 'Only sent if an account exists for this email.',
          ),
          const SizedBox(height: 14),
          TextField(
            key: const ValueKey<String>('auth_code_input'),
            controller: _codeController,
            enabled: !_isBusy && _resetToken == null,
            inputFormatters: <TextInputFormatter>[
              LengthLimitingTextInputFormatter(kPasswordResetCodeLength),
            ],
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: 'Reset code ($kPasswordResetCodeLength chars)',
              hintText: '8-character code from email',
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
                : const Text('Update Password & Sign In'),
          ),
          const SizedBox(height: 8),
          _ResendCodeButton(
            isBusy: _isBusy,
            cooldownSeconds: _resendCooldownSeconds,
            onResend: _handleStartPasswordReset,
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

class _OrDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      children: <Widget>[
        Expanded(child: Divider(color: palette.divider, height: 1)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            'OR',
            style: LexiconTheme.monoStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: palette.mutedInk,
              letterSpacing: 0.8,
            ),
          ),
        ),
        Expanded(child: Divider(color: palette.divider, height: 1)),
      ],
    );
  }
}

class _DemoModeCard extends StatelessWidget {
  const _DemoModeCard({required this.onStartDemo});

  final VoidCallback onStartDemo;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = palette.isMonochrome;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF221D11) : LexiconColors.buttercream,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? const Color(0xFF6B5825) : const Color(0xFFE5A93C),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                Icons.auto_awesome_rounded,
                size: 14,
                color: isDark
                    ? const Color(0xFFE35B49)
                    : LexiconColors.vermilion,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'QUICK PREVIEW · NO LOGIN REQUIRED',
                  style: LexiconTheme.monoStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: isDark
                        ? const Color(0xFFF8E8AA)
                        : LexiconColors.obsidianInk,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Just reviewing or exploring $appName? Jump straight into an '
            'interactive preview with sample saved words and history — no email needed.',
            style: LexiconTheme.sansStyle(
              fontSize: 12.8,
              color: isDark
                  ? const Color(0xFFE8D89E)
                  : LexiconColors.wotdBodyInk,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 12),
          _ExploreDemoCtaButton(
            onPressed: onStartDemo,
            isDark: isDark,
          ),
          const SizedBox(height: 8),
          Text(
            'Uses temporary session data. Sign in anytime to save permanently.',
            textAlign: TextAlign.center,
            style: LexiconTheme.sansStyle(
              fontSize: 11,
              color: palette.mutedInk,
            ),
          ),
        ],
      ),
    );
  }
}

class _ExploreDemoCtaButton extends StatefulWidget {
  const _ExploreDemoCtaButton({
    required this.onPressed,
    required this.isDark,
  });

  final VoidCallback onPressed;
  final bool isDark;

  @override
  State<_ExploreDemoCtaButton> createState() => _ExploreDemoCtaButtonState();
}

class _ExploreDemoCtaButtonState extends State<_ExploreDemoCtaButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final baseColor = widget.isDark
        ? const Color(0xFFE35B49)
        : const Color(0xFFD94E3B);
    final hoverColor = widget.isDark
        ? const Color(0xFFC94938)
        : const Color(0xFFC03F2E);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: disableAnimations
            ? Duration.zero
            : const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        transform: Matrix4.identity()
          ..translateByDouble(
            0.0,
            (_hovered && !disableAnimations) ? -1.5 : 0.0,
            0.0,
            1.0,
          )
          ..scaleByDouble(
            (_hovered && !disableAnimations) ? 1.02 : 1.0,
            (_hovered && !disableAnimations) ? 1.02 : 1.0,
            1.0,
            1.0,
          ),
        transformAlignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: const Color(0x4DD94E3B),
              blurRadius: _hovered ? 16 : 10,
              offset: Offset(0, _hovered ? 6 : 4),
            ),
          ],
        ),
        child: FilledButton.icon(
          key: const ValueKey<String>('auth_explore_demo_button'),
          onPressed: widget.onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: _hovered ? hoverColor : baseColor,
            foregroundColor: Colors.white,
            elevation: 0,
            textStyle: LexiconTheme.sansStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          icon: const Icon(Icons.explore_rounded, size: 17),
          label: const Text('Explore Demo Mode'),
        ),
      ),
    );
  }
}

class _CodeSentHelperBanner extends StatelessWidget {
  const _CodeSentHelperBanner({
    required this.email,
    required this.showDevConsoleHint,
    this.extraHint,
  });

  final String email;
  final bool showDevConsoleHint;
  final String? extraHint;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final target = email.isEmpty ? 'your email address' : email;
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: palette.highlightBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.highlightBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'We sent a code to $target. Check your inbox as well as Spam or Promotions.',
            style: LexiconTheme.sansStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: palette.highlightFg,
              height: 1.42,
            ),
          ),
          if (extraHint != null) ...<Widget>[
            const SizedBox(height: 4),
            Text(
              extraHint!,
              style: LexiconTheme.sansStyle(
                fontSize: 11.8,
                color: palette.highlightBodyFg,
              ),
            ),
          ],
          if (showDevConsoleHint) ...<Widget>[
            const SizedBox(height: 6),
            Text(
              'Local dev server: check your Serverpod terminal alert for the code.',
              style: LexiconTheme.monoStyle(
                fontSize: 10.5,
                color: palette.isMonochrome
                    ? palette.headingInk
                    : LexiconColors.cobalt,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ResendCodeButton extends StatelessWidget {
  const _ResendCodeButton({
    required this.isBusy,
    required this.cooldownSeconds,
    required this.onResend,
  });

  final bool isBusy;
  final int cooldownSeconds;
  final VoidCallback onResend;

  @override
  Widget build(BuildContext context) {
    final canResend = !isBusy && cooldownSeconds <= 0;
    return TextButton(
      onPressed: canResend ? onResend : null,
      child: Text(
        cooldownSeconds > 0
            ? 'Resend code in ${cooldownSeconds}s'
            : 'Resend verification code',
      ),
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
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: palette.chipSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.border),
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
    final palette = context.palette;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(9),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: selected ? palette.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
            boxShadow: selected
                ? <BoxShadow>[
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: palette.isMonochrome ? 0.32 : 0.06,
                      ),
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
                  ? (palette.isMonochrome
                        ? palette.headingInk
                        : LexiconColors.cobalt)
                  : palette.mutedInk,
            ),
          ),
        ),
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
    final palette = context.palette;
    final accent = isError ? palette.errorFg : palette.successFg;
    final bg = isError ? palette.errorBg : palette.successBg;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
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
                color: palette.headingInk,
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
        SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: context.palette.onAccent,
          ),
        ),
        const SizedBox(width: 10),
        Text(label),
      ],
    );
  }
}
