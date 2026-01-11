import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:exptracker/modals/expense_modals.dart';
import 'package:exptracker/pages/profile.dart';
import 'package:exptracker/services/sharedPref.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:intl/intl.dart';

import '../styles/colors.dart';
import '../styles/styles.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String uName = "";

  DateTime now = DateTime.now();

  late DateTime firstDay = DateTime(now.year, now.month, 1);

  late DateTime lastDay = DateTime(now.year, now.month + 1, 0);

  DateFormat formatter = DateFormat('d MMM yyyy');

  late String firstOfMonth = formatter.format(firstDay);
  late String lastOfMonth = formatter.format(lastDay);

  final clsShared csPref = clsShared();

  bool isLoading = false;

  late List<expenseCategory> expenses = [];

  Future<void> _fetchExpenses() async {
    setState(() {
      isLoading = true;
    });
    String uid = FirebaseAuth.instance.currentUser!.uid;

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection("Expense")
          .get();

      double sum = 0;

      for (var doc in snapshot.docs) {
        sum += (int.parse(doc['Amount'])).toDouble();
      }

      setState(() {
        totalExpense = sum;
      });

      // 1. Group the data by category while parsing strings
      Map<String, expenseCategory> groupedData = {};

      for (var doc in snapshot.docs) {
        final data = doc.data();
        String catName = data['Category'] ?? 'Others';
        print(catName);

        // PARSING FIX: Convert String amount to double safely
        double amountValue = double.tryParse(data['Amount'].toString()) ?? 0.0;

        Color? catColor;
        if (catName == "Shopping") {
          catColor = AppColors.themeColorRed;
        } else if (catName == "Grocery") {
          catColor = AppColors.themeColorGreen;
        } else {
          catColor = AppColors.themeColorGreenLight;
        }

        if (groupedData.containsKey(catName)) {
          // If category exists, add the new amount to the existing string
          double existingAmount = double.parse(groupedData[catName]!.amount);
          groupedData[catName] = expenseCategory(
            category: catName,
            amount: (existingAmount + amountValue).toString(),
            color: catColor,
          );
        } else {
          // Add new category
          groupedData[catName] = expenseCategory(
            category: catName,
            amount: amountValue.toString(),
            color: catColor,
          );
        }
      }

      setState(() {
        expenses = groupedData.values.toList();
        isLoading = false;
      });
    } catch (e) {
      print("Error fetching expenses: $e");
    }
  }

  double totalExpense = 0;

  int selectedTabIndex = 0;

  int IncomeMonth = 0;
  int IncomeYear = 0;

  int monthExpense = 0;
  int yearExpense = 0;

  Future<void> _fetchIncome() async {
    setState(() {
      isLoading = true;
    });

    String uid = FirebaseAuth.instance.currentUser!.uid;
    DateTime now = DateTime.now();

    // Current month is 1 (January), Current year is 2026
    int currentMonth = now.month;
    int currentYear = now.year;

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection("Income")
          .get();

      int monthlyTotal = 0;
      int yearlyTotal = 0;

      for (var doc in snapshot.docs) {
        final data = doc.data();
        String dateStr = data['Date'] ?? ""; // e.g., "04-01-2026"
        int amount = int.tryParse(data['Amount'].toString()) ?? 0;

        // Split the string: [0] is Day, [1] is Month, [2] is Year
        List<String> dateParts = dateStr.split('-');

        if (dateParts.length == 3) {
          int docMonth = int.parse(dateParts[1]);
          int docYear = int.parse(dateParts[2]);

          // 1. Check for Year's Income
          if (docYear == currentYear) {
            yearlyTotal += amount;

            // 2. Check for Month's Income (must be same year AND same month)
            if (docMonth == currentMonth) {
              monthlyTotal += amount;
            }
          }
        }
      }

      setState(() {
        IncomeMonth = monthlyTotal;
        IncomeYear = yearlyTotal;
        isLoading = false;
      });
    } catch (e) {
      print("Error fetching income: $e");
      setState(() => isLoading = false);
    }
  }

  Future<void> _fetchExpWrtDate() async {
    setState(() {
      isLoading = true;
    });

    String uid = FirebaseAuth.instance.currentUser!.uid;
    DateTime now = DateTime.now();

    // Current month is 1 (January), Current year is 2026
    int currentMonth = now.month;
    int currentYear = now.year;

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection("Expense")
          .get();

      int monthlyTotal = 0;
      int yearlyTotal = 0;

      for (var doc in snapshot.docs) {
        final data = doc.data();
        String dateStr = data['Date'] ?? ""; // e.g., "04-01-2026"
        int amount = int.tryParse(data['Amount'].toString()) ?? 0;

        // Split the string: [0] is Day, [1] is Month, [2] is Year
        List<String> dateParts = dateStr.split('-');

        if (dateParts.length == 3) {
          int docMonth = int.parse(dateParts[1]);
          int docYear = int.parse(dateParts[2]);

          // 1. Check for Year's Income
          if (docYear == currentYear) {
            yearlyTotal += amount;

            // 2. Check for Month's Income (must be same year AND same month)
            if (docMonth == currentMonth) {
              monthlyTotal += amount;
            }
          }
        }
      }

      setState(() {
        monthExpense = monthlyTotal;
        yearExpense = yearlyTotal;
        isLoading = false;
      });
    } catch (e) {
      print("Error fetching income: $e");
      setState(() => isLoading = false);
    }
  }

  void initState() {
    csPref.getSharedValString("uName").then((value) {
      setState(() {
        uName = value;
      });
    });
    _fetchExpenses();
    _fetchIncome();
    _fetchExpWrtDate();
    // calculateTotalExpense();
    //  groupByCategory(expenses);

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () {
        SystemNavigator.pop();
        return Future.value(false);
      },
      child: Scaffold(
        backgroundColor: AppColors.themeColorWhite,
        body: Container(
          padding: EdgeInsets.fromLTRB(
            15,
            MediaQuery.of(context).size.height * 0.05,
            15,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Welcome Back", style: Styles.txtGreyMid),
                        Text(uName, style: Styles.txtBoldBlackMid),
                      ],
                    ),
                    Spacer(),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (BuildContext context) => ProfileScreen(),
                          ),
                        );
                      },
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(60),

                        child: Image.asset(
                          'assets/images/user.png',
                          height: 65,
                          width: 65,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 15),
              Text("Manage your \nexpenses", style: Styles.txtBoldBlack),
              SizedBox(height: 12),

              isLoading == true
                  ? Expanded(
                      child: Center(
                        child: SpinKitCircle(
                          color: AppColors.themeColorOrange,
                          size: 100,
                        ),
                      ),
                    )
                  : Column(
                      children: [
                        Container(
                          padding: EdgeInsets.all(15),
                          decoration: Styles.boxBorderGrey,
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "Expenses",
                                        style: Styles.txtBoldBlackMid,
                                      ),
                                      Text(
                                        "$firstOfMonth - $lastOfMonth",
                                        style: Styles.txtGreySmall,
                                      ),
                                    ],
                                  ),
                                  Spacer(),
                                  Text(
                                    "₹$totalExpense",
                                    style: Styles.txtBoldOrange,
                                  ),
                                ],
                              ),
                              SizedBox(height: 15),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  //  Pie Chart (Left)
                                  SizedBox(
                                    width: 160,
                                    height: 160,
                                    child: ExpensePieChart(expenses: expenses),
                                  ),

                                  const SizedBox(width: 20),

                                  //  Category List (Right)
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: expenses.map((e) {
                                        return Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: 12,
                                          ),
                                          child: Row(
                                            children: [
                                              Container(
                                                width: 12,
                                                height: 12,
                                                decoration: BoxDecoration(
                                                  color: e.color,
                                                  borderRadius:
                                                      BorderRadius.circular(2),
                                                ),
                                              ),
                                              SizedBox(width: 8),

                                              Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.start,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,

                                                children: [
                                                  Text(
                                                    e.category,
                                                    style: Styles
                                                        .txtBoldBlackSmall,
                                                  ),

                                                  Text(
                                                    "₹${e.amount}",
                                                    style: Styles.txtGreySmall,
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 25),
                        Container(
                          margin: EdgeInsets.fromLTRB(10, 0, 10, 0),
                          child: Row(
                            children: [
                              GestureDetector(
                                onTap: () {
                                  setState(() {
                                    selectedTabIndex = 0;
                                  });
                                },
                                child: Container(
                                  height: 50,
                                  width:
                                      MediaQuery.of(context).size.width * 0.4,
                                  decoration: selectedTabIndex == 0
                                      ? Styles.roundedOrangeBoxStyle
                                      : Styles.roundedTransparentBoxStyle,
                                  child: Center(
                                    child: Text(
                                      "This Month",
                                      style: selectedTabIndex == 0
                                          ? Styles.txtMidWhiteSmall
                                          : Styles.txtBoldOrangeMid,
                                    ),
                                  ),
                                ),
                              ),
                              Spacer(),
                              GestureDetector(
                                onTap: () {
                                  setState(() {
                                    selectedTabIndex = 1;
                                  });
                                },
                                child: Container(
                                  height: 50,
                                  width:
                                      MediaQuery.of(context).size.width * 0.4,
                                  decoration: selectedTabIndex == 1
                                      ? Styles.roundedOrangeBoxStyle
                                      : Styles.roundedTransparentBoxStyle,
                                  child: Center(
                                    child: Text(
                                      "This Year",
                                      style: selectedTabIndex == 1
                                          ? Styles.txtMidWhiteSmall
                                          : Styles.txtBoldOrangeMid,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 25),
                        Container(
                          child: Row(
                            children: [
                              selectedTabIndex == 0
                                  ? GestureDetector(
                                      child: Container(
                                        padding: EdgeInsets.all(10),
                                        height: 105,
                                        width:
                                            MediaQuery.of(context).size.width *
                                            0.4,
                                        decoration: Styles.rectangularBoxStyle,
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              "Income",
                                              style: Styles.txtBoldBlackMid,
                                            ),
                                            SizedBox(height: 10),
                                            Text(
                                              "+ ₹$IncomeMonth",
                                              style: Styles.txtGreen,
                                            ),
                                            SizedBox(height: 5),

                                            Container(
                                              height: 12,
                                              width:
                                                  MediaQuery.of(
                                                    context,
                                                  ).size.width *
                                                  0.38,
                                              decoration: Styles.boxStyleBlue,
                                            ),
                                          ],
                                        ),
                                      ),
                                    )
                                  : GestureDetector(
                                      child: Container(
                                        padding: EdgeInsets.all(10),
                                        height: 105,
                                        width:
                                            MediaQuery.of(context).size.width *
                                            0.4,
                                        decoration: Styles.rectangularBoxStyle,
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              "Income",
                                              style: Styles.txtBoldBlackMid,
                                            ),
                                            SizedBox(height: 10),
                                            Text(
                                              "+ ₹$IncomeYear",
                                              style: Styles.txtGreen,
                                            ),
                                            SizedBox(height: 5),

                                            Container(
                                              height: 12,
                                              width:
                                                  MediaQuery.of(
                                                    context,
                                                  ).size.width *
                                                  0.38,
                                              decoration: Styles.boxStyleBlue,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),

                              Spacer(),
                              selectedTabIndex == 0
                                  ? GestureDetector(
                                      child: Container(
                                        padding: EdgeInsets.all(10),
                                        height: 105,
                                        width:
                                            MediaQuery.of(context).size.width *
                                            0.4,
                                        decoration: Styles.rectangularBoxStyle,
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              "Expenses",
                                              style: Styles.txtBoldBlackMid,
                                            ),
                                            SizedBox(height: 10),
                                            Text(
                                              "+ ₹$monthExpense",
                                              style: Styles.redTxtStyle,
                                            ),
                                            SizedBox(height: 5),

                                            Container(
                                              height: 12,
                                              width:
                                                  MediaQuery.of(
                                                    context,
                                                  ).size.width *
                                                  0.38,
                                              decoration: Styles.boxStyleOrange,
                                            ),
                                          ],
                                        ),
                                      ),
                                    )
                                  : GestureDetector(
                                      child: Container(
                                        padding: EdgeInsets.all(10),
                                        height: 105,
                                        width:
                                            MediaQuery.of(context).size.width *
                                            0.4,
                                        decoration: Styles.rectangularBoxStyle,
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              "Expenses",
                                              style: Styles.txtBoldBlackMid,
                                            ),
                                            SizedBox(height: 10),
                                            Text(
                                              "+ ₹$yearExpense",
                                              style: Styles.redTxtStyle,
                                            ),
                                            SizedBox(height: 5),

                                            Container(
                                              height: 12,
                                              width:
                                                  MediaQuery.of(
                                                    context,
                                                  ).size.width *
                                                  0.38,
                                              decoration: Styles.boxStyleOrange,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                            ],
                          ),
                        ),
                        SizedBox(height: 25),
                        Container(
                          padding: EdgeInsets.all(12),
                          height: 65,
                          width: MediaQuery.of(context).size.width * 0.9,
                          decoration: Styles.orangeRectStyle,
                          child: Row(
                            children: [
                              Image.asset(
                                'assets/images/thumbs.png',
                                width: 50,
                                height: 50,
                              ),
                              SizedBox(width: 12),
                              Text(
                                "Your expense plan looks good",
                                style: Styles.txtMidWhiteMini,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
            ],
          ),
        ),
      ),
    );
  }
}

class ExpensePieChart extends StatelessWidget {
  final List<expenseCategory> expenses;

  const ExpensePieChart({super.key, required this.expenses});

  @override
  Widget build(BuildContext context) {
    // 1. Parse String to Double to calculate the total
    final double total = expenses.fold(0, (sum, item) {
      return sum + (double.tryParse(item.amount) ?? 0.0);
    });

    if (total == 0) return const Center(child: Text("No Data"));

    return PieChart(
      PieChartData(
        sectionsSpace: 2,
        centerSpaceRadius: 35,
        sections: expenses.map((expense) {
          // 2. Parse String to Double for each specific slice
          final double amountValue = double.tryParse(expense.amount) ?? 0.0;
          final percent = (amountValue / total) * 100;

          return PieChartSectionData(
            color: expense.color,
            value: amountValue, // Requires a double
            radius: 45,
            title: "${percent.toStringAsFixed(0)}%",
            titleStyle: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          );
        }).toList(),
      ),
    );
  }
}
