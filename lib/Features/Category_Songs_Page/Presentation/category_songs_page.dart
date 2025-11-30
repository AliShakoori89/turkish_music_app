import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:turkish_music_app/Features/Category_Songs_Page/Presentation/Component/category_image_widget.dart';
import 'package:turkish_music_app/Features/Category_Songs_Page/Presentation/Component/category_songs.dart';
import '../../../Core/Utils/widgets/custom_indicator.dart';
import '../../../Core/Utils/widgets/song_card.dart';
import '../../Play_Song_Page/Data/song_model.dart';
import '../../Play_Song_Page/play_song_page.dart';
import '../../Singer_Page/Data/album_model.dart';
import '../Data/category_model.dart';
import 'Bloc/category_item_bloc/bloc.dart';
import 'Bloc/category_item_bloc/event.dart';
import 'Bloc/category_item_bloc/state.dart';

class CategorySongPage extends StatefulWidget {

  static String routeName = "CategorySongPage";

  final String imageSource;
  final String categoryName;
  final int categoryID;

  const CategorySongPage({super.key,
    required this.imageSource,
    required this.categoryName,
    required this.categoryID});

  @override
  State<CategorySongPage> createState() => _CategorySongPageState();
}

class _CategorySongPageState extends State<CategorySongPage> {

  @override
  void initState() {
    BlocProvider.of<CategoryItemBloc>(context).add(ResetCategorySongsEvent());
    BlocProvider.of<CategoryItemBloc>(context).add(GetCategorySongsByIDEvent(categoryID: widget.categoryID));
    super.initState();
  }

  @override
  Widget build(BuildContext context) {

    var height = MediaQuery.of(context).size.height;
    Orientation orientation = MediaQuery.of(context).orientation;

    return Scaffold(
      appBar: orientation != Orientation.portrait
          ? AppBar(
        centerTitle: true,
        title: Text(widget.categoryName,
        style: TextStyle(
          color: Colors.white
        ),),
      )
          : null,
      body: SafeArea(
        child: Container(
          margin: EdgeInsets.only(
              top: 15,
              left: 15,
              right: 15
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: Column(
              children: [
                orientation == Orientation.portrait
                    ? CategoryImageWidget(imageSource: widget.imageSource)
                    : Container(),
                SizedBox(
                  height: 10,
                ),
                BlocBuilder<CategoryItemBloc, CategoryItemState>(
                  builder: (context, state) {

                    List<CategoryMusicsModel>? categoryAllSongs = state.category.musics;

                    if(state.status.isLoading){
                      return Padding(
                          padding: EdgeInsets.only(
                            top: height / 5
                          ),
                          child: Align(
                              alignment: Alignment.bottomCenter,
                              child: CustomIndicator()));
                    }else if(state.status.isSuccess && categoryAllSongs != null){

                      return CategorySongs(categoryAllSongs: categoryAllSongs, state: state, categoryID: widget.categoryID);
                    }else if(state.status.isError){
                      return Center();
                    }
                    return Center();
                  })
              ],
            ),
          ),
        ),
      )
    );
  }
}
