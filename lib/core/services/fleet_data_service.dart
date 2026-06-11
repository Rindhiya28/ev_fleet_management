import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';

/// Fleet Data Service � aggregate stats derived from the new EV Fleet dataset.
/// All figures are computed from the CSV dataset loaded from assets.
class FleetDataService {
  FleetDataService._();
  static final FleetDataService instance = FleetDataService._();

  bool _initialized = false;

  final List<VehicleRecord> _vehicles = [];
  final List<DriverRecord> _drivers = [];
  final List<ChargingRecord> _chargingRecords = [];
  final List<SpeedRecord> _speedRecords = [];
  final List<MonthlyFinancial> _monthlyFinancials = [];
  final Map<String, double> _revenueByCompany = {};
  final Map<String, double> _expenseBreakdown = {};

  double _totalRevenue = 0.0;
  double _totalExpense = 0.0;
  double _totalChargingExpense = 0.0;
  int _vehiclesChargingCount = 0;
  int _totalViolations = 0;
  int _totalPenaltyCount = 0;
  double _totalPenaltyAmount = 0.0;
  String _mostPenalizedDriver = '';

  Future<void> initialize() async {
    if (_initialized) return;
    final csv = await rootBundle.loadString('assets/data/ev_fleet_dataset.csv');
    _loadFromCsv(csv);
    _initialized = true;
  }

  void _loadFromCsv(String csv) {
    final lines = const LineSplitter().convert(csv).where((line) => line.trim().isNotEmpty).toList();
    if (lines.length < 2) return;

    final headers = lines.first.split(',').map((h) => h.trim()).toList();
    final rows = lines.skip(1).map((line) => _parseCsvRow(line, headers)).toList();

    final vehicleMap = <String, _VehicleAggregate>{};
    final driverMap = <String, _DriverAggregate>{};
    final chargingRowMap = <String, Map<String, String>>{};
    final speedMap = <String, _SpeedAggregate>{};
    final companyRevenue = <String, double>{};
    final companyExpense = <String, double>{};
    final monthRevenue = <String, double>{};
    final monthExpense = <String, double>{};

    for (final row in rows) {
      final company = row['Company'] ?? 'Unknown';
      final carNumber = row['Car_Number'] ?? '';
      final driverName = row['Driver_Name'] ?? '';
      final driverId = row['Driver_ID'] ?? driverName;
      final model = row['Model_Name'] ?? '';
      final status = _parseVehicleStatus(row['Vehicle_Status'] ?? 'Active');
      final isCharging = (row['Charging_Status'] ?? '').toLowerCase() == 'charging';
      final currentStatus = isCharging ? VehicleStatus.charging : status;
      final income = _toDouble(row['Income']);
      final expense = _toDouble(row['Total_Expense']);
      final chargingExpense = _toDouble(row['Charging_Expense']);
      final overspeedCount = _toInt(row['Overspeed_Count']);
      final penaltyExpense = _toDouble(row['Penalty_Expense']);
      final currentSpeed = _toDouble(row['Current_Speed']);
      final distanceToday = _toDouble(row['Distance_Today_km']);
      final batteryCapacity = _toInt(row['Battery_Capacity_kWh']);
      final weight = _toInt(row['Vehicle_Weight_kg']);
      final motorPower = _toInt(row['Motor_Power_kW']);
      final batteryPct = _toDouble(row['Battery_Percentage']);
      final expectedRange = _toDouble(row['Expected_Range_km']);
      final city = row['City'] ?? '';
      final date = DateTime.tryParse(row['Date'] ?? '');
      final monthName = date != null ? _monthName(date.month) : 'Unknown';

      companyRevenue[company] = (companyRevenue[company] ?? 0.0) + income;
      companyExpense[company] = (companyExpense[company] ?? 0.0) + expense;
      monthRevenue[monthName] = (monthRevenue[monthName] ?? 0.0) + income;
      monthExpense[monthName] = (monthExpense[monthName] ?? 0.0) + expense;
      _totalRevenue += income;
      _totalExpense += expense;
      _totalChargingExpense += chargingExpense;
      _totalViolations += overspeedCount;
      _totalPenaltyAmount += penaltyExpense;
      _totalPenaltyCount += penaltyExpense > 0 ? 1 : 0;

      final vehicleAgg = vehicleMap.putIfAbsent(carNumber, () => _VehicleAggregate(
            carNumber: carNumber,
            driverId: driverId,
            driverName: driverName,
            company: company,
            model: model,
            batteryCapacityKwh: batteryCapacity,
            batteryPercentage: batteryPct,
            motorPowerKw: motorPower,
            weightKg: weight,
            status: currentStatus,
            latestStatusDate: date,
            totalIncome: 0.0,
            totalExpense: 0.0,
            predictedRange: expectedRange,
          ));
      vehicleAgg.totalIncome += income;
      vehicleAgg.totalExpense += expense;
      vehicleAgg.batteryPercentage = batteryPct;
      vehicleAgg.predictedRange = expectedRange;
      if (vehicleAgg.latestStatusDate == null || (date != null && date.isAfter(vehicleAgg.latestStatusDate!))) {
        vehicleAgg.status = currentStatus;
        vehicleAgg.latestStatusDate = date;
      }

      final driverAgg = driverMap.putIfAbsent(driverName, () => _DriverAggregate(
            driverId: driverId,
            name: driverName,
            carNumber: carNumber,
            company: company,
            totalRevenue: 0.0,
            totalExpense: 0.0,
            totalPenaltyAmount: 0.0,
            totalTrips: 0,
            totalDistance: 0.0,
            overspeedCount: 0,
            penaltyCount: 0,
          ));
      driverAgg.totalRevenue += income;
      driverAgg.totalExpense += expense;
      driverAgg.totalPenaltyAmount += penaltyExpense;
      driverAgg.totalTrips += 1;
      driverAgg.totalDistance += distanceToday;
      driverAgg.overspeedCount += overspeedCount;
      driverAgg.penaltyCount += penaltyExpense > 0 ? 1 : 0;

      final speedAgg = speedMap.putIfAbsent(driverName, () => _SpeedAggregate(
            driverName: driverName,
            carNumber: carNumber,
            maxSpeed: currentSpeed,
            overspeedCount: overspeedCount,
            penaltyCount: penaltyExpense > 0 ? 1 : 0,
            totalPenaltyAmount: penaltyExpense,
            lastLocation: city,
          ));
      if (currentSpeed > speedAgg.maxSpeed) {
        speedAgg.maxSpeed = currentSpeed;
      }
      speedAgg.overspeedCount += overspeedCount;
      speedAgg.penaltyCount += penaltyExpense > 0 ? 1 : 0;
      speedAgg.totalPenaltyAmount += penaltyExpense;
      speedAgg.lastLocation = city;

      final previousCharging = chargingRowMap[carNumber];
      if (previousCharging == null) {
        chargingRowMap[carNumber] = row;
      } else if (date != null) {
        final previousDate = DateTime.tryParse(previousCharging['Date'] ?? '');
        if (previousDate == null || previousDate.isBefore(date)) {
          chargingRowMap[carNumber] = row;
        }
      }
    }

    _vehicles
      ..clear()
      ..addAll(vehicleMap.values.map((agg) => VehicleRecord(
            carNumber: agg.carNumber,
            driverId: agg.driverId,
            driverName: agg.driverName,
            company: agg.company,
            model: agg.model,
            batteryCapacityKwh: agg.batteryCapacityKwh,
            batteryPercentage: agg.batteryPercentage,
            motorPowerKw: agg.motorPowerKw,
            weightKg: agg.weightKg,
            status: agg.status,
            totalIncome: agg.totalIncome,
            totalExpense: agg.totalExpense,
            predictedRange: agg.predictedRange,
          )));

    _drivers
      ..clear()
      ..addAll(driverMap.values.map((agg) => DriverRecord(
            driverId: agg.driverId,
            name: agg.name,
            carNumber: agg.carNumber,
            company: agg.company,
            totalRevenue: agg.totalRevenue,
            totalExpense: agg.totalExpense,
            totalPenaltyAmount: agg.totalPenaltyAmount,
            totalTrips: agg.totalTrips,
            totalDistance: agg.totalDistance,
            overspeedCount: agg.overspeedCount,
            penaltyCount: agg.penaltyCount,
          )));

    _chargingRecords
      ..clear()
      ..addAll(chargingRowMap.values.map((row) => ChargingRecord(
            carNumber: row['Car_Number'] ?? '',
            driverName: row['Driver_Name'] ?? '',
            isCharging: (row['Charging_Status'] ?? '').toLowerCase() == 'charging',
            unitsCharged: _toDouble(row['Units_Charged_kWh']),
            chargeRate: _toDouble(row['Charge_Rate_INR_per_kWh']),
            chargingExpense: _toDouble(row['Charging_Expense']),
          )));

    _speedRecords
      ..clear()
      ..addAll(speedMap.values.map((agg) => SpeedRecord(
            driverName: agg.driverName,
            carNumber: agg.carNumber,
            maxSpeed: agg.maxSpeed,
            overspeedCount: agg.overspeedCount,
            penaltyCount: agg.penaltyCount,
            totalPenaltyAmount: agg.totalPenaltyAmount,
            lastLocation: agg.lastLocation,
          )));

    _vehiclesChargingCount = _chargingRecords.where((r) => r.isCharging).length;
    final penaltySorted = driverMap.values.toList()
      ..sort((a, b) {
        final result = b.overspeedCount.compareTo(a.overspeedCount);
        if (result != 0) return result;
        final penaltyResult = b.totalPenaltyAmount.compareTo(a.totalPenaltyAmount);
        if (penaltyResult != 0) return penaltyResult;
        return a.name.compareTo(b.name);
      });
    _mostPenalizedDriver = penaltySorted.isNotEmpty ? penaltySorted.first.name : '';

    final sortedCompany = companyRevenue.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    _revenueByCompany
      ..clear()
      ..addEntries(sortedCompany.map((entry) => MapEntry(entry.key, entry.value)));

    final maintenance = (_totalExpense - _totalChargingExpense).clamp(0.0, double.infinity);
    final penaltyShare = _totalExpense <= 0 ? 0.0 : ((_totalPenaltyCount * 250) / _totalExpense);
    _expenseBreakdown
      ..clear()
      ..addAll({
        'Maintenance': maintenance <= 0 ? 0.0 : (maintenance / _totalExpense),
        'Charging': _totalExpense <= 0 ? 0.0 : (_totalChargingExpense / _totalExpense),
        'Penalty': penaltyShare,
      });

    final monthNames = monthRevenue.keys.toList()..sort((a, b) => _monthOrder(a).compareTo(_monthOrder(b)));
    _monthlyFinancials
      ..clear()
      ..addAll(monthNames.map((month) => MonthlyFinancial(month, monthRevenue[month] ?? 0.0, monthExpense[month] ?? 0.0)));
  }

  Map<String, String> _parseCsvRow(String line, List<String> headers) {
    final values = line.split(',');
    final row = <String, String>{};
    for (var i = 0; i < headers.length && i < values.length; i++) {
      row[headers[i]] = values[i].trim();
    }
    return row;
  }

  double _toDouble(String? value) {
    if (value == null || value.isEmpty) return 0.0;
    return double.tryParse(value.replaceAll(',', '')) ?? 0.0;
  }

  int _toInt(String? value) {
    if (value == null || value.isEmpty) return 0;
    return int.tryParse(value.replaceAll(',', '')) ?? 0;
  }

  VehicleStatus _parseVehicleStatus(String value) {
    final normalized = value.toLowerCase();
    if (normalized.contains('charging')) return VehicleStatus.charging;
    if (normalized.contains('garage') || normalized.contains('inactive')) return VehicleStatus.garage;
    return VehicleStatus.working;
  }

  String _monthName(int month) {
    const names = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return month >= 1 && month <= 12 ? names[month - 1] : 'Unknown';
  }

  int _monthOrder(String month) {
    const names = {
      'Jan': 1, 'Feb': 2, 'Mar': 3, 'Apr': 4, 'May': 5, 'Jun': 6,
      'Jul': 7, 'Aug': 8, 'Sep': 9, 'Oct': 10, 'Nov': 11, 'Dec': 12,
    };
    return names[month] ?? 99;
  }

  // --- KPI SUMMARY -----------------------------------------------------------
  int get totalVehicles => _vehicles.length;
  int get workingVehicles => _vehicles.where((v) => v.status == VehicleStatus.working).length;
  int get garageVehicles => _vehicles.where((v) => v.status == VehicleStatus.garage).length;
  int get chargingVehicles => _vehicles.where((v) => v.status == VehicleStatus.charging).length;

  double get totalRevenue => _totalRevenue;
  double get totalExpense => _totalExpense;
  double get netProfit => totalRevenue - totalExpense;

  // --- VEHICLES --------------------------------------------------------------
  List<VehicleRecord> get vehicles => _vehicles;
  Map<String, int> get vehicleCountByCompany {
    final counts = <String, int>{};
    for (final vehicle in _vehicles) {
      counts[vehicle.company] = (counts[vehicle.company] ?? 0) + 1;
    }
    return counts;
  }

  // --- DRIVERS ---------------------------------------------------------------
  List<DriverRecord> get drivers => _drivers;

  // --- CHARGING --------------------------------------------------------------
  double get totalChargingExpense => _totalChargingExpense;
  int get vehiclesCurrentlyCharging => _vehiclesChargingCount;

  List<ChargingRecord> get chargingRecords => _chargingRecords;

  int get vehiclesChargingCount => _chargingRecords.where((r) => r.isCharging).length;
  int get activeVehiclesCount => _vehicles.where((v) => v.status == VehicleStatus.working).length;

  // --- SPEED / PENALTIES -----------------------------------------------------
  int get totalViolations => _totalViolations;
  int get totalPenaltyCount => _totalPenaltyCount;
  double get totalPenaltyAmount => _totalPenaltyAmount;
  String get mostPenalizedDriver => _mostPenalizedDriver;

  List<SpeedRecord> get speedRecords => _speedRecords;

  // --- FINANCIAL -------------------------------------------------------------
  Map<String, double> get revenueByCompany => Map.unmodifiable(_revenueByCompany);

  Map<String, double> get expenseBreakdown => Map.unmodifiable(_expenseBreakdown);

  List<MonthlyFinancial> get monthlyFinancials => _monthlyFinancials;

  Map<String, double> estimateVehicleIncomeLastMonths(int months) {
    final available = monthlyFinancials.length;
    final take = months.clamp(1, available);
    final start = (available - take).clamp(0, available);
    final sumLast = monthlyFinancials.sublist(start).fold<double>(0, (s, m) => s + m.revenue);
    final totalRev = monthlyFinancials.fold<double>(0, (s, m) => s + m.revenue);
    if (totalRev <= 0) return {for (var v in vehicles) v.carNumber: 0.0};
    final ratio = sumLast / totalRev;
    return {for (var v in vehicles) v.carNumber: v.totalIncome * ratio};
  }

  double chargingExpenseLastMonths(int months) {
    final available = monthlyFinancials.length;
    final take = months.clamp(1, available);
    final start = (available - take).clamp(0, available);
    final sumLast = monthlyFinancials.sublist(start).fold<double>(0, (s, m) => s + m.revenue);
    final totalRev = monthlyFinancials.fold<double>(0, (s, m) => s + m.revenue);
    if (totalRev <= 0) return 0.0;
    return totalChargingExpense * (sumLast / totalRev);
  }

  Map<String, int> overspeedCountsPerDriver() => {for (var r in _speedRecords) r.driverName: r.overspeedCount};

  Map<String, double> chargingAndMaintenanceForCar(String carNumber) {
    final ch = _chargingRecords.where((c) => c.carNumber == carNumber).fold<double>(0, (s, r) => s + r.chargingExpense);
    final matching = _vehicles.where((v) => v.carNumber == carNumber);
    final vehicle = matching.isNotEmpty ? matching.first : null;
    final totalExp = vehicle == null ? 0.0 : vehicle.totalExpense;
    final maintenance = (totalExp - ch).clamp(0.0, double.infinity);
    return {'charging': ch, 'maintenance': maintenance};
  }

  List<Map<String, dynamic>> get topProfitableVehicles {
    final sorted = [..._vehicles]..sort((a, b) => b.profit.compareTo(a.profit));
    return sorted.take(5).map((vehicle) => {
          'car': vehicle.carNumber,
          'driver': vehicle.driverName,
          'profit': vehicle.profit,
        }).toList();
  }
}

// --- DATA MODELS -------------------------------------------------------------

enum VehicleStatus { working, garage, charging }

class VehicleRecord {
  final String carNumber;
  final String driverId;
  final String driverName;
  final String company;
  final String model;
  final int batteryCapacityKwh;
  final double batteryPercentage;
  final int motorPowerKw;
  final int weightKg;
  final VehicleStatus status;
  final double totalIncome;
  final double totalExpense;
  final double predictedRange;

  VehicleRecord({
    required this.carNumber,
    required this.driverId,
    required this.driverName,
    required this.company,
    required this.model,
    required this.batteryCapacityKwh,
    required this.batteryPercentage,
    required this.motorPowerKw,
    required this.weightKg,
    required this.status,
    required this.totalIncome,
    required this.totalExpense,
    required this.predictedRange,
  });

  double get profit => totalIncome - totalExpense;
  String get vehicleId => carNumber;
}

class DriverRecord {
  final String driverId;
  final String name;
  final String carNumber;
  final String company;
  final double totalRevenue;
  final double totalExpense;
  final double totalPenaltyAmount;
  final int totalTrips;
  final double totalDistance;
  final int overspeedCount;
  final int penaltyCount;

  DriverRecord({
    required this.driverId,
    required this.name,
    required this.carNumber,
    required this.company,
    required this.totalRevenue,
    required this.totalExpense,
    required this.totalPenaltyAmount,
    required this.totalTrips,
    required this.totalDistance,
    required this.overspeedCount,
    required this.penaltyCount,
  });

  double get profit => totalRevenue - totalExpense;
}

class ChargingRecord {
  final String carNumber;
  final String driverName;
  final bool isCharging;
  final double unitsCharged;
  final double chargeRate;
  final double chargingExpense;

  ChargingRecord({
    required this.carNumber,
    required this.driverName,
    required this.isCharging,
    required this.unitsCharged,
    required this.chargeRate,
    required this.chargingExpense,
  });
}

class SpeedRecord {
  final String driverName;
  final String carNumber;
  final double maxSpeed;
  final int overspeedCount;
  final int penaltyCount;
  final double totalPenaltyAmount;
  final String lastLocation;

  SpeedRecord({
    required this.driverName,
    required this.carNumber,
    required this.maxSpeed,
    required this.overspeedCount,
    required this.penaltyCount,
    required this.totalPenaltyAmount,
    required this.lastLocation,
  });
}

class MonthlyFinancial {
  final String month;
  final double revenue;
  final double expense;
  const MonthlyFinancial(this.month, this.revenue, this.expense);
  double get profit => revenue - expense;
}

class _VehicleAggregate {
  final String carNumber;
  final String driverId;
  final String driverName;
  final String company;
  final String model;
  final int batteryCapacityKwh;
  double batteryPercentage;
  final int motorPowerKw;
  final int weightKg;
  VehicleStatus status;
  DateTime? latestStatusDate;
  double totalIncome;
  double totalExpense;
  double predictedRange;

  _VehicleAggregate({
    required this.carNumber,
    required this.driverId,
    required this.driverName,
    required this.company,
    required this.model,
    required this.batteryCapacityKwh,
    required this.batteryPercentage,
    required this.motorPowerKw,
    required this.weightKg,
    required this.status,
    required this.latestStatusDate,
    required this.totalIncome,
    required this.totalExpense,
    required this.predictedRange,
  });
}

class _DriverAggregate {
  final String driverId;
  final String name;
  final String carNumber;
  final String company;
  double totalRevenue;
  double totalExpense;
  double totalPenaltyAmount;
  int totalTrips;
  double totalDistance;
  int overspeedCount;
  int penaltyCount;

  _DriverAggregate({
    required this.driverId,
    required this.name,
    required this.carNumber,
    required this.company,
    required this.totalRevenue,
    required this.totalExpense,
    required this.totalPenaltyAmount,
    required this.totalTrips,
    required this.totalDistance,
    required this.overspeedCount,
    required this.penaltyCount,
  });
}

class _SpeedAggregate {
  final String driverName;
  final String carNumber;
  double maxSpeed;
  int overspeedCount;
  int penaltyCount;
  double totalPenaltyAmount;
  String lastLocation;

  _SpeedAggregate({
    required this.driverName,
    required this.carNumber,
    required this.maxSpeed,
    required this.overspeedCount,
    required this.penaltyCount,
    required this.totalPenaltyAmount,
    required this.lastLocation,
  });
}
