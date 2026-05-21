import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import 'core/services/location_service.dart';
import 'core/services/notification_service.dart';
import 'core/theme/app_theme.dart';
import 'data/datasources/rutas_remote_datasource.dart';
import 'data/repositories/rutas_repository_impl.dart';
import 'domain/repositories/rutas_repository.dart';
import 'domain/usecases/get_config_usecase.dart';
import 'domain/usecases/get_rutas_usecase.dart';
import 'presentation/providers/rutas_provider.dart';
import 'presentation/screens/splash_screen.dart';

class RutasTampicoApp extends StatelessWidget {
  const RutasTampicoApp({super.key});

  @override
  Widget build(BuildContext context) {
    final httpClient = http.Client();
    final datasource = RutasRemoteDatasource(httpClient);
    final RutasRepository repository = RutasRepositoryImpl(datasource);
    final getConfig = GetConfigUsecase(repository);
    final getRutas = GetRutasUsecase(repository);
    final locationService = LocationService();
    final notificationService = NotificationService();

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => RutasProvider(
            getConfigUsecase: getConfig,
            getRutasUsecase: getRutas,
            locationService: locationService,
            notificationService: notificationService,
          ),
        ),
      ],
      child: MaterialApp(
        title: 'Rutas Tampico',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const SplashScreen(),
      ),
    );
  }
}
