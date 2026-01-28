import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:intl/intl.dart';
import 'package:video_player/video_player.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class EventListScreen extends StatefulWidget {
  const EventListScreen({super.key});

  @override
  State<EventListScreen> createState() => _EventListScreenState();
}

class _EventListScreenState extends State<EventListScreen> {
  final PageController eventPageController = PageController();
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref().child(
    "events",
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      body: StreamBuilder<DatabaseEvent>(
        stream: _dbRef.onValue,
        builder: (context, snapshot) {
          if (!snapshot.hasData || snapshot.data!.snapshot.value == null) {
            return const Center(child: CircularProgressIndicator());
          }

          // Realtime DB returns _Map<Object?, Object?> -> convert safely
          final rawData = snapshot.data!.snapshot.value as Map;
          final Map<String, dynamic> data = Map<String, dynamic>.from(rawData);

          // Convert map entries to list and sort by createdAt
          final eventsList = data.entries.toList()
            ..sort((a, b) {
              final aMap = Map<String, dynamic>.from(a.value as Map);
              final bMap = Map<String, dynamic>.from(b.value as Map);
              return (bMap["createdAt"] as int).compareTo(
                aMap["createdAt"] as int,
              );
            });

          if (eventsList.isEmpty) {
            return const Center(child: Text("No events found"));
          }

          return PageView.builder(
            controller: eventPageController,
            itemCount: eventsList.length,
            itemBuilder: (context, eventIndex) {
              final rawEvent = Map<String, dynamic>.from(
                eventsList[eventIndex].value as Map,
              );
              final title = rawEvent["title"] ?? "";
              final desc = rawEvent["description"] ?? "";
              final mediaListRaw = rawEvent["media"] as List<dynamic>? ?? [];
              final mediaList = mediaListRaw
                  .map((e) => Map<String, dynamic>.from(e as Map))
                  .toList();

              final dateMillis = rawEvent["createdAt"] as int;
              final formattedDate = DateFormat(
                "dd MMM yyyy",
              ).format(DateTime.fromMillisecondsSinceEpoch(dateMillis));

              final PageController mediaController = PageController();

              return Stack(
                children: [
                  // FULL SCREEN CARD
                  Container(
                    margin: const EdgeInsets.all(16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 8,
                          offset: Offset(2, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 40),
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E3C72),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // MEDIA (IMAGE / VIDEO)
                        Expanded(
                          child: PageView.builder(
                            controller: mediaController,
                            itemCount: mediaList.length,
                            itemBuilder: (context, index) {
                              final media = mediaList[index];
                              final type = media["mediaType"] ?? "";
                              final url = media["mediaUrl"] ?? "";

                              if (type == "image") {
                                return GestureDetector(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => FullScreenGallery(
                                          mediaList: mediaList
                                              .where(
                                                (m) =>
                                                    m["mediaType"] == "image",
                                              )
                                              .toList(),
                                          initialIndex: index,
                                        ),
                                      ),
                                    );
                                  },
                                  child: Container(
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(16),
                                      image: DecorationImage(
                                        image: NetworkImage(url),
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                );
                              } else {
                                return VideoPlayerWidget(videoUrl: url);
                              }
                            },
                          ),
                        ),

                        // IMAGE DOTS
                        if (mediaList.any(
                          (m) => m["mediaType"] == "image",
                        )) ...[
                          const SizedBox(height: 10),
                          Center(
                            child: SmoothPageIndicator(
                              controller: mediaController,
                              count: mediaList
                                  .where((m) => m["mediaType"] == "image")
                                  .length,
                              effect: const WormEffect(
                                dotWidth: 8,
                                dotHeight: 8,
                                activeDotColor: Colors.blue,
                              ),
                            ),
                          ),
                        ],

                        const SizedBox(height: 12),
                        Text(
                          desc,
                          style: const TextStyle(
                            fontSize: 16,
                            height: 1.4,
                            color: Colors.black87,
                          ),
                        ),

                        const SizedBox(height: 12),
                        if (eventIndex == 0)
                          Center(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text(
                                "Swipe for more events →",
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.black54,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),

                  // DATE BADGE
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
                        formattedDate,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  // LEFT ARROW
                  Positioned(
                    left: 8,
                    top: MediaQuery.of(context).size.height / 2 - 30,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new),
                      onPressed: () => eventPageController.previousPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      ),
                    ),
                  ),

                  // RIGHT ARROW
                  Positioned(
                    right: 8,
                    top: MediaQuery.of(context).size.height / 2 - 30,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_forward_ios),
                      onPressed: () => eventPageController.nextPage(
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

/// FULL SCREEN IMAGE VIEW
class FullScreenGallery extends StatefulWidget {
  final List<Map<String, dynamic>> mediaList;
  final int initialIndex;

  const FullScreenGallery({
    super.key,
    required this.mediaList,
    this.initialIndex = 0,
  });

  @override
  State<FullScreenGallery> createState() => _FullScreenGalleryState();
}

class _FullScreenGalleryState extends State<FullScreenGallery> {
  late PageController controller;

  @override
  void initState() {
    controller = PageController(initialPage: widget.initialIndex);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          PageView.builder(
            controller: controller,
            itemCount: widget.mediaList.length,
            itemBuilder: (_, index) => InteractiveViewer(
              child: Image.network(
                widget.mediaList[index]["mediaUrl"],
                fit: BoxFit.contain,
              ),
            ),
          ),
          Positioned(
            top: 40,
            right: 20,
            child: IconButton(
              icon: const Icon(Icons.close, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: Center(
              child: SmoothPageIndicator(
                controller: controller,
                count: widget.mediaList.length,
                effect: const WormEffect(activeDotColor: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// VIDEO PLAYER
class VideoPlayerWidget extends StatefulWidget {
  final String videoUrl;
  const VideoPlayerWidget({super.key, required this.videoUrl});

  @override
  State<VideoPlayerWidget> createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<VideoPlayerWidget> {
  late VideoPlayerController controller;

  @override
  void initState() {
    controller = VideoPlayerController.network(widget.videoUrl)
      ..initialize().then((_) => setState(() {}))
      ..play();
    super.initState();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return controller.value.isInitialized
        ? AspectRatio(
            aspectRatio: controller.value.aspectRatio,
            child: VideoPlayer(controller),
          )
        : const Center(child: CircularProgressIndicator());
  }
}
