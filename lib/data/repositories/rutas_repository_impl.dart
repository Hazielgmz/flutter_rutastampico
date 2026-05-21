import '../../core/errors/failures.dart';
import '../../domain/entities/ruta.dart';
import '../../domain/repositories/rutas_repository.dart';
import '../datasources/rutas_remote_datasource.dart';
import '../models/ruta_model.dart';

class RutasRepositoryImpl implements RutasRepository {
  final RutasRemoteDatasource datasource;
  const RutasRepositoryImpl(this.datasource);

  @override
  Future<List<Ruta>> getConfig() async {
    final json = await datasource.getConfig();
    final rutas = (json['rutas'] as List?) ?? const [];
    try {
      return rutas
          .whereType<Map>()
          .map((r) => RutaModel.fromConfigJson(Map<String, dynamic>.from(r)))
          .toList(growable: false);
    } catch (e) {
      throw ParsingFailure('Estructura inesperada en /api/config: $e');
    }
  }

  @override
  Future<EstadoRutas> getRutas() async {
    final json = await datasource.getRutas();
    try {
      final reloj = (json['reloj'] as Map?) ?? const {};
      final relojDisplay =
          (reloj['display'] as String?) ?? '${reloj['minutos'] ?? 0} min';
      final totalBuses = (json['totalBuses'] as num?)?.toInt() ?? 0;
      final rutas = (json['rutas'] as List?) ?? const [];
      final parsed = rutas
          .whereType<Map>()
          .map((r) => RutaModel.fromEstadoJson(Map<String, dynamic>.from(r)))
          .toList(growable: false);

      return (
        rutas: List<Ruta>.unmodifiable(parsed),
        relojDisplay: relojDisplay,
        totalBuses: totalBuses,
      );
    } catch (e) {
      throw ParsingFailure('Estructura inesperada en /api/rutas: $e');
    }
  }
}
