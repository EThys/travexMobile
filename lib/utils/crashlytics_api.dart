import 'package:flutter/foundation.dart';
import 'package:travex/utils/requetes.dart';

String _truncate(String? s, int max) {
  if (s == null) return '';
  final t = s.trim();
  if (t.length <= max) return t;
  return '${t.substring(0, max)}…';
}

/// Enregistre un échec d’appel API. Firebase Crashlytics à brancher plus tard.
void reportApiFailureToCrashlytics(
  String screen, {
  HttpResponse? response,
  String? reason,
  Object? error,
  StackTrace? stackTrace,
}) {
  final parts = <String>['screen=$screen'];
  if (reason != null && reason.isNotEmpty) {
    parts.add('reason=$reason');
  }
  if (response != null) {
    parts.add('http=${response.httpStatus}');
    parts.add('apiExc=${response.isException}');
    parts.add('msg=${_truncate(response.errorMsg, 800)}');
    parts.add('data=${_truncate(response.data?.toString(), 2000)}');
  }
  if (error != null) {
    parts.add('throw=${_truncate(error.toString(), 600)}');
  }
  final line = 'API_FAILURE ${parts.join(' | ')}';
  if (kDebugMode) {
    debugPrint(line);
    if (stackTrace != null) {
      debugPrint(stackTrace.toString());
    }
  }
}
