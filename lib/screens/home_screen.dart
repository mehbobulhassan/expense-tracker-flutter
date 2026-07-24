import 'package:expense_tracker/models/expense_model.dart';
import 'package:expense_tracker/screens/add_expense_screen.dart';
import 'package:expense_tracker/screens/login_screen.dart';
import 'package:expense_tracker/services/auth_service.dart';
import 'package:expense_tracker/services/expense_service.dart';
import 'package:expense_tracker/widgets/balance_card.dart';
import 'package:expense_tracker/widgets/category_search_bar.dart';
import 'package:expense_tracker/widgets/expense_card.dart';
import 'package:expense_tracker/widgets/expense_search_bar.dart';
import 'package:expense_tracker/widgets/summary_card.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ExpenseService _expenseService = ExpenseService();
 
  List<ExpenseModel> _expenses = [];
  List<ExpenseModel> _filteredExpenses = [];

  //====================================

  String _selectedCategory = "All";
  String _searchQuery = "";

  void _applyFilters() {
    List<ExpenseModel> temp = _expenses;

    if (_searchQuery.isNotEmpty) {
      temp = temp.where((e) {
        return e.title.toLowerCase().contains(_searchQuery.toLowerCase());
      }).toList();
    }

    if (_selectedCategory != "All") {
      temp = temp.where((e) {
        return e.category == _selectedCategory;
      }).toList();
    }

    setState(() {
      _filteredExpenses = temp;
    });
  }

  //=======================================
  //========================================

  // double get totalIncome {
  //   return _expenses
  //       .where((e) => e.type == "Income")
  //       .fold(0.0, (sum, item) => sum + item.amount);
  // }

  // double get totalExpense {
  //   return _expenses
  //       .where((e) => e.type == "Expense")
  //       .fold(0.0, (sum, item) => sum + item.amount);
  // }

  // double get currentBalance {
  //   return totalIncome - totalExpense;
  // }

  //======================================

  double get monthlyIncome {
    final todayDate = DateTime.now();

    return _expenses
        .where(
          (e) =>
              e.date.month == todayDate.month &&
              e.date.year == todayDate.year &&
              e.type == "Income",
        )
        .fold(0.0, (sum, item) => sum + item.amount);
  }

  double get monthlyExpense {
    final todayDate = DateTime.now();

    return _expenses
        .where(
          (e) =>
              e.date.month == todayDate.month &&
              e.date.year == todayDate.year &&
              e.type == "Expense",
        )
        .fold(0.0, (sum, item) => sum + item.amount);
  }

  double get monthlyBalance {
    return monthlyIncome - monthlyExpense;
  }

  //======================================
  //======================================
  //======================================

  // search expens method

  void _searchExpense(String query) {
    _searchQuery = query;
    _applyFilters();

    // final searchQuery = query.toLowerCase();
    // if (searchQuery.isEmpty) {
    //   setState(() {
    //     _filteredExpenses = _expenses;
    //   });

    //   return;
    // }

    // List<ExpenseModel> filtered = _expenses
    //     .where((e) => e.title.toLowerCase().contains(searchQuery))
    //     .toList();
    // setState(() {
    //   _filteredExpenses = filtered;
    // });
  }

  //======================================
  //======================================
  //======================================

  @override
  void initState() {
    super.initState();
    _loadExpenses();
  }

  bool _isLoading = false;

  Future<void> _loadExpenses() async {
    try {
      if (!mounted) return;

      setState(() {
        _isLoading = true;
      });

      final loadedExpenses = await _expenseService.getExpenses();
      loadedExpenses.sort((a, b) => b.date.compareTo(a.date));

      if (!mounted) return;

      setState(() {
        _expenses = loadedExpenses;
        _filteredExpenses = loadedExpenses;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst("Exception: ", ""))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: Colors.white,
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color.fromARGB(255, 32, 126, 80),
                Colors.green,
              ],
            ),
          ),
        ),
        foregroundColor: Colors.white,
        
        title: Row(children: [
          const Text("Expense Tracker"), 
          IconButton(onPressed: (){
           AuthService().logout();
           Navigator.pushReplacement(context, MaterialPageRoute(builder: (context)=>LoginScreen()));
          }, icon: Icon(Icons.logout))
        ],),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(70),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: ExpenseSearchBar(
              onChanged: _searchExpense,
            ),
          ),
        ),
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: BalanceCard(balance: monthlyBalance),
          ),
          SliverToBoxAdapter(
            child: Row(
              children: [
                Expanded(
                  child: SummaryCard(
                    title: "Income",
                    amount: monthlyIncome,
                    color: Colors.green.shade100,
                    icon: Icons.trending_up,
                  ),
                ),
                Expanded(
                  child: SummaryCard(
                    title: "Expense",
                    amount: monthlyExpense,
                    color: Colors.red.shade100,
                    icon: Icons.trending_down,
                  ),
                ),
              ],
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 5)),
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.only(left: 12),
              child: Text(
                "Recent Transactions",
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 5)),
          SliverToBoxAdapter(
            child: CategoryFilterBar(
              selectedCategory: _selectedCategory,
              onCategorySelected: (category) {
                setState(() {
                  _selectedCategory = category;
                });

                _applyFilters();
              },
            ),
          ),
          if (_isLoading)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_filteredExpenses.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: Text("No expenses added yet")),
            )
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (itemContext, index) {
                  final expense = _filteredExpenses[index];
                  return Dismissible(
                    key: ValueKey(expense.id),
                    direction: DismissDirection.endToStart,
                    dismissThresholds: const {
                      DismissDirection.endToStart: 0.3,
                    },
                    confirmDismiss: (direction) async {
                      return await showDialog(
                        context: this.context,
                        builder: (context) => AlertDialog(
                          title: const Text("Delete Expense"),
                          content: const Text(
                            "Are you sure to delete this expense?",
                          ),
                          actions: [
                            TextButton(
                              onPressed: () {
                                Navigator.pop(context, false);
                              },
                              child: const Text(
                                "Cancel",
                                style: TextStyle(color: Colors.green),
                              ),
                            ),
                            ElevatedButton(
                              onPressed: () {
                                Navigator.pop(context, true);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                foregroundColor: Colors.white,
                              ),
                              child: const Text("Delete"),
                            ),
                          ],
                        ),
                      );
                    },
                    onDismissed: (direction) async {
                      final deletedExpense = expense;

                      setState(() {
                        _expenses.removeWhere(
                          (e) => e.id == deletedExpense.id,
                        );
                      });
                      _applyFilters();

                      try {
                        await _expenseService.deleteExpense(
                          deletedExpense.id,
                        );

                        if (!mounted) return;

                        ScaffoldMessenger.of(this.context).showSnackBar(
                          const SnackBar(
                            content: Text("Expense deleted Successfully."),
                          ),
                        );
                      } catch (e) {
                        if (!mounted) return;

                        setState(() {
                          _expenses.add(deletedExpense);
                        });
                        _applyFilters();

                        ScaffoldMessenger.of(this.context).showSnackBar(
                          SnackBar(content: Text(e.toString())),
                        );
                      }
                    },
                    background: Container(
                      color: Colors.red,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      alignment: Alignment.centerRight,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          const Icon(Icons.delete_rounded, color: Colors.white),
                          const SizedBox(width: 8),
                          const Text(
                            "Delete",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    child: ExpenseCard(
                      expense: expense,
                      onTap: () async {
                        final result = await Navigator.push(
                          this.context,
                          MaterialPageRoute(
                            builder: (_) => AddExpenseScreen(expense: expense),
                          ),
                        );

                        if (result == true) {
                          await _loadExpenses();
                        }
                      },
                    ),
                  );
                },
                childCount: _filteredExpenses.length,
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddExpenseScreen()),
          );
          if (result == true) {
            await _loadExpenses();
          }
        },

        // backgroundColor: Colors.green,
        //foregroundColor: Colors.white,
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              colors: [const Color.fromARGB(255, 32, 126, 80), Colors.green],
            ),
          ),
          child: const Icon(Icons.add, color: Colors.white),
        ),
      ),
    );
  }
}






































// import 'package:expense_tracker/models/expense_model.dart';
// import 'package:expense_tracker/screens/add_expense_screen.dart';


// import 'package:expense_tracker/services/expense_service.dart';
// import 'package:expense_tracker/widgets/balance_card.dart';
// import 'package:expense_tracker/widgets/category_search_bar.dart';
// import 'package:expense_tracker/widgets/expense_card.dart';
// import 'package:expense_tracker/widgets/expense_search_bar.dart';
// import 'package:expense_tracker/widgets/summary_card.dart';
// import 'package:flutter/material.dart';

// class HomeScreen extends StatefulWidget {
//   const HomeScreen({super.key});

//   @override
//   State<HomeScreen> createState() => _HomeScreenState();
// }

// class _HomeScreenState extends State<HomeScreen> {
  

//   final ExpenseService _expenseService = ExpenseService();
//   List<ExpenseModel> _expenses = [];
//   List<ExpenseModel> _filteredExpenses = [];

//   //====================================

//   String _selectedCategory = "All";
//   String _searchQuery = "";

//   void _applyFilters() {
//   List<ExpenseModel> temp = _expenses;

//   if (_searchQuery.isNotEmpty) {
//     temp = temp.where((e) {
//       return e.title.toLowerCase().contains(_searchQuery.toLowerCase());
//     }).toList();
//   }

//   if (_selectedCategory != "All") {
//     temp = temp.where((e) {
//       return e.category == _selectedCategory;
//     }).toList();
//   }

//   setState(() {
//     _filteredExpenses = temp;
//   });
// }

//   //=======================================
//   //========================================

//   // double get totalIncome {
//   //   return _expenses
//   //       .where((e) => e.type == "Income")
//   //       .fold(0.0, (sum, item) => sum + item.amount);
//   // }

//   // double get totalExpense {
//   //   return _expenses
//   //       .where((e) => e.type == "Expense")
//   //       .fold(0.0, (sum, item) => sum + item.amount);
//   // }

//   // double get currentBalance {
//   //   return totalIncome - totalExpense;
//   // }

//   //======================================

//   double get monthlyIncome {
//     final todayDate = DateTime.now();

//     return _expenses
//         .where(
//           (e) =>
//               e.date.month == todayDate.month &&
//               e.date.year == todayDate.year &&
//               e.type == "Income",
//         )
//         .fold(0.0, (sum, item) => sum + item.amount);
//   }

//   double get monthlyExpense {
//     final todayDate = DateTime.now();

//     return _expenses
//         .where(
//           (e) =>
//               e.date.month == todayDate.month &&
//               e.date.year == todayDate.year &&
//               e.type == "Expense",
//         )
//         .fold(0.0, (sum, item) => sum + item.amount);
//   }

//   double get monthlyBalance {
//     return monthlyIncome - monthlyExpense;
//   }

//   //======================================
//   //======================================
//   //======================================

//   // search expens method

//   void _searchExpense(String query) {
//     _searchQuery = query;
//     _applyFilters();

//     // final searchQuery = query.toLowerCase();
//     // if (searchQuery.isEmpty) {
//     //   setState(() {
//     //     _filteredExpenses = _expenses;
//     //   });

//     //   return;
//     // }

//     // List<ExpenseModel> filtered = _expenses
//     //     .where((e) => e.title.toLowerCase().contains(searchQuery))
//     //     .toList();
//     // setState(() {
//     //   _filteredExpenses = filtered;
//     // });
//   }

//   //======================================
//   //======================================
//   //======================================

//   @override
//   void initState() {
//     super.initState();
//     _loadExpenses();
//   }

//   bool _isLoading = false;

//   Future<void> _loadExpenses() async {
//     try {
//       if (!mounted) return;

//       setState(() {
//         _isLoading = true;
//       });

//       final loadedExpenses = await _expenseService.getExpenses();
//       loadedExpenses.sort((a, b) => b.date.compareTo(a.date));

//       if (!mounted) return;

//       setState(() {
//         _expenses = loadedExpenses;
//         _filteredExpenses = loadedExpenses;
//         _isLoading = false;
//       });
//     } catch (e) {
//       if (!mounted) return;

//       setState(() {
//         _isLoading = false;
//       });

//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text(e.toString().replaceFirst("Exception: ", ""))),
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//        resizeToAvoidBottomInset: true,
//       backgroundColor: Colors.white,
//       appBar: AppBar(
//   flexibleSpace: Container(
//     decoration: const BoxDecoration(
//       gradient: LinearGradient(
//         colors: [
//           Color.fromARGB(255, 32, 126, 80),
//           Colors.green,
//         ],
//       ),
//     ),
//   ),
//   foregroundColor: Colors.white,
//   title: const Text("Expense Tracker"),
//   bottom: PreferredSize(
//     preferredSize: const Size.fromHeight(70),
//     child: Padding(
//       padding: const EdgeInsets.only(bottom: 10),
//       child: ExpenseSearchBar(
//         onChanged: _searchExpense,
//       ),
//     ),
//   ),
// ),
//       body: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           BalanceCard(balance: monthlyBalance),
//           Row(
//             children: [
//               Expanded(
//                 child: SummaryCard(
//                   title: "Income",
//                   amount: monthlyIncome,
//                   color: Colors.green.shade100,
//                   icon: Icons.trending_up,
//                 ),
//               ),
//               Expanded(
//                 child: SummaryCard(
//                   title: "Expense",
//                   amount: monthlyExpense,
//                   color: Colors.red.shade100,
//                   icon: Icons.trending_down,
//                 ),
//               ),
//             ],
//           ),
          
//           const SizedBox(height: 5),
//           const Padding(
//             padding: EdgeInsets.only(left: 12),
//             child: Text(
//               "Recent Transactions",
//               style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20),
//             ),
//           ),
//           SizedBox(height: 5),
//           CategoryFilterBar(
//             selectedCategory: _selectedCategory,
//             onCategorySelected: (category) {
//               setState(() {
//                 _selectedCategory = category;
//               });
      
//               _applyFilters();
//             },
//           ),
//           Expanded(
//             child: _isLoading
//                 ? const Center(child: CircularProgressIndicator())
//                 : _filteredExpenses.isEmpty
//                 ? const Center(child: Text("No expenses added yet"))
//                 : ListView.builder(
//                     itemCount: _filteredExpenses.length,
//                     itemBuilder: (context, index) {
//                       final expense = _filteredExpenses[index];
//                       return Dismissible(
//                         key: ValueKey(expense.id),
//                         direction: DismissDirection.endToStart,
//                         dismissThresholds: const {
//                           DismissDirection.endToStart: 0.3,
//                         },
      
//                         confirmDismiss: (direction) async {
//                           return await showDialog(
//                             context: context,
//                             builder: (context) => AlertDialog(
//                               title: const Text("Delete Expense"),
//                               content: const Text(
//                                 "Are you sure to delete this expense?",
//                               ),
//                               actions: [
//                                 TextButton(
//                                   onPressed: () {
//                                     Navigator.pop(context, false);
//                                   },
//                                   child: const Text(
//                                     "Cancel",
//                                     style: TextStyle(color: Colors.green),
//                                   ),
//                                 ),
//                                 ElevatedButton(
//                                   onPressed: () {
//                                     Navigator.pop(context, true);
//                                   },
//                                   style: ElevatedButton.styleFrom(
//                                     backgroundColor: Colors.green,
//                                     foregroundColor: Colors.white,
//                                   ),
//                                   child: const Text("Delete"),
//                                 ),
//                               ],
//                             ),
//                           );
//                         },
//                         onDismissed: (direction) async {
//                           final deletedExpense = expense;
      
//                           setState(() {
//                             _expenses.removeWhere(
//                               (e) => e.id == deletedExpense.id,
//                             );
//                           });
//                           _applyFilters();
      
//                           try {
//                             await _expenseService.deleteExpense(
//                               deletedExpense.id,
//                             );
      
//                             if (!mounted) return;
      
//                             ScaffoldMessenger.of(context).showSnackBar(
//                               const SnackBar(
//                                 content: Text("Expense deleted Successfully."),
//                               ),
//                             );
//                           } catch (e) {
//                             if (!mounted) return;
      
//                             setState(() {
//                               _expenses.add(deletedExpense);
//                             }); 
//                             _applyFilters();
      
//                             ScaffoldMessenger.of(context).showSnackBar(
//                               SnackBar(content: Text(e.toString())),
//                             );
//                           }
//                         },
//                         background: Container(
//                           color: Colors.red,
      
//                           padding: const EdgeInsets.symmetric(horizontal: 20),
//                           alignment: Alignment.centerRight,
//                           child: Row(
//                             mainAxisAlignment: MainAxisAlignment.end,
//                             children: [
//                               Icon(Icons.delete_rounded, color: Colors.white),
//                               const SizedBox(width: 8),
//                               const Text(
//                                 "Delete",
//                                 style: TextStyle(
//                                   color: Colors.white,
//                                   fontWeight: FontWeight.bold,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
      
//                         child: ExpenseCard(
//                           expense: expense,
//                           onTap: () async {
//                             final result = await Navigator.push(
//                               context,
//                               MaterialPageRoute(
//                                 builder: (_) =>
//                                     AddExpenseScreen(expense: expense),
//                               ),
//                             );
      
//                             if (result == true) {
//                               await _loadExpenses();
//                             }
//                           },
//                         ),
//                       );
//                     },
//                   ),
//           ),
//         ],
//       ),
//       floatingActionButton: FloatingActionButton(
//         onPressed: () async {
//           final result = await Navigator.push(
//             context,
//             MaterialPageRoute(builder: (context) => const AddExpenseScreen()),
//           );
//           if (result == true) {
//             await _loadExpenses();
//           }
//         },

//         // backgroundColor: Colors.green,
//         //foregroundColor: Colors.white,
//         child: Container(
//           width: double.infinity,
//           height: double.infinity,
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(16),
//             gradient: LinearGradient(
//               colors: [const Color.fromARGB(255, 32, 126, 80), Colors.green],
//             ),
//           ),
//           child: const Icon(Icons.add, color: Colors.white),
//         ),
//       ),
//     );
//   }
// }
