import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/post.dart';

class DatabaseHelper {
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  static Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'posts.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE posts(
            id INTEGER PRIMARY KEY,
            title TEXT,
            body TEXT
          )
        ''');
      },
    );
  }

  // insérer articles
  static Future<void> insertPosts(List<Post> posts) async {
    final db = await database;
    await db.delete("posts"); // clear old data
    for (var post in posts) {
      await db.insert("posts", {
        "id": post.id,
        "title": post.title,
        "body": post.body,
      });
    }
  }

  // récupérer articles
  static Future<List<Post>> getPosts() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query("posts");
    return List.generate(maps.length, (i) {
      return Post(
        id: maps[i]["id"],
        title: maps[i]["title"],
        body: maps[i]["body"],
      );
    });
  }
}
