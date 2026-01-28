import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:intl/intl.dart';

class GrievanceDetailScreen extends StatefulWidget {
  final String grievanceId;
  final Map<String, dynamic> grievance;

  GrievanceDetailScreen(this.grievanceId, this.grievance);

  @override
  _GrievanceDetailScreenState createState() => _GrievanceDetailScreenState();
}

class _GrievanceDetailScreenState extends State<GrievanceDetailScreen> {
  DateTime? selectedDate;
  String status = "Pending";
  final remarksController = TextEditingController();

  @override
  void initState() {
    super.initState();
    status = widget.grievance["status"] ?? "Pending";
    remarksController.text = widget.grievance["adminRemarks"] ?? "";
  }

  Future<void> updateGrievance() async {
    final DatabaseReference dbRef = FirebaseDatabase.instance.ref().child(
      "grievances",
    );

    await dbRef.child(widget.grievanceId).update({
      "status": status,
      "adminRemarks": remarksController.text,
      "scheduledDate": selectedDate?.millisecondsSinceEpoch,
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Grievance updated successfully")),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final grievance = widget.grievance;

    final createdDate = DateFormat(
      'dd MMM yyyy, hh:mm a',
    ).format(DateTime.fromMillisecondsSinceEpoch(grievance["createdAt"] ?? 0));

    return Scaffold(
      appBar: AppBar(title: const Text("Grievance Details")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Title: ${grievance["title"]}",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              "Description: ${grievance["description"]}",
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 8),
            Text(
              "Citizen: ${grievance["citizenName"]} (${grievance["citizenId"]})",
            ),
            const SizedBox(height: 8),
            Text("Created At: $createdDate"),
            const SizedBox(height: 16),

            /// Images
            if (grievance["imageUrls"] != null)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: List<String>.from(grievance["imageUrls"])
                    .map(
                      (url) => ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          url,
                          height: 120,
                          width: 120,
                          fit: BoxFit.cover,
                        ),
                      ),
                    )
                    .toList(),
              ),
            const SizedBox(height: 16),

            /// Status Dropdown
            DropdownButton<String>(
              value: status,
              items: [
                "Pending",
                "Scheduled",
                "Resolved",
              ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (val) => setState(() => status = val!),
            ),
            const SizedBox(height: 12),

            /// Select scheduled date
            ElevatedButton(
              onPressed: () async {
                selectedDate = await showDatePicker(
                  context: context,
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                  initialDate: DateTime.now(),
                );
                setState(() {});
              },
              child: Text(
                selectedDate == null
                    ? "Select Resolution Date"
                    : "Scheduled: ${DateFormat('dd MMM yyyy').format(selectedDate!)}",
              ),
            ),
            const SizedBox(height: 12),

            /// Admin Remarks
            TextField(
              controller: remarksController,
              decoration: const InputDecoration(
                labelText: "Admin Remarks",
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 20),

            /// Update button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: updateGrievance,
                child: const Text("Update Grievance"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
