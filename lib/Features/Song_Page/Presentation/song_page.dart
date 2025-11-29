import 'package:flutter/material.dart';
import '../../../Core/Utils/widgets/custom_page_with_cards.dart';
import '../../Recently_Played_List_Page/Presentation/recently_played_list.dart';

class SongPage extends StatelessWidget {

  static String routeName = "/musicPage";

  List customIcon = [
    Icons.playlist_play_outlined,
    Icons.download,
  ];
  List title = [
    "Playlist",
    "Downloads",
  ];

  SongPage({super.key});

  @override
  Widget build(BuildContext context) {

    Orientation orientation = MediaQuery.of(context).orientation;
    var width = double.infinity;

    return Scaffold(
        body: SafeArea(
          child: Container(
            height: double.infinity,
            margin: EdgeInsets.only(
              right: MediaQuery.of(context).size.width * 0.033,
              left: MediaQuery.of(context).size.width * 0.033,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                    flex: orientation == Orientation.portrait
                        ? width < 400 ? 3 : 4
                        : 5,
                    child: CustomPageWithCards(
                        title: title,
                        customIcon: customIcon,
                        rowNumber: title.length,
                        customColor: Colors.white)),
                SizedBox(
                  height: 20,
                ),
                Expanded(
                  flex: 1,
                  child: Align(
                      alignment: Alignment.topLeft,
                      child: Text("Recently Playlist",
                        style: TextStyle(
                            color: Colors.grey
                        ),
                      )
                  ),
                ),
                Expanded(
                  flex: 8,
                  child: RecentlyPlaylist(),
                ),
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.09 + 50,
                )
              ],
            )
          )
        )
      );
  }
}