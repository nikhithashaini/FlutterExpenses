import 'package:flutter/material.dart';

// Entry point of the Flutter app
void main() {
  runApp(const ExpenseApp());
}

// Main app widget
class ExpenseApp extends StatelessWidget {
  const ExpenseApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Using MaterialApp to set the home screen
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: ExpenseListScreen(),
    );
  }
}

// Expense list screen (Stateful because data changes dynamically)
class ExpenseListScreen extends StatefulWidget {
  const ExpenseListScreen({Key? key}) : super(key: key);

  @override
  _ExpenseListScreenState createState() => _ExpenseListScreenState();
}

class _ExpenseListScreenState extends State<ExpenseListScreen> {
  // Controller to read input from TextField
  final TextEditingController _amountController = TextEditingController();

  // Variable to store selected date
  DateTime? _selectedDate;

  // List to store expenses (each expense has amount + date)
  final List<Map<String, dynamic>> _expenses = [];

  // Function to add expense to list
  void _addExpense() {
    final text = _amountController.text.trim();

    // Validation: check if amount or date is missing
    if (text.isEmpty || _selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter amount and select a date')),
      );
      return;
    }

    // Replace comma with dot (for decimal inputs)
    final normalized = text.replaceAll(',', '.');
    final double? amount = double.tryParse(normalized);

    if (amount != null) {
      setState(() {
        // Add new expense as a map
        _expenses.add({
          'amount': amount,
          'date':
              "${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}"
        });
      });

      // Clear input after adding
      _amountController.clear();
      _selectedDate = null;
    } else {
      // Show error if invalid number entered
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid number')),
      );
    }
  }

  //  Function to show date picker
  Future<void> _pickDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    // Update selected date if user picked one
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  // Calculate total amount using fold()
  double get _total => _expenses.fold(0.0, (prev, e) => prev + e['amount']);

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Define theme colors
    final Color primaryColor = Colors.teal.shade700;
    final Color backgroundColor = Colors.teal.shade50;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text('💰 Expense List'),
        backgroundColor: primaryColor,
        centerTitle: true,
        elevation: 3,

        // Refresh icon to clear all expenses
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            tooltip: 'Clear All Expenses',
            onPressed: () {
              if (_expenses.isNotEmpty) {
                setState(() {
                  _expenses.clear();
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('All expenses cleared!')),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('No expenses to clear')),
                );
              }
            },
          ),
        ],
      ),

      //Body part of UI
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            //  TextField for amount input with date picker + add icon
            TextField(
              controller: _amountController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Enter amount',
                hintText: 'e.g. 250.00',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: primaryColor, width: 2),
                ),

                // Suffix icons: date picker + add button
                suffixIcon: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Calendar icon for picking date
                    IconButton(
                      icon: const Icon(Icons.date_range),
                      color: Colors.grey[700],
                      onPressed: () => _pickDate(context),
                    ),
                    //  Add expense icon
                    IconButton(
                      icon: Icon(Icons.add_circle, color: primaryColor),
                      onPressed: _addExpense,
                    ),
                  ],
                ),
              ),
              onSubmitted: (_) => _addExpense(),
            ),

            // Show selected date below text field
            if (_selectedDate != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  "Selected Date: ${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}",
                  style: TextStyle(
                      color: primaryColor, fontWeight: FontWeight.w600),
                ),
              ),

            const SizedBox(height: 12),

            //  Card showing total expense
            Card(
              color: Colors.white,
              elevation: 3,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
              child: ListTile(
                leading: const Icon(Icons.attach_money, color: Colors.green),
                title: const Text('Total'),
                trailing: Text(
                  _total.toStringAsFixed(2),
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: primaryColor),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Expense list view
            Expanded(
              child: _expenses.isEmpty
                  ? const Center(
                      child: Text(
                        'No expenses yet! 📝',
                        style: TextStyle(fontSize: 18, color: Colors.black54),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _expenses.length,
                      itemBuilder: (context, index) {
                        final expense = _expenses[index];

                        // Each expense displayed as a rounded card
                        return Card(
                          margin: const EdgeInsets.symmetric(
                              vertical: 5, horizontal: 8),
                          color: Colors.white,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                          elevation: 2,
                          child: ListTile(
                            leading: Icon(Icons.calendar_today,
                                color: primaryColor),
                            title: Text(
                              '₹${expense['amount'].toStringAsFixed(2)}',
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text('Date: ${expense['date']}'),
                            trailing: IconButton(
                              icon:
                                  const Icon(Icons.delete, color: Colors.red),
                              onPressed: () {
                                setState(() {
                                  _expenses.removeAt(index);
                                });
                              },
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}