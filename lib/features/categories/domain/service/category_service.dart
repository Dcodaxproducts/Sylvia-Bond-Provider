import '../../data/model/models.dart';

abstract class CategoryService {
  Future<List<BusinessCategoryModel>> getBusinessCategories({
    BusinessCategoryQueryModel query = const BusinessCategoryQueryModel(limit: 20, isActive: true),
  });
}
