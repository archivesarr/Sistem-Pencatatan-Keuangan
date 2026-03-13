import 'package:flutter/material.dart';
import 'package:flutter_application_4/models/transaction.dart';

class AddTransactionPage extends StatefulWidget {
  final Function(Transaction) onSave;

  AddTransactionPage({required this.onSave});

  @override
  _AddTransactionPageState createState() => _AddTransactionPageState();
}

class _AddTransactionPageState extends State<AddTransactionPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _firstMonthController = TextEditingController();
  final TextEditingController _lastMonthController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  // Fungsi untuk memilih tanggal
  Future<void> _selectDate(BuildContext context, TextEditingController controller) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (pickedDate != null) {
      controller.text = pickedDate.toIso8601String().split('T').first; // Format YYYY-MM-DD
    }
  }

  void saveData() {
    if (_formKey.currentState!.validate()) {
      final String name = _nameController.text;
      final String firstMonth = _firstMonthController.text;
      final String lastMonth = _lastMonthController.text;
      final double? amount = double.tryParse(_amountController.text);

      if (name.isNotEmpty &&
          firstMonth.isNotEmpty &&
          lastMonth.isNotEmpty &&
          amount != null) {
        widget.onSave(Transaction(
          name: name,
          firstMonth: firstMonth,
          lastMonth: lastMonth,
          amount: amount,
          lastModified: DateTime.now().toIso8601String(),
        ));
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Add Transaction'),
        backgroundColor: const Color.fromARGB(255, 247, 249, 250), // Konsisten dengan tampilan
      ),
      body: Container(
        color: Colors.lightBlue[50],
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Add Your Budget',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blue[800]),
              ),
              SizedBox(height: 20),
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Budget Name',
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Name cannot be empty';
                  }
                  if (value.length < 3) {
                    return 'Name must be at least 3 characters';
                  }
                  return null;
                },
              ),
              SizedBox(height: 10),
              TextFormField(
                controller: _firstMonthController,
                readOnly: true,
                onTap: () => _selectDate(context, _firstMonthController),
                decoration: InputDecoration(
                  labelText: 'First Month (YYYY-MM-DD)',
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'First Month cannot be empty';
                  }
                  return null;
                },
              ),
              SizedBox(height: 10),
              TextFormField(
                controller: _lastMonthController,
                readOnly: true,
                onTap: () => _selectDate(context, _lastMonthController),
                decoration: InputDecoration(
                  labelText: 'Last Month (YYYY-MM-DD)',
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Last Month cannot be empty';
                  }
                  return null;
                },
              ),
              SizedBox(height: 10),
              TextFormField(
                controller: _amountController,
                decoration: InputDecoration(
                  labelText: 'Total Budget Amount (USD)',
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty || double.tryParse(value) == null) {
                    return 'Amount must be a valid number';
                  }
                  return null;
                },
              ),
              SizedBox(height: 20),
              Center(
                child: ElevatedButton(
                  onPressed: saveData,
                  child: Text('Submit'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 56, 235, 104),
                    padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                    textStyle: TextStyle(fontSize: 16),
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
