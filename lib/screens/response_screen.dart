import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:convert';
import '../services/api_service.dart';
import '../models/request_model.dart';

class ResponseScreen extends StatefulWidget {
  final ApiResponse response;
  final RequestModel request;

  const ResponseScreen({
    super.key,
    required this.response,
    required this.request,
  });

  @override
  State<ResponseScreen> createState() => _ResponseScreenState();
}

class _ResponseScreenState extends State<ResponseScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // Get color based on status code
  Color _getStatusColor(int code) {
    if (code >= 200 && code < 300) return const Color(0xFF4CAF50);
    if (code >= 300 && code < 400) return const Color(0xFFFF9800);
    if (code >= 400 && code < 500) return const Color(0xFFF44336);
    if (code >= 500) return const Color(0xFF9C27B0);
    return const Color(0xFF8B949E);
  }

  // Get status text
  String _getStatusText(int code) {
    const statuses = {
      200: 'OK',
      201: 'Created',
      204: 'No Content',
      400: 'Bad Request',
      401: 'Unauthorized',
      403: 'Forbidden',
      404: 'Not Found',
      500: 'Internal Server Error',
      502: 'Bad Gateway',
      503: 'Service Unavailable',
    };
    return statuses[code] ?? '';
  }

  // Format JSON response
  String _formatJson(dynamic data) {
    try {
      const encoder = JsonEncoder.withIndent('  ');
      return encoder.convert(data);
    } catch (e) {
      return data.toString();
    }
  }

  // Copy to clipboard
  void _copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Copied to clipboard!'),
        backgroundColor: Color(0xFF238636),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _getStatusColor(widget.response.statusCode);
    final formattedJson = _formatJson(widget.response.data);

    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      appBar: AppBar(
        backgroundColor: const Color(0xFF161B22),
        title: Text(
          'Response',
          style: GoogleFonts.firaCode(
            color: const Color(0xFF58A6FF),
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Color(0xFF58A6FF)),
        actions: [
          // Copy button
          IconButton(
            icon: const Icon(Icons.copy, color: Color(0xFF58A6FF)),
            onPressed: () => _copyToClipboard(formattedJson),
            tooltip: 'Copy Response',
          ),
        ],
      ),
      body: Column(
        children: [
          // Status Bar
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: const Color(0xFF161B22),
            child: Row(
              children: [
                // Status Code Badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: statusColor.withOpacity(0.5)),
                  ),
                  child: Text(
                    '${widget.response.statusCode} ${_getStatusText(widget.response.statusCode)}',
                    style: GoogleFonts.firaCode(
                      color: statusColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Response Time
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF58A6FF).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: const Color(0xFF58A6FF).withOpacity(0.5),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.timer_outlined,
                        color: Color(0xFF58A6FF),
                        size: 14,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${widget.response.responseTime} ms',
                        style: GoogleFonts.firaCode(
                          color: const Color(0xFF58A6FF),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                // Method Badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    widget.request.method,
                    style: GoogleFonts.firaCode(
                      color: Colors.white54,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Error message if any
          if (widget.response.error.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              color: Colors.red.withOpacity(0.1),
              child: Row(
                children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      widget.response.error,
                      style: GoogleFonts.firaCode(
                        color: Colors.red,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // Tabs
          Container(
            color: const Color(0xFF161B22),
            child: TabBar(
              controller: _tabController,
              indicatorColor: const Color(0xFF58A6FF),
              labelColor: const Color(0xFF58A6FF),
              unselectedLabelColor: const Color(0xFF8B949E),
              labelStyle: GoogleFonts.firaCode(fontSize: 13),
              tabs: const [
                Tab(text: 'Body'),
                Tab(text: 'Request Info'),
              ],
            ),
          ),

          // Tab Content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // Body Tab
                _buildBodyTab(formattedJson),

                // Request Info Tab
                _buildRequestInfoTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBodyTab(String formattedJson) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF161B22),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFF30363D)),
        ),
        child: SelectableText(
          formattedJson.isEmpty ? 'No response body' : formattedJson,
          style: GoogleFonts.firaCode(
            color: Colors.white,
            fontSize: 13,
            height: 1.6,
          ),
        ),
      ),
    );
  }

  Widget _buildRequestInfoTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoRow('Name', widget.request.name),
          _buildInfoRow('Method', widget.request.method),
          _buildInfoRow('URL', widget.request.url),
          if (widget.request.headers.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              'HEADERS',
              style: GoogleFonts.firaCode(
                color: const Color(0xFF8B949E),
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            ...widget.request.headers.entries.map(
              (e) => _buildInfoRow(e.key, e.value),
            ),
          ],
          if (widget.request.body.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              'BODY',
              style: GoogleFonts.firaCode(
                color: const Color(0xFF8B949E),
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF161B22),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFF30363D)),
              ),
              child: SelectableText(
                widget.request.body,
                style: GoogleFonts.firaCode(
                  color: Colors.white,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label.toUpperCase(),
              style: GoogleFonts.firaCode(
                color: const Color(0xFF8B949E),
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: SelectableText(
              value,
              style: GoogleFonts.firaCode(
                color: Colors.white,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}