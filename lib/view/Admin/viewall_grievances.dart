import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:intl/intl.dart';
import 'package:zptc_connect/view/Admin/grievancedetails.dart';

class AllGrievancesScreen extends StatelessWidget {
  const AllGrievancesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final DatabaseReference dbRef = FirebaseDatabase.instance.ref("grievances");

    return Scaffold(
      appBar: AppBar(title: const Text("All Grievances (Super Admin)")),
      body: StreamBuilder<DatabaseEvent>(
        stream: dbRef.orderByChild("createdAt").onValue,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final rawData = snapshot.data?.snapshot.value;

          if (rawData == null) {
            return const Center(child: Text("No grievances found"));
          }

          // Ensure rawData is a Map
          if (rawData is! Map) {
            print("Unexpected data type: ${rawData.runtimeType}");
            return const Center(child: Text("No grievances found"));
          }

          // Convert each grievance to Map<String, dynamic> and add id
          Map<String, Map<String, dynamic>> data = {};
          rawData.forEach((key, value) {
            if (value is Map) {
              data[key] = Map<String, dynamic>.from(value);
              data[key]!['id'] = key;
            }
          });

          // Convert to List and sort by createdAt (latest first)
          List<Map<String, dynamic>> grievances = data.values.toList();
          grievances.sort(
            (a, b) => (b["createdAt"] ?? 0).compareTo(a["createdAt"] ?? 0),
          );

          if (grievances.isEmpty) {
            return const Center(child: Text("No grievances found"));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: grievances.length,
            itemBuilder: (context, index) {
              final g = grievances[index];

              final createdDate = g["createdAt"] != null
                  ? DateFormat('dd MMM yyyy, hh:mm a').format(
                      DateTime.fromMillisecondsSinceEpoch(g["createdAt"]),
                    )
                  : "N/A";

              return Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 6,
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => GrievanceDetailScreen(g["id"], g),
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title + Citizen + Status + Date
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    g["title"] ?? "",
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  if (g["citizenName"] != null)
                                    Text(
                                      "By: ${g["citizenName"]}",
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: Colors.black54,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: g["status"] == "Pending"
                                        ? Colors.orange
                                        : g["status"] == "Resolved"
                                        ? Colors.green
                                        : Colors.grey,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    g["status"] ?? "",
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  createdDate,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          g["description"] ?? "",
                          style: const TextStyle(fontSize: 16),
                        ),
                        const SizedBox(height: 12),
                        if (g["imageUrls"] != null)
                          Wrap(
                            spacing: 8,
                            children: List<String>.from(g["imageUrls"]).map((
                              url,
                            ) {
                              return ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.network(
                                  url,
                                  height: 90,
                                  width: 90,
                                  fit: BoxFit.cover,
                                ),
                              );
                            }).toList(),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
