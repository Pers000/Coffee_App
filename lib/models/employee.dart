class Employee {
  final String id;
  final String name;
  final double salary;
  final List<Attendance> attendance;

  Employee({
    required this.id,
    required this.name,
    required this.salary,
    required this.attendance,
  });
}

class Attendance {
  final DateTime timeIn;
  final DateTime? timeOut;

  Attendance({required this.timeIn, this.timeOut});
}
