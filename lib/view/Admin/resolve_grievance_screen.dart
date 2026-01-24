import 'package:cloud_firestore/cloud_firestore.dart';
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
    await FirebaseFirestore.instance
        .collection("grievances")
        .doc(widget.docId)
        .update({"status": status, "adminRemarks": remarksController.text});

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
              // =========================
              // Custom AppBar Card
              // =========================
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

              // =========================
              // Content
              // =========================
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
                          /// TITLE
                          Text(
                            widget.title,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E3C72),
                            ),
                          ),
                          const SizedBox(height: 8),

                          /// DESCRIPTION
                          Text(widget.description),
                          const SizedBox(height: 16),

                          /// IMAGE GALLERY
                          if (widget.imageUrls.isNotEmpty)
                            Column(
                              children: [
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
                                        onTap: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  FullScreenImageViewer(
                                                    imageUrls: widget.imageUrls,
                                                    initialIndex: index,
                                                  ),
                                            ),
                                          );
                                        },
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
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
                                const SizedBox(height: 8),

                                /// DOTS (only if multiple)
                                if (widget.imageUrls.length > 1)
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: List.generate(
                                      widget.imageUrls.length,
                                      (index) => Container(
                                        margin: const EdgeInsets.symmetric(
                                          horizontal: 3,
                                        ),
                                        width: currentImageIndex == index
                                            ? 12
                                            : 8,
                                        height: currentImageIndex == index
                                            ? 12
                                            : 8,
                                        decoration: BoxDecoration(
                                          color: currentImageIndex == index
                                              ? Colors.orange
                                              : Colors.grey,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ),
                                  ),
                                const SizedBox(height: 16),
                              ],
                            ),

                          /// STATUS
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
                              if (value != null) {
                                setState(() => status = value);
                              }
                            },
                            decoration: const InputDecoration(
                              labelText: "Status",
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 16),

                          /// ADMIN REMARKS
                          TextField(
                            controller: remarksController,
                            maxLines: 3,
                            decoration: const InputDecoration(
                              labelText: "Admin Remarks",
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 24),

                          /// UPDATE BUTTON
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

//
// ================= FULL SCREEN IMAGE VIEW =================
//
class FullScreenImageViewer extends StatelessWidget {
  final List<String> imageUrls;
  final int initialIndex;

  const FullScreenImageViewer({
    super.key,
    required this.imageUrls,
    required this.initialIndex,
  });

  @override
  Widget build(BuildContext context) {
    final PageController controller = PageController(initialPage: initialIndex);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          PageView.builder(
            controller: controller,
            itemCount: imageUrls.length,
            itemBuilder: (context, index) {
              return Center(
                child: InteractiveViewer(
                  child: Image.network(
                    imageUrls[index],
                    fit: BoxFit.contain,
                    width: double.infinity,
                  ),
                ),
              );
            },
          ),

          /// CLOSE ICON
          Positioned(
            top: 40,
            right: 20,
            child: IconButton(
              icon: const Icon(Icons.close, color: Colors.white, size: 28),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ],
      ),
    );
  }
}
