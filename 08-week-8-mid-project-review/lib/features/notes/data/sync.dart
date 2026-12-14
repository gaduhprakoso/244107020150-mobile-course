import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:sqflite/sqflite.dart';

import 'local/db.dart';
import 'local/post.dart';

Future<List<Post>> readCachedPosts() async {
  final db = await openNotesDb();
  final rows = await db.query('cached_posts', orderBy: 'id ASC');
  final posts = <Post>[];
  for (final row in rows) {
    try {
      final list = jsonDecode(row['payload'] as String) as List<dynamic>;
      posts.addAll(
        list.map((e) => Post.fromJson(Map<String, dynamic>.from(e as Map))),
      );
    } catch (_) {
      // Payload rusak dilewati agar satu baris korup tidak merusak semua.
    }
  }
  return posts;
}

Future<void> writeCachedPosts(List<Post> posts) async {
  final db = await openNotesDb();
  await db.delete('cached_posts');
  final payload = jsonEncode(posts.map((p) => p.toJson()).toList());
  await db.insert('cached_posts', {
    'id': 1,
    'payload': payload,
    'cached_at': DateTime.now().toIso8601String(),
  }, conflictAlgorithm: ConflictAlgorithm.replace);
}

Future<List<Post>> fetchPostsFromNetwork() async {
  final dio = Dio();
  final res = await dio.get('https://jsonplaceholder.typicode.com/posts');
  final list = (res.data as List<dynamic>)
      .map((e) => Post.fromJson(Map<String, dynamic>.from(e as Map)))
      .toList();
  return list;
}
