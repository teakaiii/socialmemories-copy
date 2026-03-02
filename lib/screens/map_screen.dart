import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../models/post.dart';
import '../providers/post_provider.dart';
import '../providers/map_provider.dart';
import '../providers/user_provider.dart';
import '../widgets/memory_bottom_sheet.dart';
import '../widgets/floating_action_button.dart';
import '../screens/create_memory_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/feed_screen.dart';

/// Main map screen displaying memory pins on OpenStreetMap
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  int _selectedIndex = 0;
  final TextEditingController _searchController = TextEditingController();
  List<PostModel> _filteredPosts = [];

  @override
  void initState() {
    super.initState();
    // Load user data immediately
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (mounted) {
        final userProvider = Provider.of<UserProvider>(context, listen: false);
        await userProvider.loadUserData();
        _initializeMap();
      }
    });
  }

  Future<void> _initializeMap() async {
    final mapProvider = Provider.of<MapProvider>(context, listen: false);
    final postProvider = Provider.of<PostProvider>(context, listen: false);
    
    await mapProvider.initializeMap();
    await postProvider.loadPosts();
    
    setState(() {
      _filteredPosts = postProvider.posts;
    });
  }

  void _searchMemories(String query) {
    final postProvider = Provider.of<PostProvider>(context, listen: false);
    
    if (query.isEmpty) {
      setState(() {
        _filteredPosts = postProvider.posts;
      });
    } else {
      setState(() {
        _filteredPosts = postProvider.posts.where((post) {
          return post.title.toLowerCase().contains(query.toLowerCase()) ||
                 post.content.toLowerCase().contains(query.toLowerCase()) ||
                 post.username.toLowerCase().contains(query.toLowerCase());
        }).toList();
      });
    }
  }

  void _showMemoryDetails(PostModel post) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => MemoryBottomSheet(
        post: post,
        onClose: () => Navigator.pop(context),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mapProvider = Provider.of<MapProvider>(context);
    final postProvider = Provider.of<PostProvider>(context);
    final userProvider = Provider.of<UserProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 32,
              height: 32,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(
                  'assets/images/app_logo.png',
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return Icon(
                      Icons.place,
                      size: 24,
                      color: Color(0xFF2E7D32),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              'Social Memories',
              style: TextStyle(
                color: Color(0xFF2E7D32),
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        actions: [
          // User info
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: const Color(0xFFE8F5E9),
                  child: userProvider.userProfileImage != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.network(
                            userProvider.userProfileImage!,
                            width: 32,
                            height: 32,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Icon(
                                Icons.person,
                                color: const Color(0xFF66BB6A),
                                size: 16,
                              );
                            },
                          ),
                        )
                      : Icon(
                          Icons.person,
                          color: const Color(0xFF66BB6A),
                          size: 16,
                        ),
                ),
                const SizedBox(width: 8),
                Text(
                  userProvider.userName,
                  style: const TextStyle(
                    color: Color(0xFF2E7D32),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          // OpenStreetMap
          FlutterMap(
            mapController: mapProvider.mapController,
            options: MapOptions(
              initialCenter: mapProvider.initialPosition,
              initialZoom: 14.0,
              onTap: (tapPosition, point) {
                // Handle map tap if needed
              },
            ),
            children: [
              // OpenStreetMap tile layer
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.social_memories',
              ),
              
              // Memory markers
              MarkerLayer(
                markers: _filteredPosts.map((post) {
                  return Marker(
                    point: LatLng(post.latitude, post.longitude),
                    width: 40,
                    height: 40,
                    child: GestureDetector(
                      onTap: () => _showMemoryDetails(post),
                      child: Container(
                        decoration: BoxDecoration(
                          color: post.userId == userProvider.userId 
                              ? Color(0xFF2E7D32) // User's own posts in darker green
                              : Color(0xFF66BB6A), // Others' posts in lighter green
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.3),
                              blurRadius: 4,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.place,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),

          // Custom Location Button
          Positioned(
            top: 50,
            right: 16,
            child: FloatingActionButton(
              mini: true,
              onPressed: () async {
                await mapProvider.goToCurrentLocation();
              },
              backgroundColor: Colors.white.withOpacity(0.9),
              child: const Icon(
                Icons.my_location,
                color: Color(0xFF66BB6A),
              ),
            ),
          ),

          // Search Bar
          Positioned(
            top: 50,
            left: 16,
            right: 80,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                borderRadius: BorderRadius.circular(25),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search memories...',
                  border: InputBorder.none,
                  icon: const Icon(
                    Icons.search,
                    color: Color(0xFF66BB6A),
                  ),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, color: Color(0xFF66BB6A)),
                          onPressed: () {
                            _searchController.clear();
                            _searchMemories('');
                          },
                        )
                      : null,
                ),
                onChanged: _searchMemories,
              ),
            ),
          ),

          // Search results indicator
          if (_filteredPosts.length != postProvider.posts.length)
            Positioned(
              top: 110,
              left: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Color(0xFF66BB6A),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${_filteredPosts.length} memories found',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),

      // Floating Action Button
      floatingActionButton: const CustomFloatingActionButton(),

      // Bottom Navigation
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.95),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (index) {
            setState(() {
              _selectedIndex = index;
            });

            switch (index) {
              case 0:
                // Already on map
                break;
              case 1:
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const FeedScreen()),
                );
                break;
              case 2:
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ProfileScreen()),
                );
                break;
            }
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.map, color: Color(0xFF66BB6A)),
              label: 'Map',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.feed, color: Color(0xFF66BB6A)),
              label: 'Feed',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person, color: Color(0xFF66BB6A)),
              label: 'Profile',
            ),
          ],
          selectedItemColor: const Color(0xFF2E7D32),
          unselectedItemColor: Colors.grey,
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
      ),
    );
  }
}
