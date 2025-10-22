import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kaffy_coffee/models/employee.dart';
import 'package:kaffy_coffee/providers/app_provider.dart';
import 'package:kaffy_coffee/widgets/custom_button.dart';
import 'package:intl/intl.dart';

class AttendanceScreen extends StatelessWidget {
  const AttendanceScreen({Key? key}) : super(key: key);

  void _recordAttendance(BuildContext context, String action) async {
    final provider = Provider.of<AppProvider>(context, listen: false);
    final employees = provider.employees;
    if (employees.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No employees available.')));
      return;
    }

    String? selectedEmployeeId;
    DateTime? time = DateTime.now();

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('$action Attendance'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButton<String>(
                value: selectedEmployeeId ?? employees.first.id,
                items: employees
                    .map((e) =>
                        DropdownMenuItem(value: e.id, child: Text(e.name)))
                    .toList(),
                onChanged: (value) => selectedEmployeeId = value,
              ),
              Text('Time: ${DateFormat('hh:mm a').format(time!)}'),
            ],
          ),
          actions: [
            CustomButton(
              text: action == 'Login' ? 'Clock In' : 'Clock Out',
              onPressed: () {
                if (action == 'Login') {
                  provider.addAttendance(selectedEmployeeId!, time!, null);
                } else {
                  final index =
                      employees.indexWhere((e) => e.id == selectedEmployeeId);
                  if (index != -1 && employees[index].attendance.isNotEmpty) {
                    final lastAttendance = employees[index].attendance.last;
                    if (lastAttendance.timeOut == null) {
                      provider.addAttendance(
                          selectedEmployeeId!, lastAttendance.timeIn, time!);
                    }
                  }
                }
                Navigator.pop(context);
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final employees = provider.employees;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Attendance'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pushNamed(context, '/menu'),
        ),
      ),
      body: employees.isEmpty
          ? const Center(child: Text('No employees to display attendance.'))
          : ListView.builder(
              itemCount: employees.length,
              itemBuilder: (context, index) {
                final employee = employees[index];
                return ExpansionTile(
                  title: Text(employee.name),
                  children: employee.attendance
                      .map((att) => ListTile(
                            title: Text(
                                'In: ${DateFormat('hh:mm a').format(att.timeIn)}'),
                            subtitle: Text(att.timeOut != null
                                ? 'Out: ${DateFormat('hh:mm a').format(att.timeOut!)}'
                                : 'Not clocked out'),
                          ))
                      .toList(),
                );
              },
            ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            CustomButton(
              text: 'Login',
              onPressed: () => _recordAttendance(context, 'Login'),
            ),
            CustomButton(
              text: 'Logout',
              onPressed: () => _recordAttendance(context, 'Logout'),
            ),
          ],
        ),
      ),
    );
  }
}
