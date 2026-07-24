import 'package:expense_tracker/models/expense_model.dart';
import 'package:expense_tracker/services/expense_service.dart';
import 'package:flutter/material.dart';

class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({super.key, this.expense});
  final ExpenseModel? expense;

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final ExpenseService _expenseService = ExpenseService();

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  String _selectedCategory = "Food";
  String _selectedType = "Expense";
  DateTime _selectedDate = DateTime.now();
  
  bool isLoading = false;

 @override
void initState(){
  super.initState();


  if(widget.expense != null){
    final expense = widget.expense!;

    _titleController.text = expense.title;
    _amountController.text = expense.amount.toString();
    _noteController.text = expense.note;
    _selectedCategory = expense.category;
    _selectedDate = expense.date; 
    _selectedType = expense.type;

  }
}



  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  static const List<String> categories = [
    "Food",
    "Transport",
    "Shopping",
    "Bills",
    "Entertainment",
    "Others",
  ];

  Future<void> _pickDate() async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (pickedDate != null) {
      setState(() {
        _selectedDate = pickedDate;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Expense"),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            children: [
              const SizedBox(height: 16),
              TextField(
                controller: _titleController,
                keyboardType: TextInputType.name,
                decoration: InputDecoration(
                  labelText: 'Title',

                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide(color: Colors.green, width: 1),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide(color: Colors.green, width: 2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _amountController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: 'Amount',

                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: BorderSide(color: Colors.green, width: 1),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: BorderSide(color: Colors.green, width: 2),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 10),

                  Expanded(
                    child: DropdownMenu<String>(
                      initialSelection: _selectedCategory,
                      menuStyle: MenuStyle(
                        shape: WidgetStatePropertyAll(
                          RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                            side: BorderSide(color: Colors.green),
                          ),
                        ),
                      ),
                      label: const Text("Category"),
                      onSelected: (value) {
                        if (value == null) return;
                        setState(() {
                          _selectedCategory = value;
                        });
                      },
                      dropdownMenuEntries: categories
                          .map(
                            (category) => DropdownMenuEntry(
                              value: category,
                              label: category,
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  ChoiceChip(
                    label: const Text("Expense"),
                    selectedColor: Colors.red.shade100,
                    selected: _selectedType == "Expense",
                    onSelected: (_) {
                      setState(() {
                        _selectedType = "Expense";
                      });
                    },
                  ),
                  const SizedBox(width: 10),
                  ChoiceChip(
                    label: const Text("Income"),
                    selectedColor: Colors.green.shade100,
                    selected: _selectedType == "Income",
                    onSelected: (_) {
                      setState(() {
                        _selectedType = "Income";
                      });
                    },
                  ),
                ],
              ),
              SizedBox(height: 16),
              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.green),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today, color: Colors.green),
                      const SizedBox(width: 10),
                      Text(
                        "${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}",
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 16),
              TextField(
                controller: _noteController,
                keyboardType: TextInputType.text,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: "Note",

                  hintText: "Write a note here...",
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: const BorderSide(color: Colors.green),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: const BorderSide(color: Colors.green, width: 2),
                  ),
                ),
              ),
              SizedBox(height: 5),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    try {
                      final title = _titleController.text.trim();
                      final amount = double.tryParse(
                        _amountController.text.trim(),
                      );
                      final note = _noteController.text.trim();

                      if (title.isEmpty || amount == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              "Please enter a valid title and amount",
                            ),
                          ),
                        );

                        return;
                      }
                      setState(() {
                        isLoading = true;
                      });

                      final expense = ExpenseModel(
                        id: widget.expense?.id ?? "",
                        title: title,
                        amount: amount,
                        category: _selectedCategory.toString(),
                        type: _selectedType,
                        date: _selectedDate,
                        note: note,
                      );

                      if(widget.expense == null){
                        await _expenseService.addExpense(expense);
                      } else {
                        await _expenseService.updateExpense(expense);
                      }
                      ScaffoldMessenger.of(context).showSnackBar(
                       const SnackBar(content: Text("Expense added successfully")),
                      );
                      Navigator.pop(context, true);

                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            e.toString().replaceFirst("Exception: ", ""),
                          ),
                        ),
                      );
                    }finally{
                      setState(() {
                        isLoading = false;
                      });
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: Colors.green,
                  ),
                  child: isLoading ? CircularProgressIndicator(
                    color: Colors.white,
                    constraints: BoxConstraints(
                      maxHeight: 30, 
                      maxWidth: 30,
                      minHeight: 30, 
                      minWidth: 30
                    ),
                  ) : Text( widget.expense == null ? "Save Expense" : "Update Expense"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
