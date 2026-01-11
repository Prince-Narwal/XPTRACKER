import 'package:exptracker/services/dbService.dart';
import 'package:exptracker/services/sharedPref.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../styles/colors.dart';
import '../styles/styles.dart';

class ExpenseScreen extends StatefulWidget {
  final String referrer;
   ExpenseScreen({super.key, required this.referrer});

  @override
  State<ExpenseScreen> createState() => _ExpenseScreenState();
}

class _ExpenseScreenState extends State<ExpenseScreen> {
  final TextEditingController amountController = TextEditingController();
  String? selectedValue;
  List<String> items = ['Shopping', 'Grocery', 'Others'];

  final _formKey = GlobalKey<FormState>();

  String uID = '';

  final clsShared csPref = clsShared();

  String? dateError;

  DateTime? selectedDate; // Variable to store the picked date
  String formattedDate = "";

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(), // Default to current date
      firstDate: DateTime(2000), // Earliest date user can pick
      lastDate: DateTime.now(), // Latest date user can pick
      // Optional styling
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Colors.blue, // Header background color
              onPrimary: Colors.white, // Header text color
              onSurface: Colors.black, // Body text color
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
      });
      formattedDate = DateFormat('dd-MM-yyyy').format(selectedDate!);
    }
  }

  void checkValueExpense(BuildContext context) async {
    if (_formKey.currentState!.validate() &&
        selectedValue != null &&
        selectedDate != null) {
      Map<String, dynamic> addExpense = {
        "Amount": amountController.text,
        "Category": selectedValue,
        "Date": formattedDate,
      };
      await DatabaseMethods().addUserExpense(addExpense);
      setState(() {
        amountController.text="";

      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Your Expense added successfully!"),
          backgroundColor: AppColors.themeColorGreen,
        ),
      );
    }
    else if(selectedDate==null){
      setState(() {
        dateError="Please select a Date";
      });
    }
  }


  void checkValueIncome(BuildContext context) async {
    if (_formKey.currentState!.validate() &&

        selectedDate != null) {
      Map<String, dynamic> addIncome = {
        "Amount": amountController.text,
        "Date": formattedDate,
      };
      await DatabaseMethods().addUserIncome(addIncome);
      setState(() {
        amountController.text="";

      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Your Income added successfully!"),
          backgroundColor: AppColors.themeColorGreen,
        ),
      );
    }
    else if(selectedDate==null){
      setState(() {
        dateError="Please select a Date";
      });
    }
  }

  @override
  void initState() {
    // csPref.getSharedValString("uID").then((value){
    //   setState(() {
    //     uID=value;
    //
    //   });
    // });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.themeColorWhite,
      body: SingleChildScrollView(
        child: Container(
          padding: EdgeInsets.fromLTRB(15, 40, 15, 15),

          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.themeColorOrange,
                        ),
                        child: const Icon(
                          Icons.arrow_back_ios,
                          color: AppColors.themeColorWhite,
                          size: 22,
                        ),
                      ),
                    ),
                  ),

                  Text(widget.referrer=="expense"?"Add Expense":"Add Income", style: Styles.txtBoldBlack),
                ],
              ),
              SizedBox(height: 25),
              Center(
                child: Image.asset(
                  widget.referrer=="expense"? 'assets/images/expense.png':'assets/images/income.png',
                  width: 180,
                  height: 180,
                ),
              ),
              SizedBox(height: 20),

              Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Enter Amount", style: Styles.txtBoldBlackMid),
                    SizedBox(height: 5),
                    TextFormField(
                      cursorColor: AppColors.themeColorGrey,
                      keyboardType:TextInputType.number,

                      controller: amountController,
                      decoration: Styles().txtFormFieldStyleAdd(
                        label: 'Amount',
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "Please enter your Name";
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 20),

                    Text("Select Category", style: Styles.txtBoldBlackMid),
                    SizedBox(height: 7),
widget.referrer=="expense"?
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.themeColorGreyLight,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: DropdownButtonHideUnderline(


                        child: DropdownButtonFormField<String>(
                          decoration: InputDecoration(
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            errorBorder: InputBorder.none,
                            focusedErrorBorder: InputBorder.none,
                          ),

                          value: selectedValue,
                          validator: (value) { 
                            if (value == null || value.isEmpty) {
                              return "Please Select Category";
                            }
                            return null;
                          },

                          hint: Text("Select Category"),
                          isExpanded:
                              true, // Makes the dropdown take the full width
                          iconSize: 25,
                          icon: Icon(
                            Icons.arrow_drop_down,
                            color: Colors.black,
                          ),
                          items: items.map((String item) {
                            return DropdownMenuItem<String>(
                              value: item,
                              child: Text(item),
                            );
                          }).toList(),
                          onChanged: (String? newValue) {
                            setState(() {
                              selectedValue = newValue;
                            });
                            print("Selected: $selectedValue");
                          },
                        ),
                      ),
                    ):Container(),

                    widget.referrer=='expense'?
                    SizedBox(height: 20):SizedBox(height: 0,),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start ,
                      children: [
                        GestureDetector(
                          onTap: () async{
                           await  _selectDate(context);
                           if(selectedDate!=null){
                             setState(() {
                               dateError=null;
                             });
                           }

                          },
                          child: Row(
                            children: [
                              Container(
                                padding: EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppColors.themeColorOrange,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  Icons.calendar_today,
                                  size: 25,
                                  color: AppColors.themeColorWhite,
                                ),
                              ),
                              SizedBox(width: 10),
                              Text(
                                selectedDate == null
                                    ? "Choose a date"
                                    : formattedDate,
                                style: Styles.txtBoldBlackMid,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 2,),
                        if(dateError!=null)
                          Text(dateError!,style: Styles.errorTxtStyle,)

                      ],
                    ),
                    SizedBox(height: 30),
                  ],
                ),
              ),
              Center(
                child: Container(
                  width: MediaQuery.of(context).size.width * 0.6,
                  height: 45,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      foregroundColor: AppColors.themeColorWhite,
                      elevation: 3,
                      backgroundColor: AppColors.themeColorOrange,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () async {

                      widget.referrer=="expense"?checkValueExpense(context):checkValueIncome(context);




                    },
                    child: Text("Submit", style: Styles.txtMidWhiteSmall),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
