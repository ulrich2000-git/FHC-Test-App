import 'package:flutter/material.dart';
import 'services/api_service.dart';
import 'models/post.dart';
import 'post_detail_page.dart';
import 'db/database_helper.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Post> localPosts = [];
  bool isLoading = true;
  String query = "";
  String errorMessage = "";

  @override
  void initState() {
    super.initState();
    _loadLocalData();
  }

  Future<void> _loadLocalData() async {
    try {
      // Charger depuis SQLite
      final postsFromDb = await DatabaseHelper.getPosts();
      if (postsFromDb.isNotEmpty) {
        setState(() {
          localPosts = postsFromDb;
          isLoading = false;
        });
      }

      // Actualiser avec API
      final postsFromApi = await ApiService.fetchPosts();
      if (postsFromApi.isNotEmpty) {
        await DatabaseHelper.insertPosts(postsFromApi);
        setState(() {
          localPosts = postsFromApi;
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage = "Aucun article trouvé.";
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = "Erreur API : $e";
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredPosts =
        localPosts
            .where((post) => post.title.toLowerCase().contains(query))
            .toList();

    return Scaffold(
      appBar: AppBar(title: const Text("FHC Test App")),
      body: Column(
        children: [
          // 🔍 Recherche
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              decoration: const InputDecoration(
                hintText: "Rechercher un article...",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) {
                setState(() {
                  query = value.toLowerCase();
                });
              },
            ),
          ),

          // 📋 Liste articles
          Expanded(
            child:
                isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : errorMessage.isNotEmpty
                    ? Center(child: Text(errorMessage))
                    : filteredPosts.isEmpty
                    ? const Center(child: Text("Aucun article à afficher."))
                    : ListView.builder(
                      itemCount: filteredPosts.length,
                      itemBuilder: (context, index) {
                        final post = filteredPosts[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(
                            vertical: 5,
                            horizontal: 10,
                          ),
                          child: ListTile(
                            title: Text(
                              post.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              post.body.length > 50
                                  ? "${post.body.substring(0, 50)}..."
                                  : post.body,
                            ),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => PostDetailPage(post: post),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
          ),
        ],
      ),
    );
  }
}
