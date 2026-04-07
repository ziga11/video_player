import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:free_video_player/shared/domain/playlist.dart';

class DB {
  static Database? _db;

  Future<void> initDB() async {
    String path = join(await getDatabasesPath(), 'user-db.db');
    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (Database db, int version) async {
        await db.execute("""CREATE TABLE IF NOT EXISTS playlist(
           id INTEGER PRIMARY KEY,
           title TEXT NOT NULL, 
           date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
           thumbnail_url TEXT,
           length INTEGER DEFAULT 0
        )""");

        await db.execute("""CREATE TABLE IF NOT EXISTS playlist_video(
           id INTEGER PRIMARY KEY,
           position INTEGER,
           playlist_id INTEGER NOT NULL REFERENCES playlist(id),
           video_id INTEGER NOT NULL REFERENCES video(id)
        )""");

        await db.execute("""CREATE TABLE IF NOT EXISTS video(
          id INTEGER PRIMARY KEY,
          video_id TEXT NOT NULL,
          title TEXT NOT NULL,
          author TEXT,
          thumbnail_url TEXT NOT NULL,
          channel_id TEXT NOT NULL,
          date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
          downloaded INTEGER NOT NULL
          )""");
      },
    );
  }

  /* Future<Playlist> createPlaylist(String title) async {
    const String query = "INSERT INTO playlist(title) VALUES (?)";
    int id = await _db!.insert(query, {"title": title});

    return Playlist(id: id, ent title: title, date: DateTime.now());
  } */

  Future<void> addVideoToPlaylist(int playlistId, int videoId) async {
    const String query =
        "INSERT INTO playlist_video(playlist_id, video_id) VALUES (?, ?)";
    await _db!.rawInsert(query, [playlistId, videoId]);
  }

  Future<void> removeVideoFromPlaylist(int playlistId, int videoId) async {
    const String query =
        "DELETE FROM playlist_video WHERE playlist_id = ? AND video_id = ?";
    await _db!.rawDelete(query, [playlistId, videoId]);
  }

  Future<List<Playlist>> fetchPlaylists() async {
    const String query =
        "SELECT id, title, date, thumbnail_url, length FROM playlist";
    var playlistsQuery = await _db!.rawQuery(query);

    final list = playlistsQuery.map((p) => Playlist.fromMap(p)).toList();
    return list;
  }

  Future<void> playlistVideos() async {}
}
