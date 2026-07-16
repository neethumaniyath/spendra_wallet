import '../database/app_database.dart';
import '../database/daos/category_dao.dart';

class CategoryRepository {
  final AppDatabase _db;
  CategoryRepository(this._db);

  CategoryDao get _dao => _db.categoryDao;

  Stream<List<Category>> watchAll() => _dao.watchAll();

  Future<List<Category>> getAll() => _dao.getAll();

  Future<int> addCategory({
    required String name,
    required String iconKey,
    required int colorValue,
  }) =>
      _dao.insertCategory(CategoriesCompanion.insert(
        name: name,
        iconKey: iconKey,
        colorValue: colorValue,
      ));

  Future<bool> updateCategory(Category category) =>
      _dao.updateCategory(category);

  Future<int> deleteCategory(int id) => _dao.deleteCategory(id);
}
