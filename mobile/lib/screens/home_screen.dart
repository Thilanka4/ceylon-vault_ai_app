import 'package:first_flutter_project/data/model/post_model.dart';
import 'package:first_flutter_project/providers/app_state_provider.dart';
import 'package:first_flutter_project/providers/transaction_provider.dart';
import 'package:first_flutter_project/screens/transactions_screen.dart';
import 'package:first_flutter_project/services/dashboard_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../configs/size_config.dart';
import '../data/model/dashboard_summary_model.dart';
import '../data/model/transaction_model.dart';
import '../services/auth_service.dart';
import '../widgets/transaction_cart_widget.dart';
import '../widgets/transaction_items.dart';
import 'add_transaction.dart';
import 'login_screen.dart';

String _formatCurrency(double value) => '\$${value.toStringAsFixed(2)}';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DashboardService _dashboardService = DashboardService();
  final AuthService _authService = AuthService();
  DashboardSummaryModel _summary = DashboardSummaryModel.empty();
  bool _isSummaryLoading = true;

  Future<void> _logout() async {
    await _authService.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  void initState() {
    super.initState();
    Future.microtask(() =>
        Provider.of<TransactionProvider>(context, listen: false)
            .loadTransactions());
    _loadSummary();
  }

  Future<void> _loadSummary() async {
    final summary = await _dashboardService.getSummary();
    if (!mounted) return;
    setState(() {
      _summary = summary;
      _isSummaryLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final transactionProvider = Provider.of<TransactionProvider>(context);
    final appStateProvider = Provider.of<AppStateProvider>(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(onPressed: _logout, icon: Icon(Icons.logout)),
                GestureDetector(
                  onTap: () {},
                  child: Container(
                    padding: EdgeInsets.symmetric(
                        horizontal: SizeConfig.blockWidth * 15,
                        vertical: SizeConfig.blockHeight * 1.5),
                    decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(25)),
                    child: Text(
                      "March 2025",
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: SizeConfig.blockWidth * 3),
                    ),
                  ),
                ),
                IconButton(
                    onPressed: () async {
                      // Await the push so the dashboard summary (balance /
                      // income / expense) refreshes as soon as the user
                      // comes back, instead of staying stale until the app
                      // restarts.
                      await Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const AddTransaction()));
                      _loadSummary();
                    },
                    icon: Icon(Icons.chevron_right)),
              ],
            ),
            Divider(
              thickness: 1,
            ),
            Column(
              children: [
                Container(
                  margin: EdgeInsets.symmetric(
                      horizontal: SizeConfig.blockWidth * 5,
                      vertical: SizeConfig.blockHeight),
                  padding: EdgeInsets.symmetric(
                      horizontal: SizeConfig.blockWidth * 5,
                      vertical: SizeConfig.blockHeight * 3),
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      gradient: LinearGradient(
                          colors: [Color(0xFF5C6FE4), Color(0xFFD67EB0)],
                          begin: Alignment.bottomLeft,
                          end: Alignment.topRight,
                          stops: [0.3, 0.7])),
                  height: SizeConfig.blockHeight * 25,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Total Balance",
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: SizeConfig.blockWidth * 5,
                                fontWeight: FontWeight.bold),
                          ),
                          IconButton(
                            onPressed: () {},
                            icon: Icon(Icons.more_horiz),
                            color: Colors.white,
                          ),
                        ],
                      ),
                      SizedBox(
                        height: SizeConfig.blockHeight * 0.1,
                      ),
                      Text(
                        _isSummaryLoading
                            ? '...'
                            : _formatCurrency(_summary.balance),
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: SizeConfig.blockWidth * 8,
                            fontWeight: FontWeight.bold),
                      ),
                      Spacer(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 10,
                                    backgroundColor: Colors.green,
                                    child: Icon(
                                      Icons.arrow_downward,
                                      size: 16,
                                      color: Colors.white60,
                                    ),
                                  ),
                                  SizedBox(
                                    width: SizeConfig.blockWidth * 2,
                                  ),
                                  Text(
                                    "Income",
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontSize: SizeConfig.blockWidth * 4,
                                        fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                              Text(
                                _isSummaryLoading
                                    ? '...'
                                    : _formatCurrency(_summary.totalIncome),
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: SizeConfig.blockWidth * 6,
                                    fontWeight: FontWeight.bold),
                              )
                            ],
                          ),
                          Column(
                            // crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 10,
                                    backgroundColor: Colors.red,
                                    child: Icon(
                                      Icons.arrow_upward,
                                      size: 16,
                                      color: Colors.white60,
                                    ),
                                  ),
                                  SizedBox(
                                    width: SizeConfig.blockWidth * 2,
                                  ),
                                  Text(
                                    "Expense",
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontSize: SizeConfig.blockWidth * 4,
                                        fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                              Text(
                                _isSummaryLoading
                                    ? '...'
                                    : _formatCurrency(_summary.totalExpense),
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: SizeConfig.blockWidth * 6,
                                    fontWeight: FontWeight.bold),
                              )
                            ],
                          )
                        ],
                      )
                    ],
                  ),
                ),
                SizedBox(
                  height: SizeConfig.blockHeight * 2,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          margin: EdgeInsets.symmetric(
                              horizontal: SizeConfig.blockWidth * 5,
                              vertical: SizeConfig.blockHeight),
                          child: Text(
                            "Recent Transactions",
                            style: Theme.of(context).textTheme.bodyMedium,
                          )
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          margin:
                              EdgeInsets.only(right: SizeConfig.blockWidth * 5),
                          child: TextButton(
                              onPressed: () {
                                Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) => Transactions()));
                              },
                              child: Text(
                                "See All",
                                style: TextStyle(
                                    fontSize: SizeConfig.blockWidth * 5),
                              )),
                        )
                      ],
                    )
                  ],
                ),
                Container(
                  height: SizeConfig.blockHeight * 45,
                  margin: EdgeInsets.symmetric(
                      horizontal: SizeConfig.blockWidth * 4,
                      vertical: SizeConfig.blockHeight),
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: Color(0xFFEBEDF0)),
                  child: Expanded(
                    child: ListView.separated(
                      itemCount: transactionProvider.transactions.length,
                      itemBuilder: (context, index) {
                        return GestureDetector(
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) =>
                                      AddTransaction( transaction: transactionProvider.transactions[index],))
                            );
                            _loadSummary();
                          },
                          child: TransactionWidget(
                              transaction: transactionProvider.transactions[index]),
                        );
                      },
                      separatorBuilder: (context, index) {
                        return Divider(
                          thickness: 1.2,
                        );
                      },
                    ),
                  ),
                )
              ],
            )
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          appStateProvider.setDarkMode();
          // Navigator.push(context,
          //     MaterialPageRoute(builder: (context) => AddTransaction()));
        },
        backgroundColor: Theme.of(context).primaryColor,
        child: Icon(
          Icons.add,
          color: Colors.white,
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}
