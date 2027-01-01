import 'package:app_core/database/database.dart';
import 'package:backend/handlers/category_handler.dart';
import 'package:backend/repositories/category_repository.dart';
import 'package:backend/routing.dart';
import 'package:postgres/postgres.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:shelf_cors_headers/shelf_cors_headers.dart';
import 'package:shelf_router/shelf_router.dart';

Future<void> main() async {
  //Database db = Database.init(  //after app_core is updated
  Database.init(
    Endpoint(
      host: 'localhost',
      port: 5432,
      database: 'release_db',
      username: 'admin',
      password: 'admin',
    ),
  );
  Database db = Database.instance;

  final repository = CategoryRepository(db);
  final categoryHandler = CategoryHandler(repository);
  final router = Router();
  Routing.register(router, categoryHandler);

  final handler = const Pipeline()
      .addMiddleware(logRequests())
      .addMiddleware(corsHeaders())
      .addHandler(router.call);

  final server = await io.serve(handler, '127.0.0.1', 5000);
  print('Server running on http://${server.address.host}:${server.port}');
}
