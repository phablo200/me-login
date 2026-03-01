import 'package:flashcard_ds/external.dart';
import 'package:flutter/material.dart';

import 'package:me_login/l10n/app_localizations.dart';
import 'package:me_login/src/components/input_login_widget.dart';

class SignupForm extends StatefulWidget {
  final void Function({
    required String name,
    required String email,
    required String password,
  }) onSave;
  final bool isSaving;

  const SignupForm({
    super.key,
    required this.onSave,
    required this.isSaving,
  });

  @override
  State<SignupForm> createState() => _SignupFormState();
}

class _SignupFormState extends State<SignupForm> {
  String? _inputEmailValue;
  String? _inputPasswordValue;
  String? _inputNameValue;
  final _formKey = GlobalKey<FormState>();

  void _changeName(String? value) => _inputNameValue = value;
  void _changeEmail(String? value) => _inputEmailValue = value;
  void _changePassword(String? value) => _inputPasswordValue = value;

  void _save() {
    if (_formKey.currentState!.validate()) {
      widget.onSave(
        email: _inputEmailValue!,
        name: _inputNameValue!,
        password: _inputPasswordValue!,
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
            label: l10n.name,
            placeholder: l10n.enterYourFullName,
            icon: Icons.person,
            initialValue: _inputNameValue,
            onChanged: _changeName,
            validator: (value) => null,
          ),
          const SizedBox(height: DSAppSpacing.md),
          InputLoginWidget(
            label: l10n.emailAddress,
            placeholder: l10n.enterYourEmail,
            icon: Icons.account_box,
            initialValue: _inputEmailValue,
            onChanged: _changeEmail,
            validator: (value) {
              if (value == null || value.isEmpty) return l10n.emailRequired;
              if (!value.contains('@') || !value.contains('.')) return l10n.emailInvalid;
              return null;
            },
          ),
          const SizedBox(height: DSAppSpacing.md),
          InputLoginWidget(
            label: l10n.password,
            placeholder: l10n.enterYourPassword,
            icon: Icons.password,
            initialValue: _inputPasswordValue,
            onChanged: _changePassword,
            validator: (value) {
              if (value == null || value.isEmpty) return l10n.passwordRequired;
              if (value.trim().length < 4) return l10n.passwordMinLength;
              return null;
            },
          ),
          const SizedBox(height: DSAppSpacing.md),
          Row(
            children: [
              Checkbox(value: true, onChanged: (value) {}),
              Text(
                l10n.agreeTerms,
                style: theme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: DSAppSpacing.md),
          DSElevatedButton(
            onPressed: _save,
            isLoading: widget.isSaving,
            text: l10n.signUp,
          ),
        ],
      ),
    );
  }
}
