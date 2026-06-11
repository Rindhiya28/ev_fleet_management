import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:http/http.dart' as http;
import '../../../core/theme/app_colors.dart';

class DriverDashboardScreen extends StatefulWidget {
  const DriverDashboardScreen({super.key});

  @override
  State<DriverDashboardScreen> createState() => _DriverDashboardScreenState();
}

class _DriverDashboardScreenState extends State<DriverDashboardScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _odometerController = TextEditingController();
  final _batteryController  = TextEditingController();
  final _speedController    = TextEditingController();

  // Dropdown selections
  String? _selectedModelType;
  String? _selectedRoadType;

  // Prediction result state
  bool    _isPredicting    = false;
  String? _predictionResult;   // e.g. "183.45 km"
  String? _errorMessage;

  // ── Dropdown display labels → backend values ──────────────────────────
  // Key   = what the user sees in the UI
  // Value = what the Flask backend expects
  static const Map<String, String> _modelTypeMap = {
    'Tata Nexon EV'  : 'Nexon EV',
    'Tata Tiago EV'  : 'Tiago EV',
    'MG ZS EV'       : 'ZS EV',
    'Mahindra XUV400': 'XUV400',
    'BYD Atto 3'     : 'Atto 3',
  };

  static const Map<String, String> _roadTypeMap = {
    'City Road': 'City',
    'Highway'  : 'Highway',
    'Hilly Terrain': 'Hill',
  };

  // ── Backend URL ───────────────────────────────────────────────────────
  // Use 10.0.2.2 for Android emulator, 127.0.0.1 for web/desktop
  static const String _baseUrl = 'http://127.0.0.1:8000';

  @override
  void dispose() {
    _odometerController.dispose();
    _batteryController.dispose();
    _speedController.dispose();
    super.dispose();
  }

  // ── API Call ──────────────────────────────────────────────────────────
  Future<void> _onPredict() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isPredicting    = true;
      _predictionResult = null;
      _errorMessage    = null;
    });

    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/predict'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'model_name'        : _modelTypeMap[_selectedModelType!],
          'battery_percentage': double.parse(_batteryController.text.trim()),
          'current_speed'     : double.parse(_speedController.text.trim()),
          'odometer_km'       : double.parse(_odometerController.text.trim()),
          'road_type'         : _roadTypeMap[_selectedRoadType!],
        }),
      ).timeout(const Duration(seconds: 15));

      final json = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200) {
        final km = json['predicted_range_km'] as num;
        setState(() {
          _predictionResult = '${km.toStringAsFixed(1)} km';
        });
      } else {
        setState(() {
          _errorMessage = json['error'] ?? 'Server error ${response.statusCode}';
        });
      }
    } on http.ClientException catch (e) {
      setState(() => _errorMessage = 'Cannot reach server: ${e.message}');
    } catch (e) {
      setState(() => _errorMessage = 'Error: $e');
    } finally {
      setState(() => _isPredicting = false);
    }
  }

  void _onReset() {
    _formKey.currentState?.reset();
    _odometerController.clear();
    _batteryController.clear();
    _speedController.clear();
    setState(() {
      _selectedModelType = null;
      _selectedRoadType  = null;
      _predictionResult  = null;
      _errorMessage      = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.sectionAlt,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _buildHeader(),
          const SizedBox(height: 24),
          LayoutBuilder(builder: (context, constraints) {
            if (constraints.maxWidth > 900) {
              return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(flex: 3, child: _buildFormCard()),
                const SizedBox(width: 20),
                Expanded(flex: 2, child: _buildResultCard()),
              ]);
            }
            return Column(children: [
              _buildFormCard(),
              const SizedBox(height: 20),
              _buildResultCard(),
            ]);
          }),
        ]),
      ),
    );
  }

  // ── Header ───────────────────────────────────────────────────────────────
  Widget _buildHeader() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.electric_car_rounded, color: AppColors.primary, size: 26),
        ),
        const SizedBox(width: 14),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
          Text('Driver Dashboard',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
          SizedBox(height: 2),
          Text('Enter trip parameters to get an ML-based prediction.',
              style: TextStyle(fontSize: 14, color: AppColors.textMuted)),
        ]),
      ]),
    ]).animate().fadeIn(duration: 400.ms);
  }

  // ── Form Card ────────────────────────────────────────────────────────────
  Widget _buildFormCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: Form(
        key: _formKey,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _sectionLabel('Vehicle & Trip Details'),
          const SizedBox(height: 20),

          // Row 1: Odometer + Battery
          LayoutBuilder(builder: (context, constraints) {
            if (constraints.maxWidth > 560) {
              return Row(children: [
                Expanded(child: _buildOdometerField()),
                const SizedBox(width: 16),
                Expanded(child: _buildBatteryField()),
              ]);
            }
            return Column(children: [
              _buildOdometerField(),
              const SizedBox(height: 16),
              _buildBatteryField(),
            ]);
          }),
          const SizedBox(height: 16),

          // Row 2: Speed + Model Type
          LayoutBuilder(builder: (context, constraints) {
            if (constraints.maxWidth > 560) {
              return Row(children: [
                Expanded(child: _buildSpeedField()),
                const SizedBox(width: 16),
                Expanded(child: _buildModelTypeDropdown()),
              ]);
            }
            return Column(children: [
              _buildSpeedField(),
              const SizedBox(height: 16),
              _buildModelTypeDropdown(),
            ]);
          }),
          const SizedBox(height: 16),

          _buildRoadTypeDropdown(),
          const SizedBox(height: 28),

          Row(children: [
            Expanded(child: _buildPredictButton()),
            const SizedBox(width: 12),
            _buildResetButton(),
          ]),
        ]),
      ),
    ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.04, end: 0);
  }

  // ── Fields ───────────────────────────────────────────────────────────────
  Widget _buildOdometerField() => _InputField(
    label: 'Odometer Reading', hint: 'e.g. 12400', suffix: 'km',
    icon: Icons.speed_rounded, controller: _odometerController,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
    validator: (v) {
      if (v == null || v.trim().isEmpty) return 'Enter odometer reading';
      if (double.tryParse(v.trim()) == null) return 'Must be a number';
      return null;
    },
  );

  Widget _buildBatteryField() => _InputField(
    label: 'Battery Percent', hint: 'e.g. 78', suffix: '%',
    icon: Icons.battery_charging_full_rounded, controller: _batteryController,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
    validator: (v) {
      if (v == null || v.trim().isEmpty) return 'Enter battery percent';
      final val = double.tryParse(v.trim());
      if (val == null) return 'Must be a number';
      if (val < 0 || val > 100) return 'Must be 0–100';
      return null;
    },
  );

  Widget _buildSpeedField() => _InputField(
    label: 'Current Speed', hint: 'e.g. 60', suffix: 'km/h',
    icon: Icons.directions_car_rounded, controller: _speedController,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
    validator: (v) {
      if (v == null || v.trim().isEmpty) return 'Enter speed';
      if (double.tryParse(v.trim()) == null) return 'Must be a number';
      return null;
    },
  );

  Widget _buildModelTypeDropdown() => _DropdownField<String>(
    label: 'Model Type', hint: 'Select EV model',
    icon: Icons.electric_car_outlined,
    value: _selectedModelType,
    items: _modelTypeMap.keys.toList(),
    itemLabel: (v) => v,
    onChanged: (v) => setState(() => _selectedModelType = v),
    validator: (v) => v == null ? 'Select a model type' : null,
  );

  Widget _buildRoadTypeDropdown() => _DropdownField<String>(
    label: 'Road Type', hint: 'Select road condition',
    icon: Icons.add_road_rounded,
    value: _selectedRoadType,
    items: _roadTypeMap.keys.toList(),
    itemLabel: (v) => v,
    onChanged: (v) => setState(() => _selectedRoadType = v),
    validator: (v) => v == null ? 'Select a road type' : null,
  );

  // ── Predict / Reset Buttons ───────────────────────────────────────────────
  Widget _buildPredictButton() {
    return SizedBox(
      height: 52,
      child: ElevatedButton(
        onPressed: _isPredicting ? null : _onPredict,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.primary.withOpacity(0.6),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          elevation: 0,
        ),
        child: _isPredicting
            ? const SizedBox(width: 22, height: 22,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
            : const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.auto_awesome_rounded, size: 20),
                SizedBox(width: 8),
                Text('Predict', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, letterSpacing: 0.3)),
              ]),
      ),
    );
  }

  Widget _buildResetButton() {
    return SizedBox(
      height: 52,
      child: OutlinedButton(
        onPressed: _onReset,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textSecondary,
          side: BorderSide(color: AppColors.borderColor),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          padding: const EdgeInsets.symmetric(horizontal: 20),
        ),
        child: const Icon(Icons.refresh_rounded, size: 20),
      ),
    );
  }

  // ── Result Card ──────────────────────────────────────────────────────────
  Widget _buildResultCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _sectionLabel('Prediction Result'),
        const SizedBox(height: 20),
        if (!_isPredicting && _predictionResult == null && _errorMessage == null)
          _buildEmptyResult(),
        if (_isPredicting)
          _buildLoadingResult(),
        if (_errorMessage != null && !_isPredicting)
          _buildErrorResult(),
        if (_predictionResult != null && !_isPredicting)
          _buildPredictionOutput(),
      ]),
    ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.04, end: 0);
  }

  Widget _buildEmptyResult() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40),
      decoration: BoxDecoration(
        color: AppColors.sectionAlt,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: Column(children: [
        Icon(Icons.model_training_rounded, size: 44, color: AppColors.textMuted.withOpacity(0.4)),
        const SizedBox(height: 12),
        const Text('Fill in the trip details and\ntap Predict to get a result.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: AppColors.textMuted, height: 1.6)),
      ]),
    );
  }

  Widget _buildLoadingResult() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40),
      decoration: BoxDecoration(color: AppColors.sectionAlt, borderRadius: BorderRadius.circular(14)),
      child: const Column(children: [
        CircularProgressIndicator(strokeWidth: 2.5),
        SizedBox(height: 16),
        Text('Running prediction…', style: TextStyle(fontSize: 13, color: AppColors.textMuted)),
      ]),
    );
  }

  Widget _buildErrorResult() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.error.withOpacity(0.05),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.error.withOpacity(0.3)),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(Icons.error_outline_rounded, color: AppColors.error, size: 20),
        const SizedBox(width: 10),
        Expanded(child: Text(_errorMessage ?? '',
            style: const TextStyle(fontSize: 13, color: AppColors.error, height: 1.5))),
      ]),
    );
  }

  Widget _buildPredictionOutput() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.primary.withOpacity(0.08), AppColors.primary.withOpacity(0.02)],
            begin: Alignment.topLeft, end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.primary.withOpacity(0.2)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Estimated Range',
              style: TextStyle(fontSize: 12, color: AppColors.textMuted,
                  fontWeight: FontWeight.w600, letterSpacing: 0.5)),
          const SizedBox(height: 8),
          Text(_predictionResult ?? '—',
              style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w800, color: AppColors.primary)),
          const SizedBox(height: 4),
          const Text('Based on current battery & road conditions',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        ]),
      ),
      const SizedBox(height: 16),
      const Text('Input Summary',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700,
              color: AppColors.textSecondary, letterSpacing: 0.4)),
      const SizedBox(height: 10),
      _SummaryRow(label: 'Odometer', value: '${_odometerController.text} km',  icon: Icons.speed_rounded),
      _SummaryRow(label: 'Battery',  value: '${_batteryController.text}%',      icon: Icons.battery_charging_full_rounded),
      _SummaryRow(label: 'Speed',    value: '${_speedController.text} km/h',    icon: Icons.directions_car_rounded),
      _SummaryRow(label: 'Model',    value: _selectedModelType ?? '—',          icon: Icons.electric_car_outlined),
      _SummaryRow(label: 'Road',     value: _selectedRoadType  ?? '—',          icon: Icons.add_road_rounded),
    ]).animate().fadeIn(duration: 400.ms).slideY(begin: 0.05, end: 0);
  }

  Widget _sectionLabel(String text) {
    return Row(children: [
      Container(width: 4, height: 18,
          decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(2))),
      const SizedBox(width: 10),
      Text(text, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700,
          color: AppColors.textPrimary, letterSpacing: 0.2)),
    ]);
  }
}

// ── Reusable Input Field ──────────────────────────────────────────────────
class _InputField extends StatelessWidget {
  final String label, hint, suffix;
  final IconData icon;
  final TextEditingController controller;
  final TextInputType keyboardType;
  final List<TextInputFormatter> inputFormatters;
  final String? Function(String?) validator;

  const _InputField({
    required this.label, required this.hint, required this.suffix,
    required this.icon,  required this.controller, required this.keyboardType,
    required this.inputFormatters, required this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
      const SizedBox(height: 8),
      TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        validator: validator,
        style: const TextStyle(fontSize: 14, color: AppColors.textPrimary, fontWeight: FontWeight.w600),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(fontSize: 14, color: AppColors.textMuted, fontWeight: FontWeight.w400),
          prefixIcon: Icon(icon, size: 18, color: AppColors.textMuted),
          suffixText: suffix,
          suffixStyle: const TextStyle(fontSize: 13, color: AppColors.textMuted, fontWeight: FontWeight.w500),
          filled: true, fillColor: AppColors.sectionAlt,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          border:            OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppColors.borderColor)),
          enabledBorder:     OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppColors.borderColor)),
          focusedBorder:     OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppColors.primary, width: 1.5)),
          errorBorder:       OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppColors.error)),
          focusedErrorBorder:OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppColors.error, width: 1.5)),
          errorStyle: const TextStyle(fontSize: 11, color: AppColors.error),
        ),
      ),
    ]);
  }
}

// ── Reusable Dropdown Field ───────────────────────────────────────────────
class _DropdownField<T> extends StatelessWidget {
  final String label, hint;
  final IconData icon;
  final T? value;
  final List<T> items;
  final String Function(T) itemLabel;
  final ValueChanged<T?> onChanged;
  final String? Function(T?) validator;

  const _DropdownField({
    required this.label, required this.hint, required this.icon,
    required this.value, required this.items,  required this.itemLabel,
    required this.onChanged, required this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
      const SizedBox(height: 8),
      DropdownButtonFormField<T>(
        value: value, onChanged: onChanged, validator: validator,
        style: const TextStyle(fontSize: 14, color: AppColors.textPrimary, fontWeight: FontWeight.w600),
        icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.textMuted),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(fontSize: 14, color: AppColors.textMuted, fontWeight: FontWeight.w400),
          prefixIcon: Icon(icon, size: 18, color: AppColors.textMuted),
          filled: true, fillColor: AppColors.sectionAlt,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          border:            OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppColors.borderColor)),
          enabledBorder:     OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppColors.borderColor)),
          focusedBorder:     OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppColors.primary, width: 1.5)),
          errorBorder:       OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppColors.error)),
          focusedErrorBorder:OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppColors.error, width: 1.5)),
          errorStyle: const TextStyle(fontSize: 11, color: AppColors.error),
        ),
        dropdownColor: Colors.white,
        borderRadius: BorderRadius.circular(12),
        items: items.map((item) => DropdownMenuItem<T>(
          value: item,
          child: Text(itemLabel(item), style: const TextStyle(fontSize: 14, color: AppColors.textPrimary)),
        )).toList(),
      ),
    ]);
  }
}

// ── Summary Row ───────────────────────────────────────────────────────────
class _SummaryRow extends StatelessWidget {
  final String label, value;
  final IconData icon;
  const _SummaryRow({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(children: [
        Icon(icon, size: 15, color: AppColors.textMuted),
        const SizedBox(width: 8),
        Text('$label:', style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
        const SizedBox(width: 6),
        Expanded(child: Text(value,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
            overflow: TextOverflow.ellipsis)),
      ]),
    );
  }
}