import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../model/models.dart';

/// The only place that keeps anything on the phone for the Flutter side. Keystore / Keychain backed.
class Vault {
  const Vault([
    this._storage = const FlutterSecureStorage(
      iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock_this_device),
    ),
  ]);

  final FlutterSecureStorage _storage;

  Future<String?> get accessToken => _storage.read(key: 'access');
  Future<String?> get refreshToken => _storage.read(key: 'refresh');

  Future<void> saveTokens(Json tokens) async {
    await _storage.write(key: 'access', value: tokens['accessToken'] as String);
    await _storage.write(key: 'refresh', value: tokens['refreshToken'] as String);
  }

  /// Last pair seen, so the app can open without a connection.
  Future<Json?> get cachedPair => _json('pair');
  Future<void> cachePair(Json? pair) => _write('pair', pair);

  Future<Json?> get cachedProfile => _json('profile');
  Future<void> cacheProfile(Json? profile) => _write('profile', profile);

  /// The character someone tried out before signing in. `inside` while they are still looking around.
  Future<Json?> get guest => _json('guest');
  Future<void> saveGuest(Json? guest) => _write('guest', guest);

  /// How Moly looks on this phone, for each account that used it. Never sent anywhere.
  Future<Json?> get appearances => _json('appearance');
  Future<void> saveAppearances(Json all) => _write('appearance', all);

  /// Which terms this account agreed to on this phone, and when.
  Future<Json?> get agreement => _json('agreement');
  Future<void> saveAgreement(String version, DateTime at) =>
      _write('agreement', {'version': version, 'at': at.toUtc().toIso8601String()});

  /// The last answer about the plan, so a paid look survives a start without a connection.
  Future<Json?> get cachedAccess => _json('access-level');
  Future<void> cacheAccess(Json? access) => _write('access-level', access);

  /// Something is being bought, and the server may not know how it ended.
  Future<String?> get openSale => _storage.read(key: 'open-sale');
  Future<void> saveOpenSale(String? how) => _storage.write(key: 'open-sale', value: how);

  /// The last answer about the wallet, to look at without a connection.
  Future<Json?> get cachedHearts => _json('hearts');
  Future<void> cacheHearts(Json? hearts) => _write('hearts', hearts);

  /// The last day that greeted someone with their streak. It does so once.
  Future<String?> get greeted => _storage.read(key: 'greeted');
  Future<void> saveGreeted(String day) => _storage.write(key: 'greeted', value: day);

  /// Set where people are asked before they see ads, so that they can answer differently later.
  Future<bool> get adChoices async => await _storage.read(key: 'ad-choices') != null;
  Future<void> saveAdChoices() => _storage.write(key: 'ad-choices', value: 'yes');

  /// A disconnection asked for while offline. It is repeated until the server has it.
  Future<String?> get pendingDisconnect => _storage.read(key: 'disconnect');
  Future<void> savePendingDisconnect(String? pairId) => _storage.write(key: 'disconnect', value: pairId);

  /// Whether the short guide is still to come. Null while nobody new was here. It belongs to the phone, not to an account.
  Future<bool?> get guideDue async => switch (await _storage.read(key: 'guide')) {
    null => null,
    final kept => kept == 'due',
  };
  Future<void> saveGuideDue(bool due) => _storage.write(key: 'guide', value: due ? 'due' : 'seen');

  /// Moly has asked whether it may show notifications. It does so once on a phone.
  Future<bool> get askedForNotices async => await _storage.read(key: 'asked-notices') != null;
  Future<void> saveAskedForNotices() => _storage.write(key: 'asked-notices', value: 'yes');

  /// The language chosen for Moly. Null follows the phone. It belongs to the phone, not to an account.
  Future<String?> get language => _storage.read(key: 'language');
  Future<void> saveLanguage(String? language) => _storage.write(key: 'language', value: language);

  /// The partner's gesture that somebody doesn't want to see any more on this phone.
  Future<String?> get putAway => _storage.read(key: 'put-away');
  Future<void> savePutAway(String gesture) => _storage.write(key: 'put-away', value: gesture);

  /// Forgets the account. A pending disconnection survives, so that it is finished after the next sign-in.
  Future<void> clear() async {
    for (final key in [
      'access',
      'refresh',
      'pair',
      'profile',
      'access-level',
      'agreement',
      'put-away',
      'hearts',
      'open-sale',
    ]) {
      await _storage.delete(key: key);
    }
  }

  Future<Json?> _json(String key) async {
    final text = await _storage.read(key: key);
    return text == null ? null : jsonDecode(text) as Json;
  }

  Future<void> _write(String key, Json? value) =>
      _storage.write(key: key, value: value == null ? null : jsonEncode(value));
}

final vaultProvider = Provider((ref) => const Vault());
