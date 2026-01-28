import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:intl/intl.dart';
import 'package:zptc_connect/view/Admin/resolve_grievance_screen.dart';

class SuperAdminGrievances extends StatelessWidget {
  const SuperAdminGrievances({super.key});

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
    final dbRef = FirebaseDatabase.instance.ref("grievances");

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
              // AppBar-like Card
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
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.black87),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const Expanded(
                        child: Center(
                          child: Text(
                            "All Grievances",
                            style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87),
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.home, color: Colors.black87),
                        onPressed: () {
                          Navigator.popUntil(context, (route) => route.isFirst);
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // =========================
              // Grievances List
              // =========================
              Expanded(
                child: StreamBuilder<DatabaseEvent>(
                  stream: dbRef.onValue,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (!snapshot.hasData || snapshot.data!.snapshot.value == null) {
                      return const Center(
                        child: Text(
                          "No grievances found",
                          style: TextStyle(color: Colors.white),
                        ),
                      );
                    }

                    final rawData =
                        snapshot.data!.snapshot.value as Map<dynamic, dynamic>;

                    List<Map<String, dynamic>> grievances = [];
                    rawData.forEach((key, val) {
                      final grievance = Map<String, dynamic>.from(val);
                      grievance["id"] = key;
                      grievances.add(grievance);
                    });

                    grievances.sort(
                      (a, b) => (b["createdAt"] ?? 0).compareTo(a["createdAt"] ?? 0),
                    );

                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      itemCount: grievances.length,
                      itemBuilder: (context, index) {
                        final g = grievances[index];
                        final date = g["createdAt"] != null
                            ? DateFormat('dd MMM yyyy, hh:mm a').format(
                                DateTime.fromMillisecondsSinceEpoch(g["createdAt"]))
                            : "N/A";
                        final images = List<String>.from(g["imageUrls"] ?? []);

                        return Card(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 6,
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          color: Colors.white.withOpacity(0.9),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ResolveGrievanceScreen(
                                    docId: g["id"],
                                    title: g["title"] ?? "",
                                    description: g["description"] ?? "",
                                    status: g["status"] ?? "Pending",
                                    adminRemarks: g["adminRemarks"] ?? "",
                                    imageUrls: images,
                                  ),
                                ),
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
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
                                                  color: Color(0xFF1E3C72)),
                                            ),
                                            if (g["citizenName"] != null)
                                              Text(
                                                "By: ${g["citizenName"]}",
                                                style: const TextStyle(
                                                    fontSize: 14, color: Colors.black54),
                                              ),
                                          ],
                                        ),
                                      ),
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.end,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 12, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: getStatusColor(g["status"] ?? "Pending"),
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            child: Text(
                                              g["status"] ?? "",
                                              style: const TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            date,
                                            style: const TextStyle(
                                                fontSize: 12, color: Colors.black54),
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
                                  if (images.isNotEmpty)
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: images.map((url) {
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
              ),
            ],
          ),
        ),
      ),
    );
  }
}
