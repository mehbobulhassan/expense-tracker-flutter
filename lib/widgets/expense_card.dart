import 'package:expense_tracker/models/expense_model.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ExpenseCard extends StatelessWidget {
  ExpenseCard({super.key, required this.expense, required this.onTap});
  final ExpenseModel expense;
  final VoidCallback onTap;

  final Map<String, IconData> categoryIcons = {
    "Food": Icons.restaurant,
    "Transport": Icons.directions_car,
    "Shopping": Icons.shopping_bag,
    "Bills": Icons.receipt,
    "Entertainment": Icons.sports_esports,
    "Others": Icons.category,
  };

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      elevation: 2,
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: expense.type == "Income"
              ? Colors.green.shade100
              : Colors.red.shade100,
          child: Icon(
            categoryIcons[expense.category] ?? Icons.category,
            color: expense.type == "Income"
                ? Colors.green
                : Colors.red,
          ),
        ),
        title: Text(expense.title, style: TextStyle(fontWeight: FontWeight.w600),),

        subtitle: Text("${expense.category} • ${DateFormat("dd MMM yyyy").format(expense.date)}"),
        trailing: Text( 
          "${expense.type == "Income" ? "+" : "-" }Rs.${expense.amount.toStringAsFixed(2)}",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
            color: expense.type == "Income" ? Colors.green : Colors.red,
          ),
        ),
      ),
    );
  }
}
