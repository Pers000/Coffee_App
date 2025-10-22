import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kaffy_coffee/models/employee.dart';
import 'package:kaffy_coffee/providers/app_provider.dart';
import 'package:kaffy_coffee/widgets/custom_button.dart';

class AdministrationScreen extends StatelessWidget {
  const AdministrationScreen({Key? key}) : super(key: key);

  void _addEditEmployee(BuildContext context, {Employee? employee}) async {
    final nameController = TextEditingController(text: employee?.name ?? '');
    final salaryController =
        TextEditingController(text: (employee?.salary ?? 0.0).toString());

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text(employee == null ? 'Add Employee' : 'Edit Employee'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration:
                          const InputDecoration(labelText: 'Employee Name'),
                    ),
                    TextField(
                      controller: salaryController,
                      decoration: const InputDecoration(labelText: 'Salary'),
                      keyboardType: TextInputType.number,
                    ),
                  ],
                ),
              ),
              actions: [
                CustomButton(
                  text: 'Save',
                  onPressed: () {
                    if (nameController.text.isNotEmpty) {
                      double salary =
                          double.tryParse(salaryController.text) ?? 0.0;
                      if (employee == null) {
                        Provider.of<AppProvider>(context, listen: false)
                            .addEmployee(nameController.text, salary);
                      } else {
                        final index =
                            Provider.of<AppProvider>(context, listen: false)
                                .employees
                                .indexWhere((e) => e.id == employee.id);
                        if (index != -1) {
                          Provider.of<AppProvider>(context, listen: false)
                              .employees[index] = Employee(
                            id: employee.id,
                            name: nameController.text,
                            salary: salary,
                            attendance: employee.attendance,
                          );
                          Provider.of<AppProvider>(context, listen: false)
                              .notifyListeners();
                        }
                      }
                      Navigator.pop(context);
                    }
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _removeEmployee(BuildContext context, Employee employee) {
    Provider.of<AppProvider>(context, listen: false).employees.remove(employee);
    Provider.of<AppProvider>(context, listen: false).notifyListeners();
  }

  @override
  Widget build(BuildContext context) {
    final employees = Provider.of<AppProvider>(context).employees;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Administration'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pushNamed(context, '/menu'),
        ),
      ),
      body: employees.isEmpty
          ? const Center(child: Text('No employees added yet.'))
          : ListView.builder(
              itemCount: employees.length,
              itemBuilder: (context, index) {
                final employee = employees[index];
                return ListTile(
                  title: Text(employee.name),
                  subtitle:
                      Text('Salary: \$${employee.salary.toStringAsFixed(2)}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CustomButton(
                        text: 'Edit',
                        onPressed: () =>
                            _addEditEmployee(context, employee: employee),
                      ),
                      CustomButton(
                        text: 'Remove',
                        onPressed: () => _removeEmployee(context, employee),
                      ),
                    ],
                  ),
                );
              },
            ),
      bottomNavigationBar: CustomButton(
        text: 'Add Employee',
        onPressed: () => _addEditEmployee(context),
      ),
    );
  }
}
