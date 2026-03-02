import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/post.dart';
import '../providers/post_provider.dart';
import '../providers/user_provider.dart';
import '../widgets/post_card.dart';

/// Feed screen showing a list of recent memory posts
class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<PostModel> _filteredPosts = [];
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    // Load user data immediately
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (mounted) {
        final userProvider = Provider.of<UserProvider>(context, listen: false);
        await userProvider.loadUserData();
        _loadPosts();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadPosts() async {
    final postProvider = Provider.of<PostProvider>(context, listen: false);
    await postProvider.loadPosts();
    
    setState(() {
      _filteredPosts = postProvider.posts;
    });
  }

  void _searchMemories(String query) {
    final postProvider = Provider.of<PostProvider>(context, listen: false);
    
    setState(() {
      _isSearching = query.isNotEmpty;
    });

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

  void _showSearchDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Search Memories'),
        content: TextField(
          controller: _searchController,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'Search by title, content, or username...',
            border: OutlineInputBorder(),
            prefixIcon: const Icon(Icons.search, color: Color(0xFF66BB6A)),
          ),
          onChanged: (value) {
            _searchMemories(value);
          },
        ),
        actions: [
          TextButton(
            onPressed: () {
              _searchController.clear();
              _searchMemories('');
              Navigator.pop(context);
            },
            child: const Text('Clear'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final postProvider = Provider.of<PostProvider>(context);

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
                      Icons.feed,
                      size: 24,
                      color: Color(0xFF2E7D32),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              'Social Memories Feed',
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
          IconButton(
            icon: const Icon(Icons.search, color: Color(0xFF2E7D32)),
            onPressed: _showSearchDialog,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadPosts,
        color: const Color(0xFF66BB6A),
        child: postProvider.isLoading
            ? const Center(
                child: CircularProgressIndicator(
                  color: Color(0xFF66BB6A),
                ),
              )
            : postProvider.error != null
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 64,
                          color: Colors.red,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Error loading memories',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          postProvider.error!,
                          style: TextStyle(
                            color: Colors.grey[600],
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _loadPosts,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF66BB6A),
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Try Again'),
                        ),
                      ],
                    ),
                  )
                : _filteredPosts.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _isSearching ? Icons.search_off : Icons.feed_outlined,
                              size: 64,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _isSearching ? 'No memories found' : 'No memories yet',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _isSearching 
                                  ? 'Try different search terms'
                                  : 'Be the first to share a memory!',
                              style: TextStyle(
                                color: Colors.grey[600],
                              ),
                            ),
                            if (!_isSearching) ...[
                              const SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: () {
                                  Navigator.pushNamed(context, '/create');
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF66BB6A),
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text('Create Memory'),
                              ),
                            ],
                          ],
                        ),
                      )
                    : Column(
                        children: [
                          // Search results indicator
                          if (_isSearching)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              color: const Color(0xFFE8F5E9),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.search,
                                    color: Color(0xFF66BB6A),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '${_filteredPosts.length} memories found',
                                    style: const TextStyle(
                                      color: Color(0xFF2E7D32),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const Spacer(),
                                  TextButton(
                                    onPressed: () {
                                      _searchController.clear();
                                      _searchMemories('');
                                    },
                                    child: const Text('Clear'),
                                  ),
                                ],
                              ),
                            ),
                          
                          // Posts list
                          Expanded(
                            child: ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: _filteredPosts.length,
                              itemBuilder: (context, index) {
                                final post = _filteredPosts[index];
                                return PostCard(post: post);
                              },
                            ),
                          ),
                        ],
                      ),
      ),
    );
  }
}
