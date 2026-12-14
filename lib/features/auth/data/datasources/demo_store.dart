import 'dart:convert';
import 'dart:typed_data';

import 'package:shared_preferences/shared_preferences.dart';

/// One demo account, stored as JSON so a page reload does not lose it.
class DemoAccount {
  const DemoAccount({required this.password, required this.displayName});

  final String password;
  final String displayName;

  Map<String, dynamic> toJson() => {
        'password': password,
        'display_name': displayName,
      };

  factory DemoAccount.fromJson(Map<String, dynamic> json) => DemoAccount(
        password: json['password'] as String? ?? '',
        displayName: json['display_name'] as String? ?? 'TalentLink learner',
      );
}

/// Small key/value store behind the demo backend. On the web it uses the
/// browser's local storage, so the account, the picked photo and the last
/// session survive a refresh instead of vanishing like an unsaved upload.
class DemoStore {
  DemoStore(this._prefs);

  static const String _accountsKey = 'talentlink.demo.accounts';
  static const String _sessionKey = 'talentlink.demo.session';
  static const String _photoPrefix = 'talentlink.demo.photo.';
  static const String _progressPrefix = 'talentlink.demo.progress.';

  final SharedPreferences _prefs;

  static Future<DemoStore> open() async =>
      DemoStore(await SharedPreferences.getInstance());

  Map<String, DemoAccount> accounts() {
    final raw = _prefs.getString(_accountsKey);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map(
        (email, value) => MapEntry(
          email,
          DemoAccount.fromJson(value as Map<String, dynamic>),
        ),
      );
    } catch (_) {
      return {};
    }
  }

  Future<void> saveAccounts(Map<String, DemoAccount> accounts) => _prefs.setString(
        _accountsKey,
        jsonEncode(accounts.map((email, account) => MapEntry(email, account.toJson()))),
      );

  String? sessionEmail() => _prefs.getString(_sessionKey);

  Future<void> saveSession(String? email) async {
    if (email == null) {
      await _prefs.remove(_sessionKey);
      return;
    }
    await _prefs.setString(_sessionKey, email);
  }

  Uint8List? photo(String email) {
    final raw = _prefs.getString('$_photoPrefix$email');
    if (raw == null || raw.isEmpty) return null;
    try {
      return base64Decode(raw);
    } catch (_) {
      return null;
    }
  }

  Future<void> savePhoto(String email, Uint8List? bytes) async {
    if (bytes == null || bytes.isEmpty) {
      await _prefs.remove('$_photoPrefix$email');
      return;
    }
    await _prefs.setString('$_photoPrefix$email', base64Encode(bytes));
  }

  /// Completed modules for one learner, as moduleId -> ISO completion time.
  /// Keyed by user id so two accounts on the same browser never share progress.
  Map<String, String> progress(String userId) {
    final raw = _prefs.getString('$_progressPrefix$userId');
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map((key, value) => MapEntry(key, value as String));
    } catch (_) {
      return {};
    }
  }

  Future<void> saveProgress(String userId, Map<String, String> values) =>
      _prefs.setString('$_progressPrefix$userId', jsonEncode(values));
}
