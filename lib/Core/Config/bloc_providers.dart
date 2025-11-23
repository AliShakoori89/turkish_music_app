import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Core/Utils/helpers/audio_handler.dart';


// import blocs & repositories (همان‌هایی که در main فعلی استفاده کرده بودی)
import '../../Features/Profile_Page/Presentation/Bloc/user_bloc/register_user_bloc/bloc.dart';
import '../../Features/Profile_Page/Presentation/Bloc/user_bloc/login_user_bloc/bloc.dart';
import '../../Features/Profile_Page/Presentation/Bloc/user_bloc/register_user_exist_bloc/reg_user_bloc.dart';
import '../../Features/Profile_Page/Presentation/Bloc/user_bloc/login_user_exist_bloc/login_user_bloc.dart';
import '../../Features/Profile_Page/Presentation/Bloc/user_bloc/fetch_user_bloc/bloc.dart';
import '../../Features/Song_Page/Presentation/Bloc/song_bloc/bloc.dart';
import '../../Features/New_Song_Page/Presentation/Bloc/new_song_bloc/bloc.dart';
import '../../Features/Singer_Page/Presentation/Bloc/album_bloc/bloc.dart';
import '../../Features/Singer_Page/Presentation/Bloc/singer_bloc/bloc.dart';
import '../../Features/Main_Page/Presentation/Bloc/internet_conection_bloc/bloc.dart';
import '../../Features/Play_Song_Page/Presentation/Bloc/playing_song_bloc/bloc.dart';
import '../../Features/Play_Song_Page/Presentation/Bloc/song_control_bloc/audio_control_bloc.dart';
import '../../Features/Category_Songs_Page/Presentation/Bloc/category_bloc/bloc.dart';
import '../../Features/Playlist_Page/Presentation/Bloc/play_list_bloc/bloc.dart';
import '../../Features/Download_Page/Presentation/Bloc/download_bloc/bloc.dart';
import '../../Features/Recently_Played_List_Page/Presentation/Bloc/recently_play_song_bloc/bloc.dart';
import '../../Features/Play_Song_Page/Presentation/Bloc/play_button_state_bloc/bloc.dart';
import '../../Features/Category_Songs_Page/Presentation/Bloc/category_item_bloc/bloc.dart';
import '../../Features/Category_Songs_Page/Presentation/Bloc/category_songs_for_mini_player_bloc/bloc.dart';


// repositories
import '../../Features/Authentication_Page/Domain/user_repository.dart';
import '../../Features/Song_Page/Domain/song_repository.dart';
import '../../Features/New_Song_Page/Domain/new_song_repository.dart';
import '../../Features/Singer_Page/Domain/album_repository.dart';
import '../../Features/Singer_Page/Domain/singer_repository.dart';
import '../../Features/Main_Page/Domain/internet_repository.dart';
import '../../Features/Play_Song_Page/Domain/play_song_repository.dart';
import '../../Features/Playlist_Page/Domain/play_list_repository.dart';
import '../../Features/Download_Page/Domain/download_repository.dart';
import '../../Features/Recently_Played_List_Page/Domain/recently_play_song_repository.dart';
import '../../Features/Play_Song_Page/Domain/play_button_state_repository.dart';
import '../../Features/Category_Songs_Page/Domain/category_repository.dart';
import '../../Features/Category_Songs_Page/Domain/category_item_repository.dart';


class AppBlocProviders {

  final MyAudioHandler audioHandler;

  AppBlocProviders(this.audioHandler);

  static List<BlocProvider> providers({required MyAudioHandler audioHandler}) {
    return [
      BlocProvider(create: (_) => RegisterUserBloc(UserRepository())),
      BlocProvider(create: (_) => LoginUserBloc(UserRepository())),
      BlocProvider(create: (_) => RegUserExistBloc(UserRepository())),
      BlocProvider(create: (_) => LoginUserExistBloc(UserRepository())),
      BlocProvider(create: (_) => FetchUserBloc(UserRepository())),
      BlocProvider(create: (_) => SongBloc(SongRepository())),
      BlocProvider(create: (_) => NewSongBloc(NewSongRepository())),
      BlocProvider(create: (_) => AlbumBloc(AlbumRepository())),
      BlocProvider(create: (_) => SingerBloc(SingerRepository())),
      BlocProvider(create: (_) => InternetConnectionBloc(InternetConnectionRepository())),
      BlocProvider(create: (_) => PlayingSongBloc(IsPlayingMusicRepository())),
      BlocProvider(create: (_) => AudioControlBloc(audioHandler: audioHandler)),
      BlocProvider(create: (_) => CategoryBloc(CategoryRepository())),
      BlocProvider(create: (_) => PlaylistBloc(PlayListRepository())),
      BlocProvider(create: (_) => DownloadBloc(DownloadRepository())),
      BlocProvider(create: (_) => RecentlyPlaySongBloc(RecentlyPlaySongRepository())),
      BlocProvider(create: (_) => PlayButtonStateBloc(PlayButtonStateRepository())),
      BlocProvider(create: (_) => CategoryItemBloc(CategoryItemRepository())),
      BlocProvider(create: (_) => CategorySongForMiniPlayerBloc(CategoryItemRepository())),
    ];
  }
}