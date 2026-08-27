

import 'package:dio/dio.dart';
import 'package:first_flutter_project/api/util/api_response.dart';

import '../core/network/dio_client.dart';
import '../data/model/transaction_model.dart';

class TransactionService {

  final DioClient _dioClient = DioClient();

  Future<List<TransactionModel>> getTransactions() async {
    try {
      Response response = await _dioClient.get("transactions");
      List data = response.data;
      return data.map((e) => TransactionModel.fromJson(e)).toList();
    }
    catch ( e ) {
      return [];
    }
  }

  Future<ApiResponse<TransactionModel>> createTransaction(TransactionModel transactionModel ) async {
    try {
      Response response = await _dioClient.post(
          "transactions", data: transactionModel.toJson() );
      // TransactionModel dtoTransaction = TransactionModel.fromJson( response.data );dat
      return ApiResponse<TransactionModel>(
          status: 200,
          error: response.data['message']
      );
    }
    on DioException catch ( e ) {
      return ApiResponse<TransactionModel>(
        status: e.response?.statusCode ?? 500,
        error: e.message ?? "Something went wrong"
      );
    }
    catch ( e ) {
      return ApiResponse.error("Unknown Error");
    }
  }

  Future<ApiResponse<TransactionModel>> updateTransaction(TransactionModel transactionModel ) async {
    try {
      Response response = await _dioClient.put(
          "transactions/${transactionModel.id}", data: transactionModel.toJson() );
      // TransactionModel dtoTransaction = TransactionModel.fromJson( response.data );dat
      return ApiResponse<TransactionModel>(
          status: 200,
          error: response.data['message']
      );
    }
    on DioException catch ( e ) {
      return ApiResponse<TransactionModel>(
          status: e.response?.statusCode ?? 500,
          error: e.message ?? "Something went wrong"
      );
    }
    catch ( e ) {
      return ApiResponse.error("Unknown Error");
    }
  }
}