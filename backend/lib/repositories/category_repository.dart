import 'package:app_core/database/database.dart';

class CategoryRepository {
  final Database db;

  CategoryRepository(this.db);

  Future<void> create() async {
    //do sql things
  }
}
