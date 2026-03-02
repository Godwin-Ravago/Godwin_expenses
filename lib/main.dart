import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

/// ================= APP =================
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Expense App',
      // Using useMaterial3 for a modern look
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const ExpenseListScreen(),
    );
  }
}

/// ================= MODEL =================
class Expense {
  final String title; // Made final since we replace the object on edit
  final double amount;

  Expense({required this.title, required this.amount});
}

/// ================= EXPENSE LIST SCREEN =================
class ExpenseListScreen extends StatefulWidget {
  const ExpenseListScreen({super.key});

  @override
  State<ExpenseListScreen> createState() => _ExpenseListScreenState();
}

class _ExpenseListScreenState extends State<ExpenseListScreen> {
  final List<Expense> expenses = [
    Expense(title: "Food", amount: 200),
    Expense(title: "Transport", amount: 45),
    Expense(title: "Snacks", amount: 50),
    Expense(title: "Electric Bill", amount: 250),
  ];

  /// ADD EXPENSE
  Future<void> _addExpense() async {
    final result = await Navigator.push<Expense>(
      context,
      MaterialPageRoute(builder: (_) => const AddExpenseScreen()),
    );

    if (result != null) {
      setState(() {
        expenses.add(result);
      });
    }
  }

  /// EDIT EXPENSE
  Future<void> _editExpense(int index) async {
    final result = await Navigator.push<Expense>(
      context,
      MaterialPageRoute(
        builder: (_) => AddExpenseScreen(expense: expenses[index]),
      ),
    );

    if (result != null) {
      setState(() {
        expenses[index] = result;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Expense List"),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: expenses.isEmpty 
          ? const Center(child: Text("No expenses yet! Tap + to add."))
          : ListView.builder(
              itemCount: expenses.length,
              itemBuilder: (context, index) {
                final expense = expenses[index];
                return Card( // Added Card for better UI
                  margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  child: ListTile(
                    title: Text(expense.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text("₱${expense.amount.toStringAsFixed(2)}"),
                    trailing: const Icon(Icons.edit, size: 16),
                    onTap: () => _editExpense(index),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addExpense,
        child: const Icon(Icons.add),
      ),
    );
  }
}

/// ================= ADD / EDIT SCREEN =================
class AddExpenseScreen extends StatefulWidget {
  final Expense? expense;

  const AddExpenseScreen({super.key, this.expense});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController titleController;
  late TextEditingController amountController;

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController(text: widget.expense?.title ?? '');
    amountController = TextEditingController(
      text: widget.expense != null ? widget.expense!.amount.toString() : '',
    );
  }

  void _save() {
    if (_formKey.currentState?.validate() ?? false) {
      // Use tryParse to avoid crashing on invalid input
      final amount = double.tryParse(amountController.text) ?? 0.0;
      
      final newExpense = Expense(
        title: titleController.text.trim(),
        amount: amount,
      );

      Navigator.pop(context, newExpense);
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.expense != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? "Edit Expense" : "Add Expense"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: titleController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: "Title",
                  prefixIcon: Icon(Icons.description),
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value == null || value.trim().isEmpty ? "Title required" : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: amountController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: "Amount",
                  prefixIcon: Icon(Icons.payments),
                  prefixText: "₱ ",
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return "Enter amount";
                  final number = double.tryParse(value);
                  if (number == null || number <= 0) return "Enter a valid amount > 0";
                  return null;
                },
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity, // Makes button full width
                child: FilledButton(
                  onPressed: _save,
                  child: Text(isEdit ? "Update Expense" : "Add Expense"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}