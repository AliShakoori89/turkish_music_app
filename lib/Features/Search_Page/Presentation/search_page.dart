import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:turkish_music_app/Core/Utils/widgets/dynamic_background.dart';
import '../../Song_Page/Presentation/Bloc/song_bloc/bloc.dart';
import '../../Song_Page/Presentation/Bloc/song_bloc/event.dart';
import '../../Singer_Page/Presentation/Bloc/album_bloc/bloc.dart';
import '../../Singer_Page/Presentation/Bloc/album_bloc/event.dart';
import 'Component/debouncer.dart';
import 'Component/find_album_box.dart';
import 'Component/find_songs_box.dart';

class SearchPage extends StatefulWidget {
  static const routeName = "SearchPage";

  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> with AutomaticKeepAliveClientMixin, SingleTickerProviderStateMixin {
  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();
  final Debouncer _debouncer = Debouncer(milliseconds: 600);
  late TabController _tabController;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    _tabController.dispose();
    _debouncer.reset();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    if (query.trim().length > 1) {
      _debouncer.run(() {
        context.read<SongBloc>().add(FetchAllSongsEvent(char: query));
        context.read<AlbumBloc>().add(GetAllAlbumEvent(char: query));
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    Orientation orientation = MediaQuery.of(context).orientation;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: Colors.transparent,
      body: DynamicBackground(
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Row(
                  children: [
                    const Text(
                      "Search",
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 1,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.05),
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.filter_list_rounded, color: Colors.white70),
                        onPressed: () {},
                      ),
                    )
                  ],
                ),
              ),

              // Search Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
                      ),
                      child: TextField(
                        controller: _searchController,
                        focusNode: _searchFocus,
                        onChanged: _onSearchChanged,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: "Artists, songs, or albums",
                          hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.4)),
                          prefixIcon: const Icon(Icons.search_rounded, color: Color(0xffb188ef)),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear_rounded, color: Colors.white54),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() {});
                                  },
                                )
                              : null,
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(vertical: 15),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Custom TabBar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  height: 45,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: TabBar(
                    controller: _tabController,
                    indicator: BoxDecoration(
                      borderRadius: BorderRadius.circular(15),
                      color: const Color(0xffb188ef).withValues(alpha: 0.2),
                    ),
                    labelColor: const Color(0xffb188ef),
                    unselectedLabelColor: Colors.white54,
                    tabs: const [
                      Tab(text: "Songs"),
                      Tab(text: "Albums"),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 10),

              // TabView
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: const [
                    FindSongsBox(),
                    FindAlbumBox(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
