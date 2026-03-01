import 'package:flashcard_ds/external.dart';
import 'package:flutter/material.dart';

import 'package:me_login/l10n/app_localizations.dart';

class DividerLoginWidget extends StatelessWidget {
  final String? text;

  const DividerLoginWidget({super.key, this.text});

  @override
  Widget build(BuildContext context) {
    final label = text ?? AppLocalizations.of(context)!.orContinueWith;
    return DSDivider(label: label);
  }
}
