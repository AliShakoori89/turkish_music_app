import 'package:flutter/material.dart';
import 'package:vertical_nav_bar/vertical_nav_bar.dart';

class CustomVerticalNavBar extends StatefulWidget {

  final int currentRoute;
  final Function(int) onItemSelected;

  CustomVerticalNavBar({super.key,required this.currentRoute, required this.onItemSelected});

  @override
  State<CustomVerticalNavBar> createState() => _CustomVerticalNavBarState();
}

class _CustomVerticalNavBarState extends State<CustomVerticalNavBar> {
  @override
  Widget build(BuildContext context) {

    Orientation orientation = MediaQuery.of(context).orientation;

    return Positioned(
      bottom: 100,
      right: 0,
      child: VerticalNavBar(
        selectedIndex: widget.currentRoute,
        height: orientation == Orientation.portrait
            ? MediaQuery.of(context).size.height * 0.3
            : MediaQuery.of(context).size.height * 0.5,
        width: orientation == Orientation.portrait
            ? MediaQuery.of(context).size.width * 0.12
            : MediaQuery.of(context).size.width * 0.04,
        backgroundColor: Colors.purple.withValues(alpha: 0.3),
        borderRadius: 15,
        onItemSelected: (value) {
          setState(() {
            widget.onItemSelected(value);
          });
        },
        items: const [
          VerticalNavBarItem(title: Icons.home),
          VerticalNavBarItem(title: Icons.person),
          VerticalNavBarItem(title: Icons.music_note),
          VerticalNavBarItem(title: Icons.search),
        ],
      ),
    );
  }
}
