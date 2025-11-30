import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import 'package:turkish_music_app/Features/All_Singer_Page/Presentation/Component/alphabet_widget.dart';
import 'package:turkish_music_app/Features/All_Singer_Page/Presentation/Component/custom_divider.dart';
import 'package:turkish_music_app/Features/All_Singer_Page/Presentation/Component/singer_name_widget.dart';
import '../../Singer_Page/Data/singer_model.dart';
import '../../Singer_Page/Presentation/singer_page.dart';
import 'Component/singers_image_widget.dart';

class AllSingerPage extends StatefulWidget {

  static String routeName = "AllSingerPage";

  @override
  State<AllSingerPage> createState() => _AllSingerPageState();
}

class _AllSingerPageState extends State<AllSingerPage>{

  final ItemScrollController _itemScrollController = ItemScrollController();
  final ItemPositionsListener _itemPositionsListener = ItemPositionsListener.create();

  @override
  void initState() {

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final Map<String, dynamic> data = GoRouterState.of(context).extra as Map<String, dynamic>;
      List<String> allSingerName = data['allSingerName'] as List<String>;
      allSingerName.sort((a, b) => a.toUpperCase().compareTo(b.toUpperCase()));
    });
    // TODO: implement initState
    super.initState();
  }

  @override
  Widget build(BuildContext context) {

    final Map<String, dynamic> data = GoRouterState.of(context).extra as Map<String, dynamic>;
    List<SingerDataModel> allSinger = data['allSinger'] as List<SingerDataModel>;


    return Scaffold(
      appBar: AppBar(
        title: const Text('All Singer'),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          Container(
            margin: const EdgeInsets.all(20),
            child: ScrollablePositionedList.builder(
                itemScrollController: _itemScrollController,
                itemPositionsListener: _itemPositionsListener,
                itemCount: allSinger.length,
                minCacheExtent: 2000,
                itemBuilder: (context, index) => GestureDetector(
                  onTap: (){
                    context.push("/"+SingerPage.routeName, // The path defined in GoRouter
                        extra: allSinger[index]);
                  },
                  child: Padding(
                    padding: EdgeInsets.only(
                      top: 15,
                      bottom: 15
                    ),
                    child: Container(
                      width: double.infinity,
                      height: MediaQuery.of(context).size.width / 7.5,
                      color: Colors.black,
                      child: Column(
                        children: [
                          Expanded(
                            flex: 10,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                SingersImageWidget(
                                  imgFileSource: allSinger[index].imageSource,
                                ),
                                SizedBox(
                                  width: 15,
                                ),
                                SingerNameWidget(singerName: allSinger[index].name),
                              ],
                            ),
                          ),
                          Expanded(
                            flex: 1,
                            child: CustomDivider()
                          )
                        ],
                      ),
                    ),
                  ),
                )),
          ),
          AlphabetWidget(itemScrollController: _itemScrollController,)
        ],
      ),
    );
  }
}