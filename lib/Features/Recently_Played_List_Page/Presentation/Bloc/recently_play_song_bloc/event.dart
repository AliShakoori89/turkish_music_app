import '../../../../Play_Song_Page/Data/save_song_model.dart';

abstract class RecentlyPlaySongEvent {
  List<Object> get props => [];
}

class GetAllPlayedSongsEvent extends RecentlyPlaySongEvent{}

class SavePlayedSongIDToRecentlyPlayedEvent extends RecentlyPlaySongEvent{
  final SaveSongModel recentlyPlayedSongIdModel;

  SavePlayedSongIDToRecentlyPlayedEvent({required this.recentlyPlayedSongIdModel});

  @override
  List<Object> get props => [recentlyPlayedSongIdModel];
}


