import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:frontend_flutter/core/network/api_config.dart';
import 'package:frontend_flutter/features/stores/data/models/store_model.dart';
import 'package:frontend_flutter/features/stores/domain/entities/store.dart';

class StoreApiException implements Exception {
  const StoreApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class StoreApi {
  static http.Client? _testClient;
  static final http.Client _defaultClient = http.Client();

  @visibleForTesting
  static set clientForTesting(http.Client? client) {
    _testClient = client;
  }

  static http.Client _resolveClient(http.Client? client) =>
      _testClient ?? client ?? _defaultClient;

  static String backendSlug(String slug) =>
      slug == 'fresh-green' ? 'fresgreen-organic' : slug;

  static bool hasValidImage(StoreData store) {
    final image = store.image.trim();
    if (image.isEmpty) return false;
    final lower = image.toLowerCase();
    if (lower == 'null' || lower == 'none' || lower == 'undefined') {
      return false;
    }
    return true;
  }

  static bool isPublicStatus(String status) =>
      status == 'buka' || status == 'tutup';

  static Future<List<StoreData>> fetchStores({http.Client? client}) async {
    final uri = ApiConfig.uri('/api/stores');
    final http.Response response;
    try {
      response = await _resolveClient(client)
          .get(uri, headers: ApiConfig.jsonHeaders)
          .timeout(const Duration(seconds: 15));
    } on TimeoutException {
      debugPrint('[StoreApi] Timeout GET $uri');
      throw StoreApiException(
        'Permintaan daftar toko ke $uri melebihi batas waktu.',
      );
    } on http.ClientException catch (error) {
      debugPrint('[StoreApi] ClientException GET $uri: $error');
      throw StoreApiException(
        'Tidak dapat terhubung ke $uri: ${error.message}',
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      debugPrint(
        '[StoreApi] HTTP ${response.statusCode} GET $uri: ${response.body}',
      );
      throw _readApiError(response);
    }

    final decoded = _decodeJson(response.body);
    final rawList = decoded is Map<String, dynamic> && decoded['data'] is List
        ? decoded['data']
        : decoded;
    if (rawList is! List) {
      throw const FormatException(
        'Format daftar toko dari server tidak sesuai.',
      );
    }
    return rawList.map((item) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Data toko dari server tidak sesuai.');
      }
      return _parseStore(item);
    }).toList();
  }

  static Future<StoreData> fetchStore(
    String slug, {
    http.Client? client,
  }) async {
    final querySlug = backendSlug(slug);
    final uri = ApiConfig.uri('/api/stores/${Uri.encodeComponent(querySlug)}');
    final http.Response response;
    try {
      response = await _resolveClient(client)
          .get(uri, headers: ApiConfig.jsonHeaders)
          .timeout(const Duration(seconds: 15));
    } on TimeoutException {
      debugPrint('[StoreApi] Timeout GET $uri');
      throw StoreApiException(
        'Permintaan detail toko ke $uri melebihi batas waktu.',
      );
    } on http.ClientException catch (error) {
      debugPrint('[StoreApi] ClientException GET $uri: $error');
      throw StoreApiException(
        'Tidak dapat terhubung ke $uri: ${error.message}',
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      debugPrint(
        '[StoreApi] HTTP ${response.statusCode} GET $uri: ${response.body}',
      );
      throw _readApiError(response);
    }

    final decoded = _decodeJson(response.body);
    final rawStore =
        decoded is Map<String, dynamic> && decoded['data'] is Map<String, dynamic>
        ? decoded['data']
        : decoded;
    if (rawStore is! Map<String, dynamic>) {
      throw const FormatException(
        'Format detail toko dari server tidak sesuai.',
      );
    }
    return _parseStore(rawStore);
  }

  static StoreData _parseStore(Map<String, dynamic> json) =>
      StoreModel.fromJson(
        json,
        baseUrl: ApiConfig.baseUrl,
        matchingLocalStore: null,
      );

  static Object? _decodeJson(String body) {
    try {
      return jsonDecode(body);
    } on FormatException {
      throw const FormatException('Respons server bukan JSON yang valid.');
    }
  }

  static StoreApiException _readApiError(http.Response response) {
    try {
      final body = _decodeJson(response.body);
      if (body is Map<String, dynamic>) {
        final msg = body['error'] ?? body['message'];
        if (msg is String && msg.trim().isNotEmpty) {
          return StoreApiException(msg, statusCode: response.statusCode);
        }
      }
    } on FormatException {
      return StoreApiException(
        'Gagal mengambil data toko (${response.statusCode}).',
        statusCode: response.statusCode,
      );
    }
    return StoreApiException(
      'Gagal mengambil data toko (${response.statusCode}).',
      statusCode: response.statusCode,
    );
  }
}
