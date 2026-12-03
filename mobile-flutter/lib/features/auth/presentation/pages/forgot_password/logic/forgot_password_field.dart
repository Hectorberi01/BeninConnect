/// Champs validés du mot de passe oublié.
enum ForgotPasswordField { email, code, password, confirmation }

/// Étapes : saisie de l'email, puis code et nouveau mot de passe.
enum ForgotPasswordStep { email, code }
