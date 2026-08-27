import 'package:first_flutter_project/api/util/api_response.dart';
import 'package:first_flutter_project/data/model/transaction_model.dart';
import 'package:first_flutter_project/forms/radio_form_field.dart';
import 'package:first_flutter_project/screens/success_screen.dart';
import 'package:first_flutter_project/screens/transactions_screen.dart';
import 'package:first_flutter_project/services/category_service.dart';
import 'package:first_flutter_project/services/transaction_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../configs/size_config.dart';
import '../data/model/category_model.dart';
import '../providers/transaction_provider.dart';

class AddTransaction extends StatefulWidget {
  final TransactionModel? transaction;

  const AddTransaction({super.key , this.transaction});


  @override
  State<AddTransaction> createState() => _AddTransactionState();
}

class _AddTransactionState extends State<AddTransaction> {
  final TransactionService _transactionService = TransactionService();
  final CategoryService _categoryService = CategoryService();
  bool isExpense = false;

  List<CategoryModel> _categories = [];
  int? _selectedCategoryId;
  bool _isCategoriesLoading = true;

  final titleController = TextEditingController();
  final amountController = TextEditingController();
  final dateController = TextEditingController();

  final _formKey = GlobalKey<FormState>();

  List<CategoryModel> get _categoriesForCurrentType =>
      _categories.where((c) => c.isExpense == isExpense).toList();

  Future<void> _loadCategories() async {
    final categories = await _categoryService.getCategories();
    if (!mounted) return;
    setState(() {
      _categories = categories;
      _isCategoriesLoading = false;
      if (widget.transaction != null) {
        _selectedCategoryId = widget.transaction!.categoryId;
      }
    });
  }

  Future<void> _pickDate(BuildContext context) async {
    DateTime? date = await showDatePicker(
    context: context,
    initialDate: DateTime.now(),
    firstDate: DateTime(1950),
    lastDate: DateTime(2100)
    );

    if( date != null ) {
      dateController.text = DateFormat('yyyy-MM-dd').format(date);
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    if( widget.transaction != null ) {
      isExpense = widget.transaction?.isExpense ?? false;
      titleController.text = widget.transaction?.title ?? '';
      amountController.text = widget.transaction?.amount.toString() ?? '';
      dateController.text = DateFormat('yyyy-MM-dd').format(widget.transaction!.date) ?? '';
    }
    _loadCategories();
  }

  @override
  Widget build(BuildContext context) {
    final transactionProvider = Provider.of<TransactionProvider>(context);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding:
                    EdgeInsets.symmetric(horizontal: SizeConfig.blockWidth * 5),
                child: Column(
                  children: [
                    Row(
                      children: [
                        IconButton(
                            onPressed: () {
                              Navigator.pop(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) => Transactions()));
                            },
                            icon: Icon(Icons.arrow_back_ios)),
                        SizedBox(
                          width: SizeConfig.blockWidth * 16,
                        ),
                        Text(
                          "Add Transaction",
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: SizeConfig.blockWidth * 5),
                        ),
                      ],
                    ),
                    SizedBox(height: SizeConfig.blockHeight * 2),
                    Form(
                        key: _formKey,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        child: Column(
                          children: [
                            SwitchListTile(
                                title: Text('Expense'),
                                value: isExpense, onChanged: (value) {
                              setState(() {
                                isExpense = !isExpense;
                                final stillValid = _categoriesForCurrentType
                                    .any((c) => c.id == _selectedCategoryId);
                                if (!stillValid) {
                                  _selectedCategoryId = null;
                                }
                              });
                            }),
                            DropdownButtonFormField<int>(
                              value: _selectedCategoryId,
                              decoration: InputDecoration(
                                  label: Text.rich(
                                      TextSpan(
                                          text: "Category",
                                          children: [
                                            TextSpan(
                                                text: " *",
                                                style: TextStyle( color: Colors.red)
                                            )
                                          ]
                                      )
                                  ),
                                  border: UnderlineInputBorder(),
                                  prefixIcon: Icon( Icons.category)
                              ),
                              hint: Text(_isCategoriesLoading
                                  ? "Loading categories..."
                                  : "Select a category"),
                              items: _categoriesForCurrentType
                                  .map((category) => DropdownMenuItem<int>(
                                        value: category.id,
                                        child: Text(category.name),
                                      ))
                                  .toList(),
                              onChanged: (value) {
                                setState(() {
                                  _selectedCategoryId = value;
                                });
                              },
                              validator: (value) {
                                if (value == null) {
                                  return "Category is Required";
                                }
                                return null;
                              },
                            ),
                            TextFormField(
                              controller: titleController,
                              decoration: InputDecoration(
                                  label: Text.rich(
                                    TextSpan(
                                      text: "Title",
                                      children: [
                                        TextSpan(
                                          text: " *",
                                          style: TextStyle( color: Colors.red)
                                        )
                                      ]
                                    )
                                  ),
                                  hintText: "Please enter title",
                                  border: UnderlineInputBorder(),
                                  prefixIcon: Icon( Icons.person)
                              ),
                              keyboardType: TextInputType.text,
                              maxLength: 50,
                              inputFormatters: [
                                LengthLimitingTextInputFormatter(50)
                              ],
                              validator: ( value ) {
                                if ( value == null || value.isEmpty ) {
                                  return "Title is Required";
                                }
                                return null;
                              },
                            ),
                            TextFormField(
                              controller: amountController,
                              decoration: InputDecoration(
                                  label: Text.rich(
                                      TextSpan(
                                          text: "Amount",
                                          children: [
                                            TextSpan(
                                                text: " *",
                                                style: TextStyle( color: Colors.red)
                                            )
                                          ]
                                      )
                                  ),
                                  hintText: "Please enter your amount",
                                  border: UnderlineInputBorder(),
                                  prefixIcon: Icon( Icons.money)
                              ),
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                    RegExp(r'^\d+\.?\d{0,2}')
                                ),

                              ],
                              validator: ( value ) {
                                if ( value == null || value.isEmpty ) {
                                  return "Amount is Required";
                                }
                                return null;
                              },
                            ),
                            TextFormField(
                              controller: dateController,
                              readOnly: true,
                              onTap: () => _pickDate(context),
                              decoration: InputDecoration(
                                  label: Text.rich(
                                      TextSpan(
                                          text: "Date",
                                          children: [
                                            TextSpan(
                                                text: " *",
                                                style: TextStyle( color: Colors.red)
                                            )
                                          ]
                                      )
                                  ),
                                  hintText: "Please select a transaction date",
                                  border: UnderlineInputBorder(),
                                  prefixIcon: Icon( Icons.calendar_month)
                              ),
                              validator: ( value ) {
                                if ( value == null || value.isEmpty ) {
                                  return "Date is Required";
                                }
                                return null;
                              },
                            ),
                          ],
                        )),
          
          
                    SizedBox( height: 10,),
                    ElevatedButton(
                        onPressed: () async {
                          if( _formKey.currentState!.validate()) {
                            TransactionModel data = TransactionModel(
                                id: widget.transaction == null ? -1 : widget.transaction?.id ?? -1,
                                iconName: 'cart',
                                title: titleController.value.text,
                                date: DateTime.parse(dateController.value.text),
                                amount: double.tryParse(amountController.value.text) ?? 0.00,
                                isExpense: isExpense,
                                categoryId: _selectedCategoryId ?? 1
                            );
                             ApiResponse<TransactionModel> response =
                             widget.transaction == null ?
                             await _transactionService.createTransaction(data) :
                             await _transactionService.updateTransaction(data);

                             if( response.status == 200 || response.status == 201 ) {
                               transactionProvider.addTransaction(data);
                               Navigator.pushAndRemoveUntil(
                                 context,
                                  MaterialPageRoute(builder: (context) => SuccessScreen()),
                                  (Route<dynamic> route) => route.isFirst
                               );
                             } else {
                               ScaffoldMessenger.of( context ).showSnackBar(
                                 SnackBar(
                                     content: Text( response.error ?? "Something went wrong", style: const TextStyle( color: Colors.red),),
                                     backgroundColor: Colors.black.withOpacity(0.7),
                                     behavior: SnackBarBehavior.floating,
                                     duration: const Duration( seconds: 5),
                                     shape: RoundedRectangleBorder(
                                       borderRadius: BorderRadius.circular(10)
                                     ),
                                 )
                               );
                             }

                             print(response.status);
                          } else {
                          }
                          setState(() {});
          
                        }, child: Text( widget.transaction == null ? 'Submit' : 'Update')
                    ),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    // TODO: implement dispose
    titleController.dispose();
    amountController.dispose();
    dateController.dispose();
    super.dispose();
  }
}
