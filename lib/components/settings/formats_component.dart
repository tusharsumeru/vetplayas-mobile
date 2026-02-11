import 'package:flutter/material.dart';
import 'package:digitail_v1/generated/l10n.dart';
import 'package:digitail_v1/utils/format_settings.dart';

class FormatsComponent extends StatefulWidget {
  const FormatsComponent({super.key});

  @override
  State<FormatsComponent> createState() => _FormatsComponentState();
}

class _FormatsComponentState extends State<FormatsComponent> {
  late String _selectedDateFormat;
  late String _selectedTimeFormat;
  late String _selectedWeightUnit;
  late String _selectedTemperatureUnit;
  late String _selectedLiquidUnit;

  final List<String> _dateFormats = [
    'Day Month, Year (16 December, 2025)',
    'Month Day, Year (December 16, 2025)',
  ];

  final List<String> _timeFormats = ['24-hour (11:31)', '12-hour (11:31 AM)'];

  final List<String> _weightUnits = ['lbs', 'kg'];
  final List<String> _temperatureUnits = ['°F', '°C'];
  final List<String> _liquidUnits = ['oz', 'ml'];

  @override
  void initState() {
    super.initState();
    // Load current settings from singleton
    final settings = FormatSettings();
    _selectedDateFormat = settings.dateFormat;
    _selectedTimeFormat = settings.timeFormat;
    _selectedWeightUnit = settings.weightUnit;
    _selectedTemperatureUnit = settings.temperatureUnit;
    _selectedLiquidUnit = settings.liquidUnit;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.pop(context);
        return false;
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildFormatSection(
                      title: S.of(context)!.formatsDate,
                      options: _dateFormats,
                      selectedValue: _selectedDateFormat,
                      onChanged: (value) {
                        setState(() {
                          _selectedDateFormat = value!;
                          FormatSettings().dateFormat = value;
                        });
                      },
                    ),
                    const SizedBox(height: 24),
                    _buildFormatSection(
                      title: S.of(context)!.formatsHour,
                      options: _timeFormats,
                      selectedValue: _selectedTimeFormat,
                      onChanged: (value) {
                        setState(() {
                          _selectedTimeFormat = value!;
                          FormatSettings().timeFormat = value;
                        });
                      },
                    ),
                    const SizedBox(height: 24),
                    _buildFormatSection(
                      title: S.of(context)!.formatsWeight,
                      options: _weightUnits,
                      selectedValue: _selectedWeightUnit,
                      onChanged: (value) {
                        setState(() {
                          _selectedWeightUnit = value!;
                          FormatSettings().weightUnit = value;
                        });
                      },
                    ),
                    const SizedBox(height: 24),
                    _buildFormatSection(
                      title: S.of(context)!.formatsTemperature,
                      options: _temperatureUnits,
                      selectedValue: _selectedTemperatureUnit,
                      onChanged: (value) {
                        setState(() {
                          _selectedTemperatureUnit = value!;
                          FormatSettings().temperatureUnit = value;
                        });
                      },
                    ),
                    const SizedBox(height: 24),
                    _buildFormatSection(
                      title: S.of(context)!.formatsLiquids,
                      options: _liquidUnits,
                      selectedValue: _selectedLiquidUnit,
                      onChanged: (value) {
                        setState(() {
                          _selectedLiquidUnit = value!;
                          FormatSettings().liquidUnit = value;
                        });
                      },
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.only(top: 24),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            GestureDetector(
              onTap: () {
                print('Back button pressed'); // Debug print
                Navigator.of(context).pop();
              },
              child: const Padding(
                padding: EdgeInsets.all(12.0),
                child: Icon(
                  Icons.arrow_back_ios_new,
                  size: 20,
                  color: Colors.black87,
                ),
              ),
            ),
            const SizedBox(width: 4),
            const Expanded(
              child: Text(
                'Formats',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Colors.black87,
                ),
              ),
            ),
            const SizedBox(width: 48),
          ],
        ),
      ),
    );
  }

  Widget _buildFormatSection({
    required String title,
    required List<String> options,
    required String selectedValue,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade500,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 12),
        ...options.map((option) {
          final isSelected = selectedValue == option;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: GestureDetector(
              onTap: () => onChanged(option),
              child: Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected
                            ? const Color(0xFF4E6BDF)
                            : Colors.grey.shade400,
                        width: isSelected ? 2 : 1.5,
                      ),
                    ),
                    child: Center(
                      child: isSelected
                          ? Container(
                              width: 12,
                              height: 12,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Color(0xFF4E6BDF),
                              ),
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      option,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: isSelected
                            ? const Color(0xFF4E6BDF)
                            : Colors.black87,
                      ),
                    ),
                  ),
                  if (isSelected)
                    const Icon(
                      Icons.check_circle,
                      color: Color(0xFF4E6BDF),
                      size: 20,
                    ),
                ],
              ),
            ),
          );
        }).toList(),
      ],
    );
  }
}
