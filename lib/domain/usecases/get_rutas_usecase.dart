import '../repositories/rutas_repository.dart';

class GetRutasUsecase {
  final RutasRepository repository;
  const GetRutasUsecase(this.repository);

  Future<EstadoRutas> call() => repository.getRutas();
}
