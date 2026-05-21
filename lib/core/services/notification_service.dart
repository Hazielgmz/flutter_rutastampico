import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Wrapper de notificaciones locales. Mantiene cooldown de 30s por bus para
/// evitar spam cuando el bus permanece dentro del rango.
class NotificationService {
  static const String _channelId = 'buses_cercanos';
  static const String _channelName = 'Buses cercanos';
  static const String _channelDesc =
      'Avisos cuando un bus esta cerca de tu ubicacion';
  static const Duration _cooldown = Duration(seconds: 30);

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  final Map<int, DateTime> _ultimaPorBus = <int, DateTime>{};

  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const settings = InitializationSettings(
      android: androidInit,
      iOS: iosInit,
    );
    await _plugin.initialize(settings);

    final androidImpl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidImpl != null) {
      await androidImpl.requestNotificationsPermission();
      const channel = AndroidNotificationChannel(
        _channelId,
        _channelName,
        description: _channelDesc,
        importance: Importance.high,
      );
      await androidImpl.createNotificationChannel(channel);
    }

    _initialized = true;
  }

  Future<void> showBusNearbyNotification(
    String routeName,
    int busId,
    double distanceMeters,
  ) async {
    if (!_initialized) return;
    final ahora = DateTime.now();
    final ultima = _ultimaPorBus[busId];
    if (ultima != null && ahora.difference(ultima) < _cooldown) return;
    _ultimaPorBus[busId] = ahora;

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDesc,
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );

    await _plugin.show(
      busId,
      'Bus cercano en $routeName',
      'Bus #$busId esta a ${distanceMeters.round()}m de ti',
      details,
    );
  }
}
