import 'package:backend/repositories/category_repository.dart';
import 'package:shelf/shelf.dart';

class CategoryHandler {
  CategoryRepository repo;

  CategoryHandler(this.repo);

  Future<Response> create(Request req) async {
    //call repo
    return Response.badRequest();
  }
}
