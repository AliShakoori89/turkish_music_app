import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../Features/All_Singer_Page/Presentation/all_singer_page.dart';
import '../../../Features/New_Song_Page/Presentation/all_new_song_page.dart';
import '../../../Features/Play_Song_Page/Data/song_model.dart';
import '../../../Features/Singer_Page/Data/singer_model.dart';

class TitleText extends StatelessWidget {

  final String title;
  final bool haveSeeAll;
  List<SingerDataModel>? allSinger;
  List<SongDataModel>? newSongs;
  List<String>? allSingerName;

  TitleText({super.key, required this.title, required this.haveSeeAll,
    this.allSinger, this.allSingerName, this.newSongs});

  @override
  Widget build(BuildContext context) {

    Orientation orientation = MediaQuery.of(context).orientation;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title,
            style: const TextStyle(
                fontFamily: 'Salsa'
            )),
        haveSeeAll == true
            ? InkWell(
          onTap: (){

            if(title == "Singer"){

              context.push("/"+AllSingerPage.routeName, extra: {
                'allSinger': allSinger,
                'allSingerName': allSingerName,
              },);

            }else if(title == "New Songs"){

              context.push("/"+AllNewSongsPage.routeName);
            }
          },
          child: Padding(
            padding: orientation != Orientation.portrait
                ? const EdgeInsets.only(right: 50)
                : EdgeInsets.all(0),
            child: const Text(
                "see all >>",
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey
            )),
          ),
            )
            : const Text("")
      ],
    );
  }
}
