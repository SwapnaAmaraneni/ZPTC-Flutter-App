import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Resolve Grievance")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.title,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(widget.description),
            const SizedBox(height: 16),

            /// IMAGE GALLERY
            if (widget.imageUrls.isNotEmpty)
              Column(
                children: [
                  SizedBox(
                    height: 220,
                    child: PageView.builder(
                      itemCount: widget.imageUrls.length,
                      onPageChanged: (index) {
                        setState(() {
                          currentImageIndex = index;
                        });
                      },
                      itemBuilder: (context, index) {
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            widget.imageUrls[index],
                            width: double.infinity,
                            fit: BoxFit.contain,
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (widget.imageUrls.length > 1)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        widget.imageUrls.length,
                        (index) => Container(
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          width: currentImageIndex == index ? 12 : 8,
                          height: currentImageIndex == index ? 12 : 8,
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

            /// STATUS DROPDOWN
            DropdownButtonFormField<String>(
              value: status,
              items: const [
                DropdownMenuItem(value: "Pending", child: Text("Pending")),
                DropdownMenuItem(
                  value: "In Progress",
                  child: Text("In Progress"),
                ),
                DropdownMenuItem(value: "Resolved", child: Text("Resolved")),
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

            ElevatedButton(
              onPressed: updateGrievance,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: const Text("Update Grievance"),
            ),
          ],
        ),
      ),
    );
  }
}
