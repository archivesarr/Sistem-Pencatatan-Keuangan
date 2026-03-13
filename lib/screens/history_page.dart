import 'package:flutter/material.dart';
import 'package:flutter_application_4/screens/add_transaction.dart';
import 'package:flutter_application_4/screens/edit_transaction.dart';
import 'package:flutter_application_4/services/api_services.dart';
import 'package:flutter_application_4/models/transaction.dart';

class HistoryPage extends StatefulWidget {
  @override
  _HistoryPageState createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  List<Transaction> dataList = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchDataFromAPI();
  }

  Future<void> fetchDataFromAPI() async {
    try {
      final response = await ApiService.getBudgets();
      setState(() {
        dataList = response;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  void deleteData(int index) {
    setState(() {
      dataList.removeAt(index);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Data berhasil dihapus')),
    );
  }

  void saveData(dynamic _nameController, dynamic _firstMonthController, dynamic _lastMonthController, dynamic _amountController, dynamic _formKey) {
      if (_formKey.currentState!.validate()) {
        final String name = _nameController.text;
        final String firstMonth = _firstMonthController.text;
        final String lastMonth = _lastMonthController.text;
        final double? amount = double.tryParse(_amountController.text);

        if (name.isNotEmpty &&
            firstMonth.isNotEmpty &&
            lastMonth.isNotEmpty &&
            amount != null) {
          final newTransaction = Transaction(
            name: name,
            firstMonth: firstMonth,
            lastMonth: lastMonth,
            amount: amount,
            lastModified: DateTime.now().toIso8601String(),
          );

          // Mengembalikan data ke HistoryPage
          Navigator.pop(context, newTransaction);
        }
      }
    }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Halaman Histori'),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: fetchDataFromAPI,
          ),
        ],
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : dataList.isEmpty
              ? Center(child: Text('Data belum dimasukkan'))
              : SingleChildScrollView(
                  scrollDirection: Axis.vertical,
                  child: Column(
                    children: dataList.asMap().entries.map((entry) {
                      return Card(
                        margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                        elevation: 4,
                        color: Colors.lightBlue[50], // Background color for the card
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  entry.value.name,
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blue[800]),
                                ),
                              ),
                              SizedBox(width: 10),
                              Expanded(child: Text(entry.value.lastModified)),
                              SizedBox(width: 10),
                              Expanded(child: Text(entry.value.firstMonth)),
                              SizedBox(width: 10),
                              Expanded(child: Text(entry.value.lastMonth)),
                              SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  '\$${entry.value.amount.toStringAsFixed(2)}',
                                  style: TextStyle(color: Colors.green[700]),
                                ),
                              ),
                              SizedBox(width: 10),
                              Row(
                                children: [
                                  IconButton(
                                    icon: Icon(Icons.edit, color: Colors.blue),
                                    onPressed: () async {
                                      final result = await Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => EditTransactionPage(
                                            transaction: entry.value,
                                            index: entry.key,
                                          ),
                                        ),
                                      );

                                      if (result != null && result is Map<String, dynamic>) {
                                        setState(() {
                                          dataList[result['index']] = result['transaction'];
                                        });
                                      }
                                    },
                                  ),


                                  IconButton(
                                    icon: Icon(Icons.delete, color: Colors.red),
                                    onPressed: () => deleteData(entry.key),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
      floatingActionButton: FloatingActionButton(
  onPressed: () async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddTransactionPage(
          onSave: (transaction) {
            setState(() {
              dataList.add(transaction);
            });
          },
        ),
      ),
    );

    if (result != null && result is Transaction) {
      setState(() {
        dataList.add(result);
      });
    }
  },
  child: Icon(Icons.add),
  backgroundColor: Colors.blue,
),

    );
  }
}