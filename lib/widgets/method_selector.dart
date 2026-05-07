import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class MethodSelector extends StatelessWidget {
  final String selectedMethod;
  final Function(String) onMethodChanged;

  const MethodSelector({
    super.key,
    required this.selectedMethod,
    required this.onMethodChanged,
  });

  static const List<String> methods = [
    'GET',
    'POST',
    'PUT',
    'DELETE',
    'PATCH'
  ];

  static const Map<String, Color> methodColors = {
    'GET': Color(0xFF4CAF50),
    'POST': Color(0xFF2196F3),
    'PUT': Color(0xFFFF9800),
    'DELETE': Color(0xFFF44336),
    'PATCH': Color(0xFF9C27B0),
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF161B22),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF30363D)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedMethod,
          dropdownColor: const Color(0xFF161B22),
          style: GoogleFonts.firaCode(
            color: methodColors[selectedMethod],
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
          items: methods.map((method) {
            return DropdownMenuItem(
              value: method,
              child: Text(
                method,
                style: GoogleFonts.firaCode(
                  color: methodColors[method],
                  fontWeight: FontWeight.bold,
                ),
              ),
            );
          }).toList(),
          onChanged: (value) => onMethodChanged(value!),
        ),
      ),
    );
  }
}