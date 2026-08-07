import 'package:aero_messenger/core/utils/identifiers.dart';

enum RegistrationError { username, email, password, passwordMismatch, terms }

List<RegistrationError> validateRegistration(
    {required String username,
    required String email,
    required String password,
    required String confirmation,
    required bool acceptedTerms}) {
  final errors = <RegistrationError>[];
  if (!isValidUsername(username)) errors.add(RegistrationError.username);
  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email.trim()))
    errors.add(RegistrationError.email);
  if (password.length < 8) errors.add(RegistrationError.password);
  if (password != confirmation) errors.add(RegistrationError.passwordMismatch);
  if (!acceptedTerms) errors.add(RegistrationError.terms);
  return errors;
}
