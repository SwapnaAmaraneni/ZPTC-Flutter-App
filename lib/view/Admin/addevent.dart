import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:zptc_connect/res/Constants/app_colors.dart';

class AddEventScreen extends StatefulWidget {
  const AddEventScreen({super.key});

  @override
  State<AddEventScreen> createState() => _AddEventScreenState();
}

class _AddEventScreenState extends State<AddEventScreen> {
  final titleController = TextEditingController();
  final descController = TextEditingController();
  final picker = ImagePicker();
  bool _loading = false;

  // Realtime Database reference
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref().child(
    "events",
  );

  List<XFile> selectedFiles = [];
  List<String> mediaTypes = []; // "image" or "video"

  // ------------------ PICK MEDIA ------------------
  Future<void> pickMedia({bool images = false, bool videos = false}) async {
    if (images) {
      final imgs = await picker.pickMultiImage(imageQuality: 70);
      if (imgs != null) {
        selectedFiles.addAll(imgs);
        mediaTypes.addAll(List.filled(imgs.length, "image"));
      }
    }
    if (videos) {
      final vid = await picker.pickVideo(source: ImageSource.gallery);
      if (vid != null) {
        selectedFiles.add(vid);
        mediaTypes.add("video");
      }
    }
    setState(() {});
  }

  // ------------------ CLOUDINARY UPLOAD ------------------
  Future<String?> uploadToCloudinary(File file, String type) async {
    try {
      final uri = Uri.parse(
        type == "image"
            ? "https://api.cloudinary.com/v1_1/dtnqskwcc/image/upload"
            : "https://api.cloudinary.com/v1_1/dtnqskwcc/video/upload",
      );

      final request = http.MultipartRequest("POST", uri);
      request.fields['upload_preset'] = 'ml_default';
      request.fields['folder'] = type == "image"
          ? "events/images"
          : "events/videos";
      request.files.add(await http.MultipartFile.fromPath("file", file.path));

      final response = await request.send();
      final body = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        final json = jsonDecode(body);
        return json['secure_url'];
      } else {
        debugPrint("Cloudinary error: $body");
        return null;
      }
    } catch (e) {
      debugPrint("Cloudinary exception: $e");
      return null;
    }
  }

  // ------------------ UPLOAD SINGLE FILE ------------------
  Future<Map<String, String>?> uploadFile(XFile xFile, String type) async {
    final file = File(xFile.path);
    if (!await file.exists()) return null;

    final url = await uploadToCloudinary(file, type);
    if (url == null) return null;

    return {"mediaType": type, "mediaUrl": url};
  }

  // ------------------ UPLOAD EVENT ------------------
  Future<void> uploadEvent() async {
    if (titleController.text.isEmpty ||
        descController.text.isEmpty ||
        selectedFiles.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Fill all fields & select media")),
      );
      return;
    }

    setState(() => _loading = true);

    List<Map<String, String>> mediaList = [];

    for (int i = 0; i < selectedFiles.length; i++) {
      final result = await uploadFile(selectedFiles[i], mediaTypes[i]);
      if (result != null) mediaList.add(result);
    }

    if (mediaList.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Media upload failed")));
      setState(() => _loading = false);
      return;
    }

    final now = DateTime.now();
    final eventData = {
      "title": titleController.text.trim(),
      "description": descController.text.trim(),
      "media": mediaList,
      "eventDate": DateFormat("dd MMM yyyy").format(now),
      "eventDateMillis": now.millisecondsSinceEpoch,
      "createdAt": now.millisecondsSinceEpoch,
    };

    try {
      await _dbRef.push().set(eventData);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Event uploaded successfully")),
      );

      // Clear form
      titleController.clear();
      descController.clear();
      selectedFiles.clear();
      mediaTypes.clear();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Failed to upload event: $e")));
    }

    setState(() => _loading = false);
    Navigator.pop(context);
  }

  void removeMedia(int index) {
    selectedFiles.removeAt(index);
    mediaTypes.removeAt(index);
    setState(() {});
  }

  // ------------------ UI ------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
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
              // AppBar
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
                            "Add Event",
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
                        onPressed: () => Navigator.popUntil(
                          context,
                          (route) => route.isFirst,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              // Form
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    elevation: 8,
                    color: Colors.white.withOpacity(0.95),
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          TextField(
                            controller: titleController,
                            decoration: InputDecoration(
                              labelText: "Title",
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          TextField(
                            controller: descController,
                            maxLines: 3,
                            decoration: InputDecoration(
                              labelText: "Description",
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              ElevatedButton.icon(
                                onPressed: _loading
                                    ? null
                                    : () => pickMedia(images: true),
                                icon: const Icon(
                                  Icons.image,
                                  color: Colors.white,
                                ),
                                label: const Text("Pick Images"),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primaryColorDark,
                                  foregroundColor: Colors.white,
                                ),
                              ),
                              ElevatedButton.icon(
                                onPressed: _loading
                                    ? null
                                    : () => pickMedia(videos: true),
                                icon: const Icon(
                                  Icons.video_collection,
                                  color: Colors.white,
                                ),
                                label: const Text("Pick Video"),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primaryColorDark,
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          if (selectedFiles.isNotEmpty)
                            SizedBox(
                              height: 100,
                              child: ListView.builder(
                                scrollDirection: Axis.horizontal,
                                itemCount: selectedFiles.length,
                                itemBuilder: (context, index) {
                                  final file = selectedFiles[index];
                                  final type = mediaTypes[index];
                                  return Stack(
                                    children: [
                                      Container(
                                        margin: const EdgeInsets.all(8),
                                        width: 100,
                                        height: 100,
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          border: Border.all(
                                            color: Colors.grey.shade400,
                                          ),
                                          image: type == "image"
                                              ? DecorationImage(
                                                  image: FileImage(
                                                    File(file.path),
                                                  ),
                                                  fit: BoxFit.cover,
                                                )
                                              : null,
                                          color: type == "video"
                                              ? Colors.black54
                                              : null,
                                        ),
                                        child: type == "video"
                                            ? const Center(
                                                child: Icon(
                                                  Icons.play_arrow,
                                                  color: Colors.white,
                                                  size: 40,
                                                ),
                                              )
                                            : null,
                                      ),
                                      Positioned(
                                        right: 0,
                                        top: 0,
                                        child: GestureDetector(
                                          onTap: () => removeMedia(index),
                                          child: Container(
                                            decoration: const BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: Colors.red,
                                            ),
                                            child: const Icon(
                                              Icons.close,
                                              color: Colors.white,
                                              size: 20,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ),
                          const SizedBox(height: 20),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _loading ? null : uploadEvent,
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                backgroundColor: AppColors.primaryColorDark,
                              ),
                              child: Text(
                                _loading ? "Uploading..." : "Upload Event",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                ),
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
