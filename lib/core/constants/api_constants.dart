class ApiConstants {
  // IP local de la Mac que corre el servidor Node (mismo Wi-Fi que el celular).
  // - Emulador Android  : 'http://10.0.2.2:3000'
  // - Simulador iOS     : 'http://localhost:3000'
  // - Dispositivo fisico: IP local de la Mac, ej. 'http://192.168.0.5:3000'
  static const String baseUrl = 'http://192.168.0.111:3000';

  static const String configEndpoint = '/api/config';
  static const String rutasEndpoint = '/api/rutas';

  static const Duration requestTimeout = Duration(seconds: 5);
}
