import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';

import '../model/session_access.dart';
import '../services/learning_companion.dart';
import 'checkpoints.dart';

final class CompanionApi extends ChangeNotifier {
  CompanionApi(this._store) {
    final stored = _store.read('app', 'api');
    _settings = _validatedConfiguration(stored) ?? const {};
    _needsApproval =
        _settings.isNotEmpty &&
        (stored?['enabled'] == true || stored?['policy'] != policyVersion);
  }

  Checkpoints _store;
  ProfileGrant? _learner;
  void bindLearner(Checkpoints settings, ProfileGrant grant) {
    if (!grant.valid ||
        grant.guardian ||
        !settings.boundTo(grant) ||
        _learner != null) {
      throw StateError('Invalid scope');
    }
    _learner = grant;
    _store = settings;
  }

  // Bump when the fixed prompt, accepted output, network rules or budget change.
  static const policyVersion = 'local-strategy-v2';
  static const _systemPrompt =
      'Pick one learning strategy. Reply with exactly one of: inspect, compare, breakDown, explain, pause.';
  static const reservedTokens = 528;
  static const outputTokens = 16;
  static const maxResponseBytes = 8192;
  static const fields = ['port', 'requests', 'tokens', 'rate', 'cents'];
  static final _modelName = RegExp(r'^[a-zA-Z0-9._:-]{1,100}$');
  static final _keyCharacters = RegExp(r'^[\x21-\x7e]*$');
  static final _dayFormat = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  HttpClient? _activeClient;
  String _key = '';
  int _revision = 0;
  late Map<String, dynamic> _settings;
  late bool _needsApproval;
  bool _enabled = false;
  bool _saving = false;
  bool _disposed = false;

  bool get needsApproval => _needsApproval;
  Map<String, dynamic> get settings =>
      Map.unmodifiable({..._settings, 'enabled': _enabled});
  Map<String, dynamic> get usage =>
      Map.unmodifiable(_validatedUsage() ?? const {});
  bool get budgetUnavailable => _validatedUsage() == null;

  String get _today => DateTime.now().toIso8601String().substring(0, 10);

  static Map<String, dynamic>? _validatedConfiguration(
    Map<String, dynamic>? values,
  ) {
    if (values == null) return null;
    final model = values['model'];
    if (model is! String ||
        _modelName.stringMatch(model) != model ||
        model.toLowerCase().contains('cloud')) {
      return null;
    }
    for (final field in fields) {
      final value = values[field];
      final minimum = field == 'rate' || field == 'cents' ? 0 : 1;
      final maximum = field == 'port' ? 65535 : 10000000;
      if (value is! int || value < minimum || value > maximum) return null;
    }
    return {'model': model, for (final field in fields) field: values[field]};
  }

  Map<String, dynamic>? _validatedUsage() {
    final stored = _store.read('app', 'apiUsage');
    if (stored == null) return const {};
    final day = stored['day'];
    if (day is! String ||
        !_dayFormat.hasMatch(day) ||
        _normalizedDay(day) != day) {
      return null;
    }
    if (day.compareTo(_today) < 0) return const {};
    for (final (field, maximum) in [
      ('requests', 10000000),
      ('tokens', 10000000),
      ('charge', 10000000 * 1000000),
    ]) {
      final value = stored[field];
      if (value is! int || value < 0 || value > maximum) return null;
    }
    return {
      'day': day,
      'requests': stored['requests'],
      'tokens': stored['tokens'],
      'charge': stored['charge'],
    };
  }

  static String? _normalizedDay(String value) =>
      DateTime.tryParse(value)?.toIso8601String().substring(0, 10);

  Future<void> configure({
    required bool enabled,
    required String model,
    required String key,
    required Map<String, int> limits,
  }) async {
    final configuration = _validatedConfiguration({...limits, 'model': model});
    if (configuration == null ||
        key.length > 512 ||
        _keyCharacters.stringMatch(key) != key) {
      throw const FormatException('Invalid local model settings');
    }
    await _saveConfiguration(configuration, enabled: enabled, key: key);
  }

  Future<void> disable() => _saveConfiguration(_settings, enabled: false);

  Future<void> _saveConfiguration(
    Map<String, dynamic> candidate, {
    required bool enabled,
    String key = '',
  }) async {
    if (_learner != null || _saving || _disposed) {
      throw StateError('Configuration unavailable');
    }
    _saving = true;
    _invalidateApproval();
    try {
      await _store.save('app', 'api', {
        ...candidate,
        'enabled': enabled,
        'policy': policyVersion,
      });
      if (_disposed) return;
      _settings = candidate;
      _enabled = enabled;
      _key = enabled ? key : '';
      _needsApproval = false;
    } catch (_) {
      _needsApproval = _settings.isNotEmpty;
      rethrow;
    } finally {
      _saving = false;
      if (!_disposed) notifyListeners();
    }
  }

  void _invalidateApproval() {
    _revision++;
    _enabled = false;
    _key = '';
    _activeClient?.close(force: true);
  }

  Future<Strategy?> suggest(HelpGoal goal) async {
    if (_learner?.valid == false ||
        !_enabled ||
        _activeClient != null ||
        _saving ||
        _disposed) {
      return null;
    }
    final config = _settings;
    final approvedRecord = {
      ...config,
      'enabled': true,
      'policy': policyVersion,
    };
    if (!mapEquals(_store.read('app', 'api'), approvedRecord)) {
      _invalidateApproval();
      _needsApproval = true;
      notifyListeners();
      return null;
    }

    final current = _validatedUsage();
    if (current == null) return null;
    final requests = (current['requests'] as int? ?? 0) + 1;
    final tokens = (current['tokens'] as int? ?? 0) + reservedTokens;
    // The local budget is a reservation, independent of provider claims.
    final charge =
        (current['charge'] as int? ?? 0) +
        reservedTokens * (config['rate'] as int);
    if (requests > (config['requests'] as int) ||
        tokens > (config['tokens'] as int) ||
        charge > (config['cents'] as int) * 1000000) {
      return null;
    }
    final body = utf8.encode(
      jsonEncode({
        'model': config['model'],
        'stream': false,
        'max_tokens': outputTokens,
        'messages': [
          {'role': 'system', 'content': _systemPrompt},
          {'role': 'user', 'content': goal.name},
        ],
      }),
    );
    if (body.length > reservedTokens - outputTokens) return null;

    final revision = _revision;
    final key = _key;
    final client = HttpClient()
      ..findProxy = ((_) => 'DIRECT')
      ..autoUncompress = false
      ..connectionTimeout = const Duration(seconds: 3);
    _activeClient = client;
    final deadline = Timer(
      const Duration(seconds: 12),
      () => client.close(force: true),
    );
    try {
      await _store.save('app', 'apiUsage', {
        'day': current['day'] ?? _today,
        'requests': requests,
        'tokens': tokens,
        'charge': charge,
      });
      if (_disposed || revision != _revision) return null;
      notifyListeners();
      final url = Uri.http(
        '127.0.0.1:${config['port']}',
        '/v1/chat/completions',
      );
      final request = await client
          .postUrl(url)
          .timeout(const Duration(seconds: 4));
      request.followRedirects = false;
      request.headers.contentType = ContentType.json;
      request.headers.set(HttpHeaders.acceptHeader, ContentType.json.mimeType);
      request.headers.set(HttpHeaders.acceptEncodingHeader, 'identity');
      if (revision != _revision ||
          !mapEquals(_store.read('app', 'api'), approvedRecord)) {
        return null;
      }
      if (key.isNotEmpty) {
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $key');
      }
      request.add(body);
      final response = await request.close().timeout(
        const Duration(seconds: 8),
      );
      if (response.statusCode != HttpStatus.ok ||
          response.headers.contentType?.mimeType != ContentType.json.mimeType ||
          response.contentLength > maxResponseBytes) {
        return null;
      }
      final buffer = BytesBuilder();
      await for (final chunk in response.timeout(const Duration(seconds: 4))) {
        if (buffer.length + chunk.length > maxResponseBytes) return null;
        buffer.add(chunk);
      }
      if (revision != _revision ||
          !mapEquals(_store.read('app', 'api'), approvedRecord)) {
        return null;
      }
      return _parseStrategy(buffer.takeBytes());
    } catch (_) {
      return null;
    } finally {
      deadline.cancel();
      client.close(force: true);
      _activeClient = null;
    }
  }

  Strategy? _parseStrategy(Uint8List bytes) {
    final data = jsonDecode(utf8.decode(bytes));
    if (data is! Map) return null;
    if (data['choices'] case [final Map choice]) {
      final message = choice['message'];
      if (message is Map &&
          message['tool_calls'] == null &&
          message['function_call'] == null) {
        return Strategy.values
            .where((item) => item.name == message['content'])
            .firstOrNull;
      }
    }
    return null;
  }

  @override
  void dispose() {
    _disposed = true;
    _invalidateApproval();
    super.dispose();
  }
}
