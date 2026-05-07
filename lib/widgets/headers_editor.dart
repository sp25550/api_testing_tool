import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HeadersEditor extends StatelessWidget {
  final List<Map<String, TextEditingController>> headers;
  final VoidCallback onAddHeader;
  final Function(int) onRemoveHeader;

  const HeadersEditor({
    super.key,
    required this.headers,
    required this.onAddHeader,
    required this.onRemoveHeader,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'HEADERS',
              style: GoogleFonts.firaCode(
                color: const Color(0xFF8B949E),
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton.icon(
              onPressed: onAddHeader,
              icon: const Icon(
                Icons.add,
                color: Color(0xFF58A6FF),
                size: 18,
              ),
              label: Text(
                'Add Header',
                style: GoogleFonts.firaCode(
                  color: const Color(0xFF58A6FF),
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Empty state
        if (headers.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF161B22),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: const Color(0xFF30363D),
              ),
            ),
            child: Text(
              'No headers added yet',
              textAlign: TextAlign.center,
              style: GoogleFonts.firaCode(
                color: const Color(0xFF484F58),
                fontSize: 13,
              ),
            ),
          ),

        // Headers list
        ...headers.asMap().entries.map((entry) {
          final index = entry.key;
          final header = entry.value;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                // Key field
                Expanded(
                  child: _buildTextField(
                    controller: header['key']!,
                    hint: 'Key',
                  ),
                ),
                const SizedBox(width: 8),
                // Value field
                Expanded(
                  child: _buildTextField(
                    controller: header['value']!,
                    hint: 'Value',
                  ),
                ),
                // Remove button
                IconButton(
                  icon: const Icon(
                    Icons.close,
                    color: Colors.red,
                    size: 18,
                  ),
                  onPressed: () => onRemoveHeader(index),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
  }) {
    return TextField(
      controller: controller,
      style: GoogleFonts.firaCode(
        color: Colors.white,
        fontSize: 13,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.firaCode(
          color: const Color(0xFF484F58),
          fontSize: 13,
        ),
        filled: true,
        fillColor: const Color(0xFF161B22),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF30363D)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF30363D)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF58A6FF)),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
      ),
    );
  }
}