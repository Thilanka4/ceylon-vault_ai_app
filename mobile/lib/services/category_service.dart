import 'package:dio/dio.dart';
import 'package:first_flutter_project/core/network/dio_client.dart';

import '../data/model/category_model.dart';

class CategoryService {
  final DioClient _dioClient = DioClient();

  Future<List<CategoryModel>> getCategories() async {
    try {
      Response response = await _dioClient.get("categories");
      List data = response.data;
      return data.map((e) => CategoryModel.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }
}
