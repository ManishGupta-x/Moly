import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../model/models.dart';
import '../storage/vault.dart';

/// Address of the backend, set at build time with `--dart-define=MOLY_API=https://…`.
/// The default reaches the development machine from an Android emulator.
const apiBaseUrl = String.fromEnvironment('MOLY_API', defaultValue: 'http://10.0.2.2:8080');

/// A refused or failed request. [code] is the server's stable code, or one of the three below.
class ApiFailure implements Exception {
  const ApiFailure(this.code);

  final String code;

  static const offline = 'OFFLINE';

  /// The server was reached and got the request, but its answer didn't come in time. It may well have done what was asked.
  static const slow = 'SLOW';

  /// Never sent by the server: the person is only exploring.
  static const needsPartner = 'NEEDS_PARTNER';

  @override
  String toString() => 'ApiFailure($code)';
}

class ApiClient {
  ApiClient(this._vault, {Dio? dio}) : _dio = dio ?? Dio() {
    if (kReleaseMode && !apiBaseUrl.startsWith('https://')) {
      throw StateError('Release builds need --dart-define=MOLY_API=https://…');
    }
    _dio.options = BaseOptions(
      baseUrl: '$apiBaseUrl/v1',
      connectTimeout: const Duration(seconds: 8),
      sendTimeout: const Duration(seconds: 8),
      receiveTimeout: const Duration(seconds: 8),
      validateStatus: (_) => true,
    );
  }

  final Vault _vault;
  final Dio _dio;
  Future<bool>? _refreshing;

  static final _random = Random.secure();

  /// One per tap. A repeat after a lost answer uses the same key, so it can't count twice.
  static String newKey() => List.generate(16, (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0')).join();

  /// [patience] for what is known to take the server a while. Only then does a late answer fail as [ApiFailure.slow].
  Future<Json> call(
    String method,
    String path, {
    Json? body,
    Map<String, String>? query,
    String? key,
    bool signedIn = true,
    Duration? patience,
  }) async {
    var response = await _send(method, path, body, query, key, signedIn, patience);
    if (signedIn && response.statusCode == 401 && await _refresh()) {
      response = await _send(method, path, body, query, key, signedIn, patience);
    }
    final data = response.data;
    if (response.statusCode! >= 200 && response.statusCode! < 300) return data is Json ? data : const {};
    throw ApiFailure(data is Json ? data['code'] as String? ?? 'INTERNAL_ERROR' : 'INTERNAL_ERROR');
  }

  Future<Response<dynamic>> _send(
    String method,
    String path,
    Json? body,
    Map<String, String>? query,
    String? key,
    bool signedIn, [
    Duration? patience,
  ]) async {
    final token = signedIn ? await _vault.accessToken : null;
    try {
      return await _dio.request<dynamic>(
        path,
        data: body,
        queryParameters: query,
        options: Options(
          method: method,
          receiveTimeout: patience,
          headers: {'Authorization': ?(token == null ? null : 'Bearer $token'), 'Idempotency-Key': ?key},
        ),
      );
    } on DioException catch (failure) {
      final late = patience != null && failure.type == DioExceptionType.receiveTimeout;
      throw ApiFailure(late ? ApiFailure.slow : ApiFailure.offline);
    }
  }

  /// Single flight: parallel requests that find an expired token share one refresh.
  Future<bool> _refresh() => _refreshing ??= _doRefresh().whenComplete(() => _refreshing = null);

  Future<bool> _doRefresh() async {
    final refresh = await _vault.refreshToken;
    if (refresh == null) return false;
    final response = await _send('POST', '/auth/refresh', {'refreshToken': refresh}, null, null, false);
    if (response.statusCode == 401) return false;
    // Any other answer is a passing problem on the server's side and must not sign anyone out.
    if (response.statusCode != 200) throw const ApiFailure(ApiFailure.offline);
    await _vault.saveTokens(response.data as Json);
    return true;
  }
}

final apiProvider = Provider((ref) => ApiClient(ref.watch(vaultProvider)));
