import 'package:flutter/material.dart';
// Note: 'dart:io' is not strictly needed for web/XFile, 
// but it's often included in Flutter projects.
import 'package:image_picker/image_picker.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: InstaHomePage(),
    );
  }
}

// Converted to StatefulWidget to manage the 'Your Story' image state
class InstaHomePage extends StatefulWidget {
  const InstaHomePage({super.key});

  @override
  State<InstaHomePage> createState() => _InstaHomePageState();
}

class _InstaHomePageState extends State<InstaHomePage> {
  // State to hold the picked image file
  XFile? _storyImage;

  // The ImagePicker instance
  final ImagePicker _picker = ImagePicker();

  // Function to handle image picking
  Future<void> _pickImage() async {
    // Allows user to choose an image from the gallery/file system
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      setState(() {
        _storyImage = image;
      });
      // Optional feedback
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Image picked for your story!')),
      );
    }
  }

  // List of Story profile picture URLs
  final List<String> storyImageUrls = [
    "https://picsum.photos/id/10/80/80",
    "https://picsum.photos/id/20/80/80",
    "https://picsum.photos/id/30/80/80",
    "https://picsum.photos/id/40/80/80",
    "https://picsum.photos/id/50/80/80",
  ];

  // List of Post image URLs
  final List<String> postImageUrls = [
    "https://picsum.photos/id/100/600/600",
    "https://picsum.photos/id/101/600/600",
    "https://picsum.photos/id/102/600/600",
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 1,
        backgroundColor: Colors.white,
        title: const Text(
          "Instagram",
          style: TextStyle(
            color: Colors.black,
            fontSize: 34,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: const [
          Icon(Icons.favorite_border, color: Colors.black),
          SizedBox(width: 15),
          Icon(Icons.send, color: Colors.black),
          SizedBox(width: 10),
        ],
      ),

      body: ListView(
        children: [
          // Stories Section
          SizedBox(
            height: 110,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: storyImageUrls.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  // Your Story Widget (interactive)
                  return _buildYourStory(
                    onAddPressed: _pickImage,
                    pickedImage: _storyImage,
                  );
                } else {
                  // Other Stories Widget
                  return _buildOtherStory(
                    imageUrl: storyImageUrls[index - 1],
                    username: "User $index",
                  );
                }
              },
            ),
          ),

          const Divider(),

          // Posts Section
          ...postImageUrls.map((imgUrl) {
            return PostWidget(imageUrl: imgUrl);
          }).toList(),
        ],
      ),
    );
  }

  // Modified Widget for Your Story
  Widget _buildYourStory({required VoidCallback onAddPressed, XFile? pickedImage}) {
    // Determine the profile image source
    final ImageProvider profileImage;
    final Widget iconOverlay;
    
    if (pickedImage != null) {
      // Use the picked image. XFile.path works for NetworkImage on web.
      // Note: For native mobile, you might need FileImage(File(pickedImage.path)) 
      // but NetworkImage(pickedImage.path) is often sufficient for web demo/mock.
      profileImage = NetworkImage(pickedImage.path); 
      // Remove the '+' icon when a story is active
      iconOverlay = const SizedBox.shrink(); 
    } else {
      // Default placeholder image
      profileImage = const NetworkImage("https://picsum.photos/id/60/70/70");
      // The '+' icon for adding a story
      iconOverlay = Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          color: Colors.blue,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2),
        ),
        child: const Icon(
          Icons.add,
          color: Colors.white,
          size: 16,
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: GestureDetector( // Tappable area
        onTap: onAddPressed, // Calls the _pickImage function
        child: Column(
          children: [
            Stack(
              alignment: Alignment.bottomRight,
              children: [
                CircleAvatar(
                  radius: 35,
                  backgroundImage: profileImage,
                ),
                iconOverlay, // Show the '+' icon or an empty box
              ],
            ),
            const SizedBox(height: 5),
            Text(
              "Your Story",
              style: TextStyle(
                fontSize: 12, 
                color: pickedImage != null ? Colors.blue.shade700 : Colors.black87,
                fontWeight: pickedImage != null ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget for other users' stories (no change)
  Widget _buildOtherStory({required String imageUrl, required String username}) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(3),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [Colors.red, Colors.orange, Colors.purple],
              ),
            ),
            child: CircleAvatar(
              radius: 32,
              backgroundImage: NetworkImage(imageUrl),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            username,
            style: const TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }
}

// Post Widget with state management for like and save (no change)
class PostWidget extends StatefulWidget {
  final String imageUrl;

  const PostWidget({super.key, required this.imageUrl});

  @override
  State<PostWidget> createState() => _PostWidgetState();
}

class _PostWidgetState extends State<PostWidget> {
  bool isLiked = false;
  bool isSaved = false;

  void _showCommentsBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          minChildSize: 0.3,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return Column(
              children: [
                // Handle bar
                Container(
                  margin: const EdgeInsets.only(top: 10, bottom: 10),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                // Comments header
                const Padding(
                  padding: EdgeInsets.all(12.0),
                  child: Text(
                    "Comments",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Divider(height: 1),
                // Comments list
                Expanded(
                  child: ListView.builder(
                    controller: scrollController,
                    itemCount: 10,
                    itemBuilder: (context, index) {
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundImage: NetworkImage(
                            "https://picsum.photos/id/${index + 200}/50/50",
                          ),
                        ),
                        title: RichText(
                          text: TextSpan(
                            style: const TextStyle(color: Colors.black),
                            children: [
                              TextSpan(
                                text: "user${index + 1} ",
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              const TextSpan(
                                text: "This is a great post! 🔥",
                              ),
                            ],
                          ),
                        ),
                        subtitle: Text(
                          "${index + 1}h ago",
                          style: TextStyle(color: Colors.grey[600], fontSize: 12),
                        ),
                        trailing: const Icon(
                          Icons.favorite_border,
                          size: 16,
                        ),
                      );
                    },
                  ),
                ),
                // Comment input field
                Container(
                  padding: const EdgeInsets.all(8.0),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border(
                      top: BorderSide(color: Colors.grey[300]!),
                    ),
                  ),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        radius: 18,
                        backgroundImage: NetworkImage("https://picsum.photos/id/60/50/50"),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          decoration: InputDecoration(
                            hintText: "Add a comment...",
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(25),
                              borderSide: BorderSide.none,
                            ),
                            filled: true,
                            fillColor: Colors.grey[100],
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(Icons.send, color: Colors.blue),
                        onPressed: () {},
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Post Header
        ListTile(
          leading: CircleAvatar(
            backgroundImage: NetworkImage(widget.imageUrl),
          ),
          title: const Text(
            "Username",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          trailing: const Icon(Icons.more_vert),
        ),

        // Post Image
        Image.network(
          widget.imageUrl,
          fit: BoxFit.cover,
          width: double.infinity,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(50.0),
                child: CircularProgressIndicator(),
              ),
            );
          },
        ),

        // Actions Row
        Row(
          children: [
            // Like button
            IconButton(
              icon: Icon(
                isLiked ? Icons.favorite : Icons.favorite_border,
                color: isLiked ? Colors.red : Colors.black,
              ),
              onPressed: () {
                setState(() {
                  isLiked = !isLiked;
                });
              },
            ),
            // Comment button
            IconButton(
              icon: const Icon(Icons.comment_outlined),
              onPressed: _showCommentsBottomSheet,
            ),
            // Share button
            IconButton(
              icon: const Icon(Icons.send),
              onPressed: () {},
            ),
            const Spacer(),
            // Save/Bookmark button
            IconButton(
              icon: Icon(
                isSaved ? Icons.bookmark : Icons.bookmark_border,
                color: Colors.black,
              ),
              onPressed: () {
                setState(() {
                  isSaved = !isSaved;
                });
              },
            ),
          ],
        ),

        // Likes and Caption
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0),
          child: Text(
            isLiked
                ? "Liked by you and 501 others"
                : "Liked by user1 and 500 others",
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),

        const Padding(
          padding: EdgeInsets.all(12.0),
          child: Text("A nice view loaded from URL! #FlutterUI"),
        ),

        const SizedBox(height: 15),
      ],
    );
  }
}