import 'package:beninconnect/shared/widgets/app_checkbox.dart';
import 'package:beninconnect/shared/widgets/text_link.dart';
import 'package:flutter/material.dart';

/// « Rester connecté » et « Mot de passe oublié ? ».
class LoginOptionsRow extends StatelessWidget {
  const LoginOptionsRow({
    super.key,
    required this.rememberMe,
    required this.onRememberMeChanged,
    required this.onForgotPassword,
  });

  final bool rememberMe;
  final ValueChanged<bool> onRememberMeChanged;
  final VoidCallback onForgotPassword;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: AppCheckbox(
            checked: rememberMe,
            onChanged: onRememberMeChanged,
            label: 'Rester connecté',
          ),
        ),
        TextLink(label: 'Mot de passe oublié ?', onTap: onForgotPassword),
      ],
    );
  }
}
