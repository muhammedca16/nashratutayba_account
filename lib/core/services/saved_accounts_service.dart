import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class SavedAccount {
  final String uid;
  final String name;
  final String email;
  final String logoUrl;

  const SavedAccount({
    required this.uid,
    required this.name,
    required this.email,
    this.logoUrl = '',
  });

  factory SavedAccount.fromJson(Map<String, dynamic> json) {
    return SavedAccount(
      uid: json['uid'] as String? ?? '',
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      logoUrl: json['logoUrl'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'logoUrl': logoUrl,
    };
  }
}

class SavedAccountsService {
  static const _key = 'saved_institution_accounts';

  Future<List<SavedAccount>> getAccounts() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return [];

    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((e) => SavedAccount.fromJson(e as Map<String, dynamic>))
          .where((a) => a.uid.isNotEmpty && a.email.isNotEmpty)
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> upsertAccount(SavedAccount account) async {
    if (account.uid.isEmpty || account.email.isEmpty) return;

    final accounts = await getAccounts();
    accounts.removeWhere((a) => a.uid == account.uid || a.email == account.email);
    accounts.insert(0, account);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(accounts.map((a) => a.toJson()).toList()),
    );
  }

  Future<void> removeAccount(String uid) async {
    final accounts = await getAccounts();
    accounts.removeWhere((a) => a.uid == uid);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(accounts.map((a) => a.toJson()).toList()),
    );
  }
}

