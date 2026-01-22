import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class GrievanceDetailScreen extends StatefulWidget {
  final String grievanceId;
  final QueryDocumentSnapshot doc;

  GrievanceDetailScreen(this.grievanceId, this.doc);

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
    status = widget.doc["status"];
    remarksController.text = widget.doc["adminRemarks"] ?? "";
  }

  Future updateGrievance() async {
    await FirebaseFirestore.instance
        .collection("grievances")
        .doc(widget.grievanceId)
        .update({
      "status": status,
      "scheduledDate":
          selectedDate != null ? Timestamp.fromDate(selectedDate!) : null,
      "adminRemarks": remarksController.text,
    });

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Grievance Details")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text("Title: ${widget.doc["title"]}"),
            Text("Description: ${widget.doc["description"]}"),
            SizedBox(height: 20),

            DropdownButton<String>(
              value: status,
              items: ["Pending", "Scheduled", "Resolved"]
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (val) => setState(() => status = val!),
            ),

            ElevatedButton(
              child: Text("Select Resolution Date"),
              onPressed: () async {
                selectedDate = await showDatePicker(
                  context: context,
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(Duration(days: 365)),
                  initialDate: DateTime.now(),
                );
                setState(() {});
              },
            ),

            TextField(
              controller: remarksController,
              decoration: InputDecoration(labelText: "Admin Remarks"),
            ),

            SizedBox(height: 20),
            ElevatedButton(
              onPressed: updateGrievance,
              child: Text("Update"),
            ),
          ],
        ),
      ),
    );
  }
}
