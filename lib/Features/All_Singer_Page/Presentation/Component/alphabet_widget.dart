import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import '../../../Singer_Page/Data/singer_model.dart';

class AlphabetWidget extends StatefulWidget {
  const AlphabetWidget({super.key, required this.itemScrollController});

  final ItemScrollController itemScrollController;

  @override
  State<AlphabetWidget> createState() => _AlphabetWidgetState();
}

class _AlphabetWidgetState extends State<AlphabetWidget> {

  final alphabets = List.generate(26, (index) => String.fromCharCode(index + 65));
  int searchIndex = 0;
  String selectedAlphabet = '';

  void setSearchIndex(String searchLetter) {
    setState(() {
      final Map<String, dynamic> data = GoRouterState.of(context).extra as Map<String, dynamic>;
      List<SingerDataModel> allSinger = data['allSinger'] as List<SingerDataModel>;
      searchIndex = allSinger.indexWhere((element) => element.name[0] == searchLetter);
      if (searchIndex > 0) widget.itemScrollController.jumpTo(index: searchIndex);
      selectedAlphabet = searchLetter;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: alphabets
              .map((alphabet) => InkWell(
            onTap: () {
              setSearchIndex(alphabet);
            },
            child: Text(
              alphabet,
              style: TextStyle(
                fontSize: selectedAlphabet  == alphabet ? 30 : 20,
                color: selectedAlphabet  == alphabet ? Colors.purple : Colors.white,),
            ),
          ))
              .toList(),
        ),
      ),
    )
    ;
  }
}
