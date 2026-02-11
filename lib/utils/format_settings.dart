import 'package:flutter/material.dart';

// Singleton class to store format preferences
class FormatSettings {
  static final FormatSettings _instance = FormatSettings._internal();

  factory FormatSettings() {
    return _instance;
  }

  FormatSettings._internal();

  // Format options
  String dateFormat = 'Month Day, Year (December 16, 2025)';
  String timeFormat = '12-hour (11:31 AM)';
  String weightUnit = 'lbs';
  String temperatureUnit = '°F';
  String liquidUnit = 'oz';

  // Helper methods to check format
  bool get is24HourFormat => timeFormat.startsWith('24-hour');
  bool get isDayFirstDateFormat => dateFormat.startsWith('Day');

  // Date formatting method
  String formatDateString(DateTime date) {
    final weekdayName = _getWeekdayName(date.weekday);
    final monthName = _getMonthName(date.month);

    if (isDayFirstDateFormat) {
      return '$weekdayName, $monthName ${date.day}, ${date.year}';
    } else {
      return '$weekdayName, ${monthName} ${date.day}, ${date.year}';
    }
  }

  // Time formatting method
  String formatTimeString(TimeOfDay time) {
    if (is24HourFormat) {
      final hour = time.hour.toString().padLeft(2, '0');
      final minute = time.minute.toString().padLeft(2, '0');
      return '$hour:$minute';
    } else {
      final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
      final minute = time.minute.toString().padLeft(2, '0');
      final period = time.period == DayPeriod.am ? 'a.m.' : 'p.m.';
      return '$hour:$minute $period';
    }
  }

  String _getWeekdayName(int weekday) {
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return names[(weekday - 1) % 7];
  }

  String _getMonthName(int month) {
    const names = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return names[month - 1];
  }

  // ============================================
  // TEMPERATURE CONVERSION METHODS
  // ============================================
  /// Convert temperature between Fahrenheit and Celsius
  /// If current unit is °F, converts to °C and vice versa
  double convertTemperature(double value) {
    if (temperatureUnit == '°F') {
      // Convert Fahrenheit to Celsius: (F - 32) × 5/9
      return (value - 32) * 5 / 9;
    } else {
      // Convert Celsius to Fahrenheit: (C × 9/5) + 32
      return (value * 9 / 5) + 32;
    }
  }

  /// Convert Fahrenheit to Celsius
  double fahrenheitToCelsius(double fahrenheit) {
    return (fahrenheit - 32) * 5 / 9;
  }

  /// Convert Celsius to Fahrenheit
  double celsiusToFahrenheit(double celsius) {
    return (celsius * 9 / 5) + 32;
  }

  // ============================================
  // WEIGHT CONVERSION METHODS
  // ============================================
  /// Convert weight between pounds and kilograms
  /// If current unit is lbs, converts to kg and vice versa
  double convertWeight(double value) {
    if (weightUnit == 'lbs') {
      // Convert pounds to kilograms: lbs ÷ 2.20462
      return value / 2.20462;
    } else {
      // Convert kilograms to pounds: kg × 2.20462
      return value * 2.20462;
    }
  }

  /// Convert pounds to kilograms
  double poundsToKilograms(double pounds) {
    return pounds / 2.20462;
  }

  /// Convert kilograms to pounds
  double kilogramsToPounds(double kilograms) {
    return kilograms * 2.20462;
  }

  // ============================================
  // LIQUID/VOLUME CONVERSION METHODS
  // ============================================
  /// Convert liquid volume between fluid ounces and milliliters
  /// If current unit is oz, converts to ml and vice versa
  double convertLiquid(double value) {
    if (liquidUnit == 'oz') {
      // Convert fluid ounces to milliliters: oz × 29.5735
      return value * 29.5735;
    } else {
      // Convert milliliters to fluid ounces: ml ÷ 29.5735
      return value / 29.5735;
    }
  }

  /// Convert fluid ounces to milliliters
  double ouncesToMilliliters(double ounces) {
    return ounces * 29.5735;
  }

  /// Convert milliliters to fluid ounces
  double millilitersToOunces(double milliliters) {
    return milliliters / 29.5735;
  }

  // ============================================
  // FORMATTED CONVERSION DISPLAY METHODS
  // ============================================
  /// Format a temperature value with conversion
  /// Returns: "98.6°F (37.0°C)" or "37.0°C (98.6°F)"
  String formatTemperatureWithConversion(double value, {int decimals = 1}) {
    final converted = convertTemperature(value);
    final otherUnit = temperatureUnit == '°F' ? '°C' : '°F';
    return '$value$temperatureUnit (${converted.toStringAsFixed(decimals)}$otherUnit)';
  }

  /// Format a weight value with conversion
  /// Returns: "10 lbs (4.5 kg)" or "4.5 kg (10 lbs)"
  String formatWeightWithConversion(double value, {int decimals = 2}) {
    final converted = convertWeight(value);
    final otherUnit = weightUnit == 'lbs' ? 'kg' : 'lbs';
    return '$value $weightUnit (${converted.toStringAsFixed(decimals)} $otherUnit)';
  }

  /// Format a liquid value with conversion
  /// Returns: "8 oz (237 ml)" or "237 ml (8 oz)"
  String formatLiquidWithConversion(double value, {int decimals = 0}) {
    final converted = convertLiquid(value);
    final otherUnit = liquidUnit == 'oz' ? 'ml' : 'oz';
    return '$value $liquidUnit (${converted.toStringAsFixed(decimals)} $otherUnit)';
  }
}
