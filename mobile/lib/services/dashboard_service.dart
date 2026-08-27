
import 'package:dio/dio.dart';
import 'package:first_flutter_project/core/network/dio_client.dart';
import 'package:first_flutter_project/data/model/post_model.dart';
import 'package:first_flutter_project/data/model/transaction_model.dart';

import '../data/model/dashboard_summary_model.dart';

class DashboardService {

  final DioClient _dioClient = DioClient();

  Future<List<TransactionModel>> getSummaryTransactions() async {
    try {
      Response response = await _dioClient.get("transactions");
      List data = response.data;
      return data.map((e) => TransactionModel.fromJson(e)).toList();
    }
    catch ( e ) {
      return [];
    }
  }

  Future<DashboardSummaryModel> getSummary() async {
    try {
      Response response = await _dioClient.get("dashboard/summary");
      return DashboardSummaryModel.fromJson(response.data);
    }
    catch ( e ) {
      return DashboardSummaryModel.empty();
    }
  }
}
