
import 'package:first_flutter_project/screens/add_transaction.dart';
import 'package:first_flutter_project/services/transaction_service.dart';
import 'package:flutter/widgets.dart';

import '../data/model/transaction_model.dart';

class TransactionProvider extends ChangeNotifier {
  final TransactionService _transactionService = TransactionService();
  List<TransactionModel> _transactions = [];
  bool _isTransactionLoading = false;

  List<TransactionModel> get transactions => _transactions;

  Future<void> loadTransactions() async {
    _isTransactionLoading = true;
    notifyListeners();

    _transactions = await _transactionService.getTransactions();

    _isTransactionLoading = false;
    notifyListeners();

  }

  Future<void> addTransaction(TransactionModel transactionModel) async {
    _transactions.insert(0, transactionModel);
    notifyListeners();
  }

}