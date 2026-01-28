import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:zptc_connect/view/role_selection.dart';

class ResolveGrievanceScreen extends StatefulWidget {
  final String docId;
  final String title;
  final String description;
  final String status;
  final String adminRemarks;
  final List<String> imageUrls;

  const ResolveGrievanceScreen({
    super.key,
    required this.docId,
    required this.title,
    required this.description,
    required this.status,
    required this.adminRemarks,
    required this.imageUrls,
  });

  @override
  State<ResolveGrievanceScreen> createState() => _ResolveGrievanceScreenState();
}

class _ResolveGrievanceScreenState extends State<ResolveGrievanceScreen> {
  late String status;
  late TextEditingController remarksController;
  int currentImageIndex = 0;

  @override
  void initState() {
    super.initState();
    status = widget.status;
    remarksController = TextEditingController(text: widget.adminRemarks);
  }

  Future<void> updateGrievance() async {
    final dbRef = FirebaseDatabase.instance.ref("grievances/${widget.docId}");
    await dbRef.update({
      "status": status,
      "adminRemarks": remarksController.text,
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Grievance updated successfully")),
    );

    Navigator.pop(context);
  }

  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'resolved':
        return Colors.green;
      case 'in progress':
        return Colors.blue;
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1E3C72), Color(0xFF2A5298), Color(0xFF4CAF50)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Custom AppBar
              Card(
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(16),
                    bottomRight: Radius.circular(16),
                  ),
                ),
                elevation: 6,
                color: Colors.white.withOpacity(0.95),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.arrow_back,
                          color: Colors.black87,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const Expanded(
                        child: Center(
                          child: Text(
                            "Resolve Grievance",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.home, color: Colors.black87),
                        onPressed: () {
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                              builder: (_) => RoleSelectionScreen(),
                            ),
                            (route) => false,
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    elevation: 8,
                    color: Colors.white.withOpacity(0.95),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            widget.title,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E3C72),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(widget.description),
                          const SizedBox(height: 16),

                          if (widget.imageUrls.isNotEmpty)
                            SizedBox(
                              height: 240,
                              child: PageView.builder(
                                itemCount: widget.imageUrls.length,
                                onPageChanged: (index) {
                                  setState(() {
                                    currentImageIndex = index;
                                  });
                                },
                                itemBuilder: (context, index) {
                                  return GestureDetector(
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(16),
                                      child: Image.network(
                                        widget.imageUrls[index],
                                        width: double.infinity,
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          const SizedBox(height: 16),

                          DropdownButtonFormField<String>(
                            value: status,
                            items: const [
                              DropdownMenuItem(
                                value: "Pending",
                                child: Text("Pending"),
                              ),
                              DropdownMenuItem(
                                value: "In Progress",
                                child: Text("In Progress"),
                              ),
                              DropdownMenuItem(
                                value: "Resolved",
                                child: Text("Resolved"),
                              ),
                            ],
                            onChanged: (value) {
                              if (value != null) setState(() => status = value);
                            },
                            decoration: const InputDecoration(
                              labelText: "Status",
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 16),

                          TextField(
                            controller: remarksController,
                            maxLines: 3,
                            decoration: const InputDecoration(
                              labelText: "Admin Remarks",
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 24),

                          ElevatedButton(
                            onPressed: updateGrievance,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: getStatusColor(status),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              "Update Grievance",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
