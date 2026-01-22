import 'dart:io';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:zptc_connect/res/Constants/app_colors.dart';

class RaiseGrievanceScreen extends StatefulWidget {
  const RaiseGrievanceScreen({super.key});

  @override
  State<RaiseGrievanceScreen> createState() => _RaiseGrievanceScreenState();
}

class _RaiseGrievanceScreenState extends State<RaiseGrievanceScreen> {
  final titleController = TextEditingController();
  final descController = TextEditingController();
  final picker = ImagePicker();

  final List<File> capturedImages = []; // max 3 images
  bool _loading = false;

  // ---------------- CAPTURE IMAGE (MAX 3) ----------------
  Future<void> captureImage() async {
    if (capturedImages.length >= 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("You can capture maximum 3 images")),
      );
      return;
    }

    final img = await picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 70,
    );

    if (img != null) {
      setState(() {
        capturedImages.add(File(img.path));
      });
    }
  }

  // ---------------- UPLOAD IMAGE TO CLOUDINARY ----------------
  Future<String?> uploadToCloudinary(File file) async {
    try {
      final uri = Uri.parse(
        "https://api.cloudinary.com/v1_1/dtnqskwcc/image/upload",
      );
      final request = http.MultipartRequest("POST", uri);

      request.fields['upload_preset'] = 'ml_default';
      request.fields['folder'] = "grievances/images";
      request.files.add(await http.MultipartFile.fromPath("file", file.path));

      final response = await request.send();
      final body = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        final json = jsonDecode(body);
        return json['secure_url'];
      }
      return null;
    } catch (e) {
      debugPrint("Cloudinary exception: $e");
      return null;
    }
  }

  // ---------------- SUBMIT GRIEVANCE ----------------
  Future<void> submitGrievance() async {
    if (titleController.text.isEmpty || descController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Please fill all fields")));
      return;
    }

    if (capturedImages.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please capture at least one image")),
      );
      return;
    }

    setState(() => _loading = true);
    final uid = FirebaseAuth.instance.currentUser!.uid;

    // Upload images
    final List<String> imageUrls = [];
    for (final image in capturedImages) {
      final url = await uploadToCloudinary(image);
      if (url != null) imageUrls.add(url);
    }

    final now = DateTime.now();

    await FirebaseFirestore.instance.collection("grievances").add({
      "citizenId": uid,
      "title": titleController.text,
      "description": descController.text,
      "status": "Pending",
      "createdAt": Timestamp.fromDate(now),
      "grievanceDate": DateFormat("dd MMM yyyy").format(now),
      "grievanceDateMillis": now.millisecondsSinceEpoch,
      "adminRemarks": "",
      "imageUrls": imageUrls, // MULTIPLE IMAGES
    });

    setState(() => _loading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Grievance submitted successfully")),
    );

    titleController.clear();
    descController.clear();
    capturedImages.clear();

    Navigator.pop(context);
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
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              elevation: 8,
              color: Colors.white.withOpacity(0.95),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      "Raise Grievance",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryColorDark,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),

                    /// TITLE
                    TextField(
                      controller: titleController,
                      decoration: InputDecoration(
                        labelText: "Issue Title",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    /// DESCRIPTION
                    TextField(
                      controller: descController,
                      maxLines: 4,
                      decoration: InputDecoration(
                        labelText: "Description",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    /// CAPTURE BUTTON
                    ElevatedButton.icon(
                      onPressed: captureImage,
                      icon: const Icon(Icons.camera_alt, color: Colors.white),
                      label: Text("Capture Photo (${capturedImages.length}/3)"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryColorDark,
                        foregroundColor: Colors.white,
                      ),
                    ),

                    const SizedBox(height: 12),

                    /// IMAGE PREVIEW GRID
                    if (capturedImages.isNotEmpty)
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: List.generate(capturedImages.length, (index) {
                          return Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.file(
                                  capturedImages[index],
                                  width: 90,
                                  height: 90,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              Positioned(
                                right: 0,
                                top: 0,
                                child: GestureDetector(
                                  onTap: () => setState(() {
                                    capturedImages.removeAt(index);
                                  }),
                                  child: const CircleAvatar(
                                    radius: 12,
                                    backgroundColor: Colors.red,
                                    child: Icon(
                                      Icons.close,
                                      size: 14,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        }),
                      ),

                    const SizedBox(height: 24),

                    /// SUBMIT BUTTON
                    ElevatedButton(
                      onPressed: _loading ? null : submitGrievance,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryColorDark,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        _loading ? "Submitting..." : "Submit Grievance",
                        style: const TextStyle(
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
      ),
    );
  }
}
