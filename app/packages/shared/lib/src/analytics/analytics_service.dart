import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:injectable/injectable.dart';

abstract class AnalyticsService {
  Future<void> logEvent(String name, {Map<String, dynamic>? parameters});
  Future<void> setUserId(String? userId);
  Future<void> setUserProperty(String name, String value);
  Future<void> logScreenView(String screenName);
}

/// O Firebase Analytics só aceita texto e número: em debug o plugin dispara um
/// assert com qualquer outro tipo e o evento se perde. Booleanos viram 1/0 e
/// nulos são descartados.
Map<String, Object>? toAnalyticsParameters(Map<String, dynamic>? parameters) {
  if (parameters == null) return null;
  return {
    for (final MapEntry(:key, :value) in parameters.entries)
      if (value is bool)
        key: value ? 1 : 0
      else if (value is num)
        key: value
      else if (value != null)
        key: value.toString(),
  };
}

@LazySingleton(as: AnalyticsService)
class AnalyticsServiceImpl implements AnalyticsService {
  AnalyticsServiceImpl() : _analytics = FirebaseAnalytics.instance;

  final FirebaseAnalytics _analytics;

  @override
  Future<void> logEvent(String name, {Map<String, dynamic>? parameters}) {
    return _analytics.logEvent(
      name: name,
      parameters: toAnalyticsParameters(parameters),
    );
  }

  @override
  Future<void> setUserId(String? userId) => _analytics.setUserId(id: userId);

  @override
  Future<void> setUserProperty(String name, String value) =>
      _analytics.setUserProperty(name: name, value: value);

  @override
  Future<void> logScreenView(String screenName) =>
      _analytics.logScreenView(screenName: screenName);
}
