import 'package:flashcard_ds/external.dart';
import 'package:flutter/material.dart';

import 'package:me_login/l10n/app_localizations.dart';
import 'package:me_login/src/components/input_login_widget.dart';

class SigninForm extends StatefulWidget {
  final void Function() onForgetPassword;
  final void Function({
    required String login,
    required String password,
    required bool rememberMe,
  }) onLogin;
  final bool isSending;
  final String? initialEmail;
  final String? initialPassword;
  final bool initialRememberMe;

  const SigninForm({
    super.key,
    required this.onForgetPassword,
    required this.onLogin,
    required this.isSending,
    this.initialEmail,
    this.initialPassword,
    this.initialRememberMe = false,
  });

  @override
  State<SigninForm> createState() => _SigninFormState();
}

class _SigninFormState extends State<SigninForm> {
  late String? inputLoginValue;
  late String? inputPasswordValue;
  final _formKey = GlobalKey<FormState>();
  bool _isPasswordVisible = false;
  bool _rememberMe = false;

  @override
  void initState() {
    super.initState();
    inputLoginValue = widget.initialEmail;
    inputPasswordValue = widget.initialPassword;
    _rememberMe = widget.initialRememberMe;
  }

  void _changeLogin(String? value) => inputLoginValue = value;
  void _changePassword(String? value) => inputPasswordValue = value;

  void _submitLogin() {
    if (widget.isSending) {
      return;
    }
    _login(inputLoginValue, inputPasswordValue);
  }

  @override
  void didUpdateWidget(SigninForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialEmail != widget.initialEmail) {
      setState(() {
        inputLoginValue = widget.initialEmail;
      });
    }
    if (oldWidget.initialPassword != widget.initialPassword) {
      setState(() {
        inputPasswordValue = widget.initialPassword;
      });
    }
    if (oldWidget.initialRememberMe != widget.initialRememberMe) {
      setState(() {
        _rememberMe = widget.initialRememberMe;
      });
    }
  }

  void _login(String? email, String? password) {
    if (_formKey.currentState!.validate()) {
      widget.onLogin(
        login: email!,
        password: password!,
        rememberMe: _rememberMe,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          InputLoginWidget(
            label: l10n.emailAddress,
            placeholder: l10n.enterYourEmail,
            icon: Icons.account_box,
            initialValue: inputLoginValue,
            onChanged: _changeLogin,
            validator: (value) {
              if (value == null || value.isEmpty) return l10n.emailRequired;
              if (!value.contains('@') || !value.contains('.'))
                return l10n.emailInvalid;
              return null;
            },
          ),
          const SizedBox(height: DSAppSpacing.md),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.password,
                    style:
                        theme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  DSLink(
                    text: l10n.forgotPassword,
                    onTap: widget.onForgetPassword,
                  ),
                ],
              ),
              const SizedBox(height: DSAppSpacing.xxs),
              Stack(
                alignment: Alignment.centerRight,
                children: [
                  DSInputText(
                    initialValue: inputPasswordValue,
                    placeholder: l10n.enterYourPassword,
                    onChanged: _changePassword,
                    isPassword: !_isPasswordVisible,
                    onFieldSubmitted: (_) => _submitLogin(),
                    validator: (value) {
                      if (value == null || value.isEmpty)
                        return l10n.passwordRequired;
                      if (value.trim().length < 4)
                        return l10n.passwordMinLength;
                      return null;
                    },
                  ),

                  // Eye Icon
                  Positioned(
                    right: 12,
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _isPasswordVisible = !_isPasswordVisible;
                        });
                      },
                      child: Icon(
                        _isPasswordVisible
                            ? Icons.visibility
                            : Icons.visibility_off,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: DSAppSpacing.sm),
          Row(
            children: [
              Checkbox(
                value: _rememberMe,
                onChanged: (value) {
                  setState(() {
                    _rememberMe = value ?? false;
                  });
                },
              ),
              Text(
                l10n.rememberMe,
                style: theme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: DSAppSpacing.sm),
          DSElevatedButton(
            onPressed: _submitLogin,
            text: l10n.login,
            isLoading: widget.isSending,
          ),
        ],
      ),
    );
  }
}
