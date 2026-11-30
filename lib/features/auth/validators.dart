import '../../l10n/app_localizations.dart';

/// Form validators. Each returns the message to show, or `null` when the
/// value is valid.
class Validators {
  const Validators(this.l10n);

  final AppLocalizations l10n;

  static const minPasswordLength = 8;

  // Something@something.tld, without spaces. Deliberately loose: Firebase
  // checks the address again when the account is created.
  static final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');

  String? name(String? value) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) return l10n.errNameRequired;
    if (name.length < 2) return l10n.errNameTooShort;
    return null;
  }

  String? email(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return l10n.errEmailRequired;
    if (!_email.hasMatch(email)) return l10n.errEmailInvalid;
    return null;
  }

  /// For signing in: only checks that something was typed, since older
  /// accounts may have shorter passwords.
  String? existingPassword(String? value) {
    if (value == null || value.isEmpty) return l10n.errPasswordRequired;
    return null;
  }

  /// For a new account.
  String? newPassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) return l10n.errPasswordRequired;
    if (password.length < minPasswordLength) return l10n.errPasswordTooShort;
    final hasLetter = RegExp(r'\p{L}', unicode: true).hasMatch(password);
    final hasDigit = RegExp(r'\d').hasMatch(password);
    if (!hasLetter || !hasDigit) return l10n.errPasswordWeak;
    return null;
  }

  String? Function(String?) confirmPassword(String Function() password) {
    return (value) {
      if (value == null || value.isEmpty) return l10n.errPasswordRequired;
      if (value != password()) return l10n.errPasswordMismatch;
      return null;
    };
  }
}
