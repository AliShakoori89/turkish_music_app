import 'dart:async';

import '../../../data/data_base/data_base.dart';
import '../../Play_Song_Page/Data/save_song_model.dart';
import '../../Singer_Page/Data/album_model.dart';

class RecentlyPlaySongRepository {
  static final RecentlyPlaySongRepository _instance = RecentlyPlaySongRepository._internal();
  factory RecentlyPlaySongRepository() => _instance;
  RecentlyPlaySongRepository._internal();

  final DatabaseHelper helper = DatabaseHelper.instance;

  final StreamController<void> _updateController = StreamController<void>.broadcast();
  Stream<void> get updateStream => _updateController.stream;

  Future<List<AlbumDataMusicModel>> getAllSongsRepo() async {
    var recentlyPlayedSong = await helper.getAllRecentlyPlayedSong();

    return recentlyPlayedSong.map((item) {
      return AlbumDataMusicModel(
        id: item.id,
        name: item.songName,
        singerName: item.singerName,
        minute: item.audioFileMin,
        second: item.audioFileSec,
        albumId: item.audioFileAlbumId,
        album: '',
        fileSource: item.audioFilePath,
        imageSource: item.imageFilePath,
        categories: [],
        translation: item.translation,
      );
    }).toList();
  }

  Future<void> saveRecentlyPlayedSong(SaveSongModel song) async {
    if (song.singerName != null && song.audioFilePath != null) {
      await helper.saveRecentlyPlayedSong(song);
      _updateController.add(null);
    }
  }

  void dispose() {
    _updateController.close();
  }
}