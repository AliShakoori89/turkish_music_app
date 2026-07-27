import 'package:equatable/equatable.dart';
import 'package:turkish_music_app/Features/Home_Page/Data/new_album_model.dart';

enum NewAlbumStatus { initial, success, error, loading }

extension MusicStatusX on NewAlbumStatus {
  bool get isInitial => this == NewAlbumStatus.initial;
  bool get isSuccess => this == NewAlbumStatus.success;
  bool get isError => this == NewAlbumStatus.error;
  bool get isLoading => this == NewAlbumStatus.loading;
}

class NewAlbumState extends Equatable{

  const NewAlbumState({
    required this.status,
    required this.newAlbum,
  });

  static NewAlbumState initial() => NewAlbumState(
    status: NewAlbumStatus.initial,
    newAlbum: <NewAlbumDataModel> [],
  );

  final NewAlbumStatus status;
  final List<NewAlbumDataModel> newAlbum;

  @override
  // TODO: implement props
  List<Object?> get props => [status, newAlbum];

  NewAlbumState copyWith({
    NewAlbumStatus? status,
    List<NewAlbumDataModel>? newAlbum,
  }) {
    return NewAlbumState(
      status: status ?? this.status,
      newAlbum: newAlbum ?? this.newAlbum,
    );
  }
}