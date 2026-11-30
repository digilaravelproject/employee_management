class CreateShiftRequestModel {
  final String name;
  final String code;
  final String shiftType;
  final String startTime;
  final String endTime;
  final bool crossMidnight;
  final bool breaksEnabled;
  final List<ShiftBreakRequestModel> breaks;
  final List<ShiftWorkingDayRequestModel> workingDays;
  final bool alternateOffEnabled;
  final String alternateOffDay;
  final String alternateOffPattern;
  final String status;

  // Optional fields for backward compatibility
  final String? description;
  final int? gracePeriodMinutes;
  final int? lateAfterMinutes;
  final int? minimumWorkingMinutes;
  final bool? earlyLeavingAllowed;
  final bool? autoMarkLate;
  final bool? autoMarkHalfDay;
  final int? lateThresholdMinutes;
  final int? halfDayAfterMinutes;
  final bool? overtimeEnabled;
  final int? overtimeStartsAfterMinutes;
  final int? minimumOvertimeMinutes;
  final String? overtimeCalculation;
  final bool? overtimeApprovalRequired;
  final List<int>? employeeIds;

  CreateShiftRequestModel({
    required this.name,
    required this.code,
    required this.shiftType,
    required this.startTime,
    required this.endTime,
    required this.crossMidnight,
    required this.breaksEnabled,
    required this.breaks,
    required this.workingDays,
    required this.alternateOffEnabled,
    required this.alternateOffDay,
    required this.alternateOffPattern,
    required this.status,
    this.description,
    this.gracePeriodMinutes,
    this.lateAfterMinutes,
    this.minimumWorkingMinutes,
    this.earlyLeavingAllowed,
    this.autoMarkLate,
    this.autoMarkHalfDay,
    this.lateThresholdMinutes,
    this.halfDayAfterMinutes,
    this.overtimeEnabled,
    this.overtimeStartsAfterMinutes,
    this.minimumOvertimeMinutes,
    this.overtimeCalculation,
    this.overtimeApprovalRequired,
    this.employeeIds,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'code': code,
      'shift_type': shiftType,
      'start_time': startTime,
      'end_time': endTime,
      'cross_midnight': crossMidnight,
      'breaks_enabled': breaksEnabled,
      'breaks': breaks.map((b) => b.toJson()).toList(),
      'working_days': workingDays.map((w) => w.toJson()).toList(),
      'alternate_off_enabled': alternateOffEnabled,
      'alternate_off_day': alternateOffDay,
      'alternate_off_pattern': alternateOffPattern,
      'status': status,
    };
  }
}

class ShiftBreakRequestModel {
  final String name;
  final String type; // e.g. "Paid", "Unpaid"
  final String startTime; // e.g. "01:00 PM"
  final String endTime; // e.g. "02:00 PM"

  ShiftBreakRequestModel({
    required this.name,
    required this.type,
    required this.startTime,
    required this.endTime,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'type': type,
      'start_time': startTime,
      'end_time': endTime,
    };
  }

  factory ShiftBreakRequestModel.fromJson(Map<String, dynamic> json) {
    return ShiftBreakRequestModel(
      name: json['name']?.toString() ?? '',
      type: json['type']?.toString() ?? 'Paid',
      startTime: json['start_time']?.toString() ?? '',
      endTime: json['end_time']?.toString() ?? '',
    );
  }
}

class ShiftWorkingDayRequestModel {
  final String day; // e.g. "Monday"
  final bool enabled;
  final String? startTime; // e.g. "09:00 AM" or null
  final String? endTime; // e.g. "06:00 PM" or null

  ShiftWorkingDayRequestModel({
    required this.day,
    required this.enabled,
    this.startTime,
    this.endTime,
  });

  Map<String, dynamic> toJson() {
    return {
      'day': day,
      'enabled': enabled,
      'start_time': startTime,
      'end_time': endTime,
    };
  }

  factory ShiftWorkingDayRequestModel.fromJson(Map<String, dynamic> json) {
    return ShiftWorkingDayRequestModel(
      day: json['day']?.toString() ?? '',
      enabled: json['enabled'] == true || json['enabled'] == 1 || json['enabled']?.toString() == 'true',
      startTime: json['start_time']?.toString(),
      endTime: json['end_time']?.toString(),
    );
  }
}
