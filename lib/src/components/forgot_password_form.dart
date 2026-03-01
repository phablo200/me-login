import 'package:flashcard_ds/external.dart';
import 'package:flutter/material.dart';

import 'package:me_login/l10n/app_localizations.dart';
import 'package:me_login/src/components/input_login_widget.dart';

class ForgotPasswordForm extends StatefulWidget {
  final void Function(String email) onSendEmail;
  final bool isSending;

  const ForgotPasswordForm({
    super.key,
    required this.onSendEmail,
    required this.isSending,
  });

  @override
  State<ForgotPasswordForm> createState() => _ForgotPasswordFormState();
}

class _ForgotPasswordFormState extends State<ForgotPasswordForm> {
  String? inputLoginValue;
  final _formKey = GlobalKey<FormState>();

  void _changeEmail(String? value) => inputLoginValue = value;

  @override
  Widget build(BuildContext context) {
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
            onChanged: _changeEmail,
            validator: (value) {
              if (value == null || value.isEmpty) return l10n.emailRequired;
              if (!value.contains('@') || !value.contains('.')) return l10n.emailInvalid;
              return null;
            },
          ),
          const SizedBox(height: DSAppSpacing.sm),
          DSElevatedButton(
            onPressed: () {
              if (_formKey.currentState!.validate()) widget.onSendEmail(inputLoginValue!);
            },
            text: l10n.send,
            isLoading: widget.isSending,
          ),
        ],
      ),
    );
  }
}
