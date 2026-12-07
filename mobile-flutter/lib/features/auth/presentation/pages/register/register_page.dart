import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/features/auth/domain/entities/registration.dart';
import 'package:beninconnect/features/auth/presentation/pages/register/logic/register_controller.dart';
import 'package:beninconnect/features/auth/presentation/pages/register/logic/register_field.dart';
import 'package:beninconnect/features/auth/presentation/pages/register/widgets/register_name_fields.dart';
import 'package:beninconnect/features/auth/presentation/pages/register/widgets/register_terms_section.dart';
import 'package:beninconnect/shared/widgets/app_button.dart';
import 'package:beninconnect/shared/widgets/app_password_field.dart';
import 'package:beninconnect/shared/widgets/app_text_field.dart';
import 'package:beninconnect/shared/widgets/country_city_fields.dart';
import 'package:beninconnect/shared/widgets/form_error_banner.dart';
import 'package:beninconnect/shared/widgets/form_scroll_view.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:beninconnect/shared/widgets/screen_background.dart';
import 'package:beninconnect/shared/widgets/screen_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Création de compte.
class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _email = TextEditingController();
  final _country = TextEditingController();
  final _city = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();

  @override
  void dispose() {
    for (final c in [_firstName, _lastName, _email, _country, _city, _password, _confirmation]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    final registration = Registration(
      firstName: _firstName.text,
      lastName: _lastName.text,
      email: _email.text.trim(),
      country: _country.text,
      city: _city.text,
      password: _password.text,
    );
    final created = await ref
        .read(registerControllerProvider.notifier)
        .submit(registration, confirmation: _confirmation.text);
    if (created && mounted) context.go(AppRoutes.verifyEmailFor(registration.email));
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(registerControllerProvider);
    final controller = ref.read(registerControllerProvider.notifier);

    return Scaffold(
      body: ScreenBackground(
        child: AutofillGroup(
          child: FormScrollView(
            header: const ScreenHeader(
              title: 'Créer un compte',
              subtitle: 'Rejoignez la communauté BéninConnect',
            ),
            children: [
              FormErrorBanner(message: state.formError),
              RegisterNameFields(
                firstNameController: _firstName,
                lastNameController: _lastName,
                firstNameError: state.errorOf(RegisterField.firstName),
                lastNameError: state.errorOf(RegisterField.lastName),
              ),
              AppTextField(
                controller: _email,
                label: 'Adresse email',
                error: state.errorOf(RegisterField.email),
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autocorrect: false,
                autofillHints: const [AutofillHints.email],
              ),
              CountryCityFields(
                countryLabel: 'Pays de résidence',
                countryController: _country,
                cityController: _city,
                countryError: state.errorOf(RegisterField.country),
                cityError: state.errorOf(RegisterField.city),
              ),
              AppPasswordField(
                controller: _password,
                label: 'Mot de passe',
                hint: '8 caractères minimum, lettres et chiffres',
                error: state.errorOf(RegisterField.password),
                isNewPassword: true,
                textInputAction: TextInputAction.next,
              ),
              AppPasswordField(
                controller: _confirmation,
                label: 'Confirmer le mot de passe',
                error: state.errorOf(RegisterField.confirmation),
                isNewPassword: true,
                textInputAction: TextInputAction.done,
              ),
              RegisterTermsSection(
                accepted: state.termsAccepted,
                onChanged: controller.setTermsAccepted,
                error: state.errorOf(RegisterField.terms),
              ),
              AppButton(label: 'Créer mon compte', loading: state.isSubmitting, onPressed: _submit),
              const SizedBox(height: 16),
              const MutedText(
                "Un code de vérification vous sera demandé à l'étape suivante.",
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
