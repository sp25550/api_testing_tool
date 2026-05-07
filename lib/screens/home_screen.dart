import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/request_model.dart';
import '../services/firebase_service.dart';
import '../services/auth_service.dart';
import 'request_screen.dart';
import 'landing_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  final AuthService _authService = AuthService();

  String _searchQuery = '';
  String _selectedCollection = 'All';

  final Map<String, Color> _methodColors = {
    'GET': const Color(0xFF4CAF50),
    'POST': const Color(0xFF2196F3),
    'PUT': const Color(0xFFFF9800),
    'DELETE': const Color(0xFFF44336),
    'PATCH': const Color(0xFF9C27B0),
  };

  Future<void> _logout() async {
    await _authService.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => LandingScreen()),
      (route) => false,
    );
  }

  // CREATE COLLECTION DIALOG
  Future<void> _showCreateCollectionDialog() async {
    final controller = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF161B22),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: Color(0xFF30363D)),
        ),
        title: Text(
          'New Collection',
          style: GoogleFonts.firaCode(color: Colors.white),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: GoogleFonts.firaCode(color: Colors.white),
          decoration: InputDecoration(
            hintText: 'e.g. Auth APIs',
            hintStyle: GoogleFonts.firaCode(color: Colors.grey),
            filled: true,
            fillColor: const Color(0xFF0D1117),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFF30363D)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFF58A6FF)),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: GoogleFonts.firaCode(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              if (controller.text.trim().isNotEmpty) {
                await _firebaseService
                    .addCollection(controller.text.trim());
                if (!mounted) return;
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF238636),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              'Create',
              style: GoogleFonts.firaCode(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  // DELETE COLLECTION DIALOG
  Future<void> _showDeleteCollectionDialog(String name) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF161B22),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: Color(0xFF30363D)),
        ),
        title: Text(
          'Delete Collection?',
          style: GoogleFonts.firaCode(color: Colors.white),
        ),
        content: Text(
          'All requests in "$name" will be moved to Default.',
          style: GoogleFonts.firaCode(color: Colors.grey),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              'Cancel',
              style: GoogleFonts.firaCode(color: Colors.grey),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              'Delete',
              style: GoogleFonts.firaCode(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _firebaseService.deleteCollection(name);
      setState(() => _selectedCollection = 'All');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),

      // ── APP BAR ──
      appBar: AppBar(
        elevation: 0,
        automaticallyImplyLeading: false,
        backgroundColor: const Color(0xFF161B22),
        title: Row(
          children: [
            const Icon(Icons.api, color: Color(0xFF58A6FF)),
            const SizedBox(width: 10),
            Text(
              'API Testing Tool',
              style: GoogleFonts.firaCode(
                color: const Color(0xFF58A6FF),
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Colors.grey),
            tooltip: 'Logout',
            onPressed: _logout,
          ),
          IconButton(
            icon: const Icon(Icons.delete_sweep_outlined,
                color: Colors.redAccent),
            tooltip: 'Clear All',
            onPressed: _clearAllRequests,
          ),
        ],
      ),

      // ── BODY ──
      body: Column(
        children: [
          // SEARCH BAR
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
            child: TextField(
              style: GoogleFonts.firaCode(color: Colors.white),
              onChanged: (value) =>
                  setState(() => _searchQuery = value.toLowerCase()),
              decoration: InputDecoration(
                hintText: 'Search requests...',
                hintStyle: GoogleFonts.firaCode(color: Colors.grey),
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                filled: true,
                fillColor: const Color(0xFF161B22),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          // COLLECTIONS FILTER ROW
          StreamBuilder<List<String>>(
            stream: _firebaseService.getCollections(),
            builder: (context, snapshot) {
              final collections = ['All', ...?snapshot.data];

              return SizedBox(
                height: 40,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  itemCount: collections.length + 1,
                  itemBuilder: (context, index) {
                    // ADD COLLECTION BUTTON
                    if (index == collections.length) {
                      return GestureDetector(
                        onTap: _showCreateCollectionDialog,
                        child: Container(
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF161B22),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: const Color(0xFF238636),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.add,
                                  color: Color(0xFF238636), size: 16),
                              const SizedBox(width: 4),
                              Text(
                                'New',
                                style: GoogleFonts.firaCode(
                                  color: const Color(0xFF238636),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    final collection = collections[index];
                    final isSelected = _selectedCollection == collection;

                    return GestureDetector(
                      onTap: () =>
                          setState(() => _selectedCollection = collection),
                      onLongPress: collection != 'All' &&
                              collection != 'Default'
                          ? () => _showDeleteCollectionDialog(collection)
                          : null,
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFF58A6FF)
                              : const Color(0xFF161B22),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected
                                ? const Color(0xFF58A6FF)
                                : const Color(0xFF30363D),
                          ),
                        ),
                        child: Text(
                          collection,
                          style: GoogleFonts.firaCode(
                            color:
                                isSelected ? Colors.white : Colors.grey,
                            fontSize: 12,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),

          const SizedBox(height: 12),

          // REQUESTS LIST
          Expanded(
            child: StreamBuilder<List<RequestModel>>(
              stream: _firebaseService.getRequests(
                collection: _selectedCollection,
              ),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                        color: Color(0xFF58A6FF)),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Error loading requests',
                      style: GoogleFonts.firaCode(color: Colors.red),
                    ),
                  );
                }

                List<RequestModel> requests = snapshot.data ?? [];

                // SEARCH FILTER
                if (_searchQuery.isNotEmpty) {
                  requests = requests.where((r) {
                    return r.name.toLowerCase().contains(_searchQuery) ||
                        r.url.toLowerCase().contains(_searchQuery) ||
                        r.method.toLowerCase().contains(_searchQuery);
                  }).toList();
                }

                if (requests.isEmpty) return _buildEmptyState();

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 4),
                  itemCount: requests.length,
                  itemBuilder: (context, index) =>
                      _buildRequestCard(requests[index]),
                );
              },
            ),
          ),
        ],
      ),

      // ── FAB ──
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF238636),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const RequestScreen()),
          );
        },
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text(
          'New Request',
          style: GoogleFonts.firaCode(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // ── REQUEST CARD ──
  Widget _buildRequestCard(RequestModel request) {
    final color = _methodColors[request.method] ?? Colors.white;

    return Dismissible(
      key: Key(request.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) async =>
          await _firebaseService.deleteRequest(request.id),
      background: Container(
        margin: const EdgeInsets.symmetric(vertical: 7),
        padding: const EdgeInsets.only(right: 20),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          color: Colors.red.withOpacity(0.2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete, color: Colors.red),
      ),
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => RequestScreen(existingRequest: request),
            ),
          );
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          margin: const EdgeInsets.symmetric(vertical: 7),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF161B22),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFF30363D)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.25),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              // METHOD BADGE
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: color.withOpacity(0.5)),
                ),
                child: Text(
                  request.method,
                  style: GoogleFonts.firaCode(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),

              const SizedBox(width: 14),

              // DETAILS
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      request.name,
                      style: GoogleFonts.firaCode(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      request.url,
                      style: GoogleFonts.firaCode(
                          color: Colors.grey, fontSize: 12),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    // COLLECTION BADGE
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFF58A6FF).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        request.collectionName,
                        style: GoogleFonts.firaCode(
                          color: const Color(0xFF58A6FF),
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 10),
              const Icon(Icons.arrow_forward_ios_rounded,
                  size: 15, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  // ── EMPTY STATE ──
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.api_outlined,
              size: 70, color: Colors.grey.withOpacity(0.5)),
          const SizedBox(height: 16),
          Text(
            'No Requests Yet',
            style: GoogleFonts.firaCode(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap "New Request" to begin',
            style: GoogleFonts.firaCode(color: Colors.grey, fontSize: 13),
          ),
        ],
      ),
    );
  }

  // ── CLEAR ALL ──
  Future<void> _clearAllRequests() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF161B22),
        title: Text(
          'Clear All Requests?',
          style: GoogleFonts.firaCode(color: Colors.white),
        ),
        content: Text(
          'This will delete all saved requests permanently.',
          style: GoogleFonts.firaCode(color: Colors.grey),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child:
                Text('Cancel', style: GoogleFonts.firaCode(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Delete All',
                style: GoogleFonts.firaCode(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final requests = await _firebaseService.getRequests().first;
    for (var request in requests) {
      await _firebaseService.deleteRequest(request.id);
    }
  }
}