import '../entities/ruta.dart';
import '../repositories/rutas_repository.dart';

class GetConfigUsecase {
  final RutasRepository repository;
  const GetConfigUsecase(this.repository);

  Future<List<Ruta>> call() => repository.getConfig();
}
