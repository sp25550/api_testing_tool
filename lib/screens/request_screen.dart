// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import '../models/request_model.dart';
// import '../services/api_service.dart';
// import '../services/firebase_service.dart';
// import 'response_screen.dart';

// class RequestScreen extends StatefulWidget {
//   final RequestModel? existingRequest;

//   const RequestScreen({super.key, this.existingRequest});

//   @override
//   State<RequestScreen> createState() => _RequestScreenState();
// }

// class _RequestScreenState extends State<RequestScreen> {
//   final TextEditingController _urlController = TextEditingController();
//   final TextEditingController _nameController = TextEditingController();
//   final TextEditingController _bodyController = TextEditingController();

//   String _selectedMethod = 'GET';

//   String _selectedCollection = 'Default';

//   final List<String> _collections = ['Default'];

//   List<Map<String, TextEditingController>> _headers = [];

//   bool _isLoading = false;

//   final ApiService _apiService = ApiService();
//   final FirebaseService _firebaseService = FirebaseService();

//   final List<String> _methods = [
//     'GET',
//     'POST',
//     'PUT',
//     'DELETE',
//     'PATCH',
//   ];

//   final Map<String, Color> _methodColors = {
//     'GET': const Color(0xFF4CAF50),
//     'POST': const Color(0xFF2196F3),
//     'PUT': const Color(0xFFFF9800),
//     'DELETE': const Color(0xFFF44336),
//     'PATCH': const Color(0xFF9C27B0),
//   };

//   @override
//   void initState() {
//     super.initState();

//     if (widget.existingRequest != null) {
//       _urlController.text = widget.existingRequest!.url;
//       _nameController.text = widget.existingRequest!.name;
//       _bodyController.text = widget.existingRequest!.body;

//       _selectedMethod = widget.existingRequest!.method;

//       _selectedCollection =
//           widget.existingRequest!.collectionName;

//       widget.existingRequest!.headers.forEach((key, value) {
//         _headers.add({
//           'key': TextEditingController(text: key),
//           'value': TextEditingController(text: value),
//         });
//       });
//     }
    
//   }

//   @override
//   void dispose() {
//     _urlController.dispose();
//     _nameController.dispose();
//     _bodyController.dispose();

//     for (var header in _headers) {
//       header['key']!.dispose();
//       header['value']!.dispose();
//     }

//     super.dispose();
//   }

//   Map<String, String> _buildHeaders() {
//     Map<String, String> headers = {};

//     for (var header in _headers) {
//       final key = header['key']!.text.trim();
//       final value = header['value']!.text.trim();

//       if (key.isNotEmpty) {
//         headers[key] = value;
//       }
//     }

//     return headers;
//   }

//   Future<void> _sendRequest() async {
//     if (_urlController.text.trim().isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('Please enter a URL'),
//           backgroundColor: Colors.red,
//         ),
//       );
//       return;
//     }

//     setState(() => _isLoading = true);

//     try {
//       final request = RequestModel(
//         id: widget.existingRequest?.id ??
//             DateTime.now().millisecondsSinceEpoch.toString(),
//         name: _nameController.text.trim().isEmpty
//             ? 'New Request'
//             : _nameController.text.trim(),
//         method: _selectedMethod,
//         url: _urlController.text.trim(),
//         headers: _buildHeaders(),
//         body: _bodyController.text.trim(),
//         collectionName: _selectedCollection,
//         timestamp: DateTime.now(),
//       );

//       final response = await _apiService.sendRequest(
//         method: _selectedMethod,
//         url: _urlController.text.trim(),
//         headers: _buildHeaders(),
//         body: _bodyController.text.trim(),
//       );

//       await _firebaseService.saveRequestWithResponse(
//         request: request,
//         response: response,
//       );

//       if (!mounted) return;

//       setState(() => _isLoading = false);

//       Navigator.push(
//         context,
//         MaterialPageRoute(
//           builder: (_) => ResponseScreen(
//             response: response,
//             request: request,
//           ),
//         ),
//       );
//     } catch (e) {
//       if (!mounted) return;

//       setState(() => _isLoading = false);

//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Error: ${e.toString()}'),
//           backgroundColor: Colors.red,
//         ),
//       );
//     }
//   }

//   void _addHeader() {
//     setState(() {
//       _headers.add({
//         'key': TextEditingController(),
//         'value': TextEditingController(),
//       });
//     });
//   }

//   void _removeHeader(int index) {
//     setState(() {
//       _headers[index]['key']!.dispose();
//       _headers[index]['value']!.dispose();
//       _headers.removeAt(index);
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFF0D1117),
//       appBar: AppBar(
//         backgroundColor: const Color(0xFF161B22),
//         title: Text(
//           widget.existingRequest != null
//               ? 'Edit Request'
//               : 'New Request',
//           style: GoogleFonts.firaCode(
//             color: const Color(0xFF58A6FF),
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//         iconTheme:
//             const IconThemeData(color: Color(0xFF58A6FF)),
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             _buildLabel('Request Name'),
//             const SizedBox(height: 8),

//             _buildTextField(
//               controller: _nameController,
//               hint: 'e.g. Get Users',
//             ),

//             const SizedBox(height: 20),

//             _buildLabel('Collection'),
//             const SizedBox(height: 8),

//             Container(
//               padding:
//                   const EdgeInsets.symmetric(horizontal: 12),
//               decoration: BoxDecoration(
//                 color: const Color(0xFF161B22),
//                 borderRadius: BorderRadius.circular(8),
//               ),
//               child: DropdownButton<String>(
//                 value: _selectedCollection,
//                 dropdownColor: const Color(0xFF161B22),
//                 underline: const SizedBox(),
//                 isExpanded: true,
//                 style: GoogleFonts.firaCode(
//                   color: Colors.white,
//                 ),
//                 items: _collections.map((collection) {
//                   return DropdownMenuItem(
//                     value: collection,
//                     child: Text(collection),
//                   );
//                 }).toList(),
//                 onChanged: (value) {
//                   setState(() {
//                     _selectedCollection = value!;
//                   });
//                 },
//               ),
//             ),

//             const SizedBox(height: 20),

//             _buildLabel('Method & URL'),
//             const SizedBox(height: 8),

//             Row(
//               children: [
//                 Container(
//                   padding:
//                       const EdgeInsets.symmetric(horizontal: 12),
//                   decoration: BoxDecoration(
//                     color: const Color(0xFF161B22),
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: DropdownButton<String>(
//                     value: _selectedMethod,
//                     dropdownColor:
//                         const Color(0xFF161B22),
//                     underline: const SizedBox(),
//                     style: TextStyle(
//                       color:
//                           _methodColors[_selectedMethod],
//                       fontWeight: FontWeight.bold,
//                     ),
//                     items: _methods.map((m) {
//                       return DropdownMenuItem(
//                         value: m,
//                         child: Text(
//                           m,
//                           style: TextStyle(
//                             color: _methodColors[m],
//                           ),
//                         ),
//                       );
//                     }).toList(),
//                     onChanged: (value) {
//                       setState(
//                           () => _selectedMethod = value!);
//                     },
//                   ),
//                 ),

//                 const SizedBox(width: 8),

//                 Expanded(
//                   child: _buildTextField(
//                     controller: _urlController,
//                     hint:
//                         'https://api.example.com/endpoint',
//                   ),
//                 ),
//               ],
//             ),

//             const SizedBox(height: 20),

//             Row(
//               mainAxisAlignment:
//                   MainAxisAlignment.spaceBetween,
//               children: [
//                 _buildLabel('Headers'),

//                 TextButton.icon(
//                   onPressed: _addHeader,
//                   icon: const Icon(
//                     Icons.add,
//                     size: 16,
//                     color: Color(0xFF58A6FF),
//                   ),
//                   label: Text(
//                     'Add Header',
//                     style: GoogleFonts.firaCode(
//                       color:
//                           const Color(0xFF58A6FF),
//                       fontSize: 12,
//                     ),
//                   ),
//                 ),
//               ],
//             ),

//             const SizedBox(height: 8),

//             ..._headers.asMap().entries.map((entry) {
//               final index = entry.key;
//               final header = entry.value;

//               return Padding(
//                 padding:
//                     const EdgeInsets.only(bottom: 8),
//                 child: Row(
//                   children: [
//                     Expanded(
//                       child: _buildTextField(
//                         controller: header['key']!,
//                         hint: 'Key',
//                       ),
//                     ),

//                     const SizedBox(width: 8),

//                     Expanded(
//                       child: _buildTextField(
//                         controller:
//                             header['value']!,
//                         hint: 'Value',
//                       ),
//                     ),

//                     IconButton(
//                       icon: const Icon(
//                         Icons.close,
//                         color: Colors.red,
//                         size: 18,
//                       ),
//                       onPressed: () =>
//                           _removeHeader(index),
//                     ),
//                   ],
//                 ),
//               );
//             }),

//             const SizedBox(height: 20),

//             if (_selectedMethod != 'GET' &&
//                 _selectedMethod != 'DELETE') ...[
//               _buildLabel('Body (JSON)'),

//               const SizedBox(height: 8),

//               TextField(
//                 controller: _bodyController,
//                 style: GoogleFonts.firaCode(
//                   color: Colors.white,
//                   fontSize: 13,
//                 ),
//                 maxLines: 6,
//                 decoration: InputDecoration(
//                   hintText:
//                       '{\n  "key": "value"\n}',
//                   hintStyle: const TextStyle(
//                     color: Colors.grey,
//                   ),
//                   filled: true,
//                   fillColor:
//                       const Color(0xFF161B22),
//                   border: OutlineInputBorder(
//                     borderRadius:
//                         BorderRadius.circular(8),
//                   ),
//                 ),
//               ),

//               const SizedBox(height: 20),
//             ],

//             SizedBox(
//               width: double.infinity,
//               height: 50,
//               child: ElevatedButton(
//                 onPressed:
//                     _isLoading ? null : _sendRequest,
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor:
//                       const Color(0xFF238636),
//                   shape: RoundedRectangleBorder(
//                     borderRadius:
//                         BorderRadius.circular(8),
//                   ),
//                 ),
//                 child: _isLoading
//                     ? const CircularProgressIndicator(
//                         color: Colors.white,
//                       )
//                     : Text(
//                         'Send Request',
//                         style:
//                             GoogleFonts.firaCode(
//                           color: Colors.white,
//                           fontWeight:
//                               FontWeight.bold,
//                         ),
//                       ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildLabel(String text) {
//     return Text(
//       text,
//       style: GoogleFonts.firaCode(
//         color: const Color(0xFF8B949E),
//         fontSize: 12,
//         fontWeight: FontWeight.bold,
//       ),
//     );
//   }

//   Widget _buildTextField({
//     required TextEditingController controller,
//     required String hint,
//   }) {
//     return TextField(
//       controller: controller,
//       style: GoogleFonts.firaCode(
//         color: Colors.white,
//         fontSize: 13,
//       ),
//       decoration: InputDecoration(
//         hintText: hint,
//         hintStyle:
//             const TextStyle(color: Colors.grey),
//         filled: true,
//         fillColor: const Color(0xFF161B22),
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(8),
//         ),
//         contentPadding:
//             const EdgeInsets.symmetric(
//           horizontal: 12,
//           vertical: 12,
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/request_model.dart';
import '../services/api_service.dart';
import '../services/firebase_service.dart';
import 'response_screen.dart';

class RequestScreen extends StatefulWidget {
  final RequestModel? existingRequest;

  const RequestScreen({super.key, this.existingRequest});

  @override
  State<RequestScreen> createState() => _RequestScreenState();
}

class _RequestScreenState extends State<RequestScreen> {
  final TextEditingController _urlController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _bodyController = TextEditingController();

  String _selectedMethod = 'GET';
  String _selectedCollection = 'Default';

  List<String> _collections = ['Default'];
  List<Map<String, TextEditingController>> _headers = [];

  bool _isLoading = false;

  final ApiService _apiService = ApiService();
  final FirebaseService _firebaseService = FirebaseService();

  final List<String> _methods = ['GET', 'POST', 'PUT', 'DELETE', 'PATCH'];

  final Map<String, Color> _methodColors = {
    'GET': const Color(0xFF4CAF50),
    'POST': const Color(0xFF2196F3),
    'PUT': const Color(0xFFFF9800),
    'DELETE': const Color(0xFFF44336),
    'PATCH': const Color(0xFF9C27B0),
  };

  @override
  void initState() {
    super.initState();
    _loadCollections();

    if (widget.existingRequest != null) {
      final req = widget.existingRequest!;
      _urlController.text = req.url;
      _nameController.text = req.name;
      _bodyController.text = req.body;

      _selectedMethod = req.method;
      _selectedCollection = req.collectionName;

      for (var entry in req.headers.entries) {
        _headers.add({
          'key': TextEditingController(text: entry.key),
          'value': TextEditingController(text: entry.value),
        });
      }
    }
  }

  void _loadCollections() {
    _firebaseService.getCollections().listen((collections) {
      if (!mounted) return;

      setState(() {
        _collections = ['Default', ...collections.toSet().toList()];

        if (!_collections.contains(_selectedCollection)) {
          _selectedCollection = 'Default';
        }
      });
    });
  }

  @override
  void dispose() {
    _urlController.dispose();
    _nameController.dispose();
    _bodyController.dispose();

    for (var h in _headers) {
      h['key']?.dispose();
      h['value']?.dispose();
    }

    super.dispose();
  }

  Map<String, String> _buildHeaders() {
    Map<String, String> headers = {};

    for (var h in _headers) {
      final key = h['key']!.text.trim();
      final value = h['value']!.text.trim();
      if (key.isNotEmpty) headers[key] = value;
    }

    return headers;
  }

  Future<void> _sendRequest() async {
    if (_urlController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a URL'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final request = RequestModel(
        id: widget.existingRequest?.id ??
            DateTime.now().millisecondsSinceEpoch.toString(),
        name: _nameController.text.trim().isEmpty
            ? 'New Request'
            : _nameController.text.trim(),
        method: _selectedMethod,
        url: _urlController.text.trim(),
        headers: _buildHeaders(),
        body: _bodyController.text.trim(),
        collectionName: _selectedCollection,
        timestamp: DateTime.now(),
      );

      final response = await _apiService.sendRequest(
        method: _selectedMethod,
        url: _urlController.text.trim(),
        headers: _buildHeaders(),
        body: _bodyController.text.trim(),
      );

      await _firebaseService.saveRequestWithResponse(
        request: request,
        response: response,
      );

      if (!mounted) return;

      setState(() => _isLoading = false);

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ResponseScreen(
            response: response,
            request: request,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() => _isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _addHeader() {
    setState(() {
      _headers.add({
        'key': TextEditingController(),
        'value': TextEditingController(),
      });
    });
  }

  void _removeHeader(int index) {
    setState(() {
      _headers[index]['key']?.dispose();
      _headers[index]['value']?.dispose();
      _headers.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      appBar: AppBar(
        backgroundColor: const Color(0xFF161B22),
        title: Text(
          widget.existingRequest != null ? 'Edit Request' : 'New Request',
          style: GoogleFonts.firaCode(
            color: const Color(0xFF58A6FF),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: _nameController),
            const SizedBox(height: 10),

            DropdownButton<String>(
              value: _collections.contains(_selectedCollection)
                  ? _selectedCollection
                  : 'Default',
              items: _collections
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) {
                if (v == null) return;
                setState(() => _selectedCollection = v);
              },
            ),

            const SizedBox(height: 10),

            Row(
              children: [
                DropdownButton<String>(
                  value: _selectedMethod,
                  items: _methods
                      .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                      .toList(),
                  onChanged: (v) {
                    if (v == null) return;
                    setState(() => _selectedMethod = v);
                  },
                ),
                Expanded(child: TextField(controller: _urlController)),
              ],
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: _isLoading ? null : _sendRequest,
              child: _isLoading
                  ? const CircularProgressIndicator()
                  : const Text('Send Request'),
            ),
          ],
        ),
      ),
    );
  }
}