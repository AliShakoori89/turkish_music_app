import 'package:equatable/equatable.dart';
import '../../../Data/album_model.dart';

enum AlbumStatus { initial, success, error, loading }

extension MusicStatusX on AlbumStatus {
  bool get isInitial => this == AlbumStatus.initial;
  bool get isSuccess => this == AlbumStatus.success;
  bool get isError => this == AlbumStatus.error;
  bool get isLoading => this == AlbumStatus.loading;
}

class AlbumState extends Equatable{

  const AlbumState({
    required this.status,
    required this.allAlbum,
    required this.singerAllAlbum,
    required this.albumLength,
    required this.albumAllSongs
  });

  static AlbumState initial() => AlbumState(
    status: AlbumStatus.initial,
    allAlbum: <AlbumDataModel>[],
    singerAllAlbum: <AlbumDataModel>[],
    albumAllSongs: <AlbumDataMusicModel>[],
    albumLength: 0
  );

  final AlbumStatus status;
  final List<AlbumDataModel> allAlbum;
  final List<AlbumDataModel> singerAllAlbum;
  final List<AlbumDataMusicModel> albumAllSongs;
  final int albumLength;

  @override
  // TODO: implement props
  List<Object?> get props => [status, allAlbum, singerAllAlbum, albumLength, albumAllSongs];

  AlbumState copyWith({
    AlbumStatus? status,
    List<AlbumDataModel>? allAlbum,
    List<AlbumDataModel>? singerAllAlbum,
    List<AlbumDataMusicModel>? albumAllSongs,
    int? albumLength
  }) {
    return AlbumState(
      status: status ?? this.status,
      allAlbum: allAlbum ?? this.allAlbum,
      singerAllAlbum: singerAllAlbum ?? this.singerAllAlbum,
      albumLength: albumLength ?? this.albumLength,
      albumAllSongs: albumAllSongs ?? this.albumAllSongs
    );
  }
}