import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class MyGrievancesScreen extends StatefulWidget {
  const MyGrievancesScreen({super.key});

  @override
  State<MyGrievancesScreen> createState() => _MyGrievancesScreenState();
}

class _MyGrievancesScreenState extends State<MyGrievancesScreen> {
  final PageController grievancePageController = PageController();
  final List<String> steps = ["Pending", "In Progress", "Resolved"];
  int currentImageIndex = 0;

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("grievances")
            .where("citizenId", isEqualTo: uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;
          if (docs.isEmpty) {
            return const Center(child: Text("No grievances found"));
          }

          // Sort by grievanceDateMillis descending
          final sortedDocs = docs.toList()
            ..sort((a, b) {
              final aMillis =
                  (a.data() as Map<String, dynamic>)["grievanceDateMillis"] ??
                  0;
              final bMillis =
                  (b.data() as Map<String, dynamic>)["grievanceDateMillis"] ??
                  0;
              return bMillis.compareTo(aMillis);
            });

          return PageView.builder(
            controller: grievancePageController,
            itemCount: sortedDocs.length,
            itemBuilder: (context, grievanceIndex) {
              final doc =
                  sortedDocs[grievanceIndex].data() as Map<String, dynamic>;

              final title = doc["title"] ?? "";
              final description = doc["description"] ?? "";
              final status = doc["status"] ?? "Pending";
              final adminRemarks = doc["adminRemarks"] ?? "";
              final grievanceDateMillis = doc["grievanceDateMillis"] ?? 0;

              // Handle multiple images
              List<String> imageUrls = [];
              final rawImages = doc["imageUrls"];
              if (rawImages != null && rawImages is List) {
                imageUrls = List<String>.from(rawImages);
              }

              final grievanceDate = DateFormat("dd MMM yyyy").format(
                DateTime.fromMillisecondsSinceEpoch(grievanceDateMillis),
              );

              int currentStep = steps.indexWhere(
                (e) => e.toLowerCase() == status.toLowerCase(),
              );
              if (currentStep == -1) currentStep = 0;

              return Stack(
                children: [
                  /// FULL SCREEN CARD
                  Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: SizedBox.expand(
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        color: Colors.white,
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 40),

                              /// TITLE
                              Text(
                                title,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1E3C72),
                                ),
                              ),

                              const SizedBox(height: 20),

                              /// IMAGE GALLERY
                              if (imageUrls.isNotEmpty)
                                Column(
                                  children: [
                                    SizedBox(
                                      height:
                                          300, // enough height to show image
                                      width: double.infinity, // full width
                                      child: PageView.builder(
                                        itemCount: imageUrls.length,
                                        onPageChanged: (index) {
                                          setState(() {
                                            currentImageIndex = index;
                                          });
                                        },
                                        itemBuilder: (context, index) {
                                          return GestureDetector(
                                            onTap: () {
                                              // full screen
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (_) => Scaffold(
                                                    backgroundColor:
                                                        Colors.black,
                                                    body: Stack(
                                                      children: [
                                                        Center(
                                                          child: InteractiveViewer(
                                                            child: Image.network(
                                                              imageUrls[index],
                                                              fit: BoxFit
                                                                  .contain,
                                                              width: double
                                                                  .infinity,
                                                              height: double
                                                                  .infinity,
                                                            ),
                                                          ),
                                                        ),
                                                        Positioned(
                                                          top: 40,
                                                          right: 20,
                                                          child: IconButton(
                                                            icon: const Icon(
                                                              Icons.close,
                                                              color:
                                                                  Colors.white,
                                                              size: 28,
                                                            ),
                                                            onPressed: () =>
                                                                Navigator.pop(
                                                                  context,
                                                                ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              );
                                            },
                                            child: ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(16),
                                              child: Image.network(
                                                imageUrls[index],
                                                width: double.infinity,
                                                height:
                                                    300, // card image height
                                                fit: BoxFit
                                                    .contain, // no cropping
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    if (imageUrls.length > 1)
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: List.generate(
                                          imageUrls.length,
                                          (index) {
                                            return Container(
                                              margin:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 3,
                                                  ),
                                              width: currentImageIndex == index
                                                  ? 12
                                                  : 8,
                                              height: currentImageIndex == index
                                                  ? 12
                                                  : 8,
                                              decoration: BoxDecoration(
                                                color:
                                                    currentImageIndex == index
                                                    ? Colors.orange
                                                    : Colors.grey,
                                                shape: BoxShape.circle,
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    const SizedBox(height: 12),
                                  ],
                                ),

                              const SizedBox(height: 20),

                              /// STATUS STEPPER
                              SizedBox(
                                height: 70,
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    Positioned(
                                      top: 14,
                                      left: 20,
                                      right: 20,
                                      child: Container(
                                        height: 4,
                                        color: Colors.grey.shade300,
                                      ),
                                    ),
                                    Row(
                                      children: List.generate(steps.length, (
                                        i,
                                      ) {
                                        final isDone = i < currentStep;
                                        final isActive = i == currentStep;

                                        final color = isDone
                                            ? Colors.green
                                            : isActive
                                            ? Colors.orange
                                            : Colors.grey.shade300;

                                        return Expanded(
                                          child: Column(
                                            children: [
                                              Container(
                                                width: 26,
                                                height: 26,
                                                decoration: BoxDecoration(
                                                  color: color,
                                                  shape: BoxShape.circle,
                                                ),
                                                child: isDone
                                                    ? const Icon(
                                                        Icons.check,
                                                        size: 16,
                                                        color: Colors.white,
                                                      )
                                                    : null,
                                              ),
                                              const SizedBox(height: 8),
                                              Text(
                                                steps[i],
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: isActive
                                                      ? FontWeight.bold
                                                      : FontWeight.normal,
                                                  color: isActive
                                                      ? Colors.orange
                                                      : Colors.grey.shade600,
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      }),
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 16),

                              /// DESCRIPTION
                              const Text(
                                "Description",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.teal,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(description),

                              const SizedBox(height: 12),

                              /// ADMIN REMARKS
                              if (adminRemarks.isNotEmpty) ...[
                                const Text(
                                  "Admin Remarks",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.teal,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  adminRemarks,
                                  style: const TextStyle(
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ],

                              const SizedBox(height: 40),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  /// DATE BADGE
                  Positioned(
                    top: 28,
                    right: 28,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFF1E3C72),
                            Color(0xFF2A5298),
                            Color(0xFF4CAF50),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Text(
                        grievanceDate,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  /// LEFT ARROW
                  if (grievanceIndex > 0)
                    Positioned(
                      left: 8,
                      top: MediaQuery.of(context).size.height / 2 - 30,
                      child: IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new),
                        onPressed: () => grievancePageController.previousPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        ),
                      ),
                    ),

                  /// RIGHT ARROW
                  if (grievanceIndex < sortedDocs.length - 1)
                    Positioned(
                      right: 8,
                      top: MediaQuery.of(context).size.height / 2 - 30,
                      child: IconButton(
                        icon: const Icon(Icons.arrow_forward_ios),
                        onPressed: () => grievancePageController.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        ),
                      ),
                    ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

/// FULL SCREEN GALLERY VIEW
class FullScreenGallery extends StatefulWidget {
  final List<String> imageUrls;
  final int initialIndex;
  const FullScreenGallery({
    super.key,
    required this.imageUrls,
    this.initialIndex = 0,
  });

  @override
  State<FullScreenGallery> createState() => _FullScreenGalleryState();
}

class _FullScreenGalleryState extends State<FullScreenGallery> {
  late PageController controller;

  @override
  void initState() {
    super.initState();
    controller = PageController(initialPage: widget.initialIndex);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          PageView.builder(
            controller: controller,
            itemCount: widget.imageUrls.length,
            itemBuilder: (context, index) {
              return InteractiveViewer(
                child: Center(
                  child: Image.network(
                    widget.imageUrls[index],
                    fit: BoxFit.contain,
                  ),
                ),
              );
            },
          ),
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
