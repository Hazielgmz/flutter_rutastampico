import '../entities/ruta.dart';

typedef EstadoRutas = ({
  List<Ruta> rutas,
  String relojDisplay,
  int totalBuses,
});

abstract class RutasRepository {
  Future<List<Ruta>> getConfig();
  Future<EstadoRutas> getRutas();
}
