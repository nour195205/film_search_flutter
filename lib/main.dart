import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'cubits/search_cubit.dart';
import 'cubits/bookmark_cubit.dart';
import 'services/api_service.dart';
import 'screens/search_screen.dart';
import 'screens/bookmark_screen.dart';
import 'models/movie.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(MovieAdapter());
  final box = await Hive.openBox<Movie>('bookmarks');

  runApp(MyApp(box: box));
}

class MyApp extends StatelessWidget {
  final Box<Movie> box;
  const MyApp({super.key, required this.box});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => SearchCubit(ApiService())),
        BlocProvider(create: (_) => BookmarkCubit(box)),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        home: const NavigationWrapper(),
      ),
    );
  }
}

class NavigationWrapper extends StatefulWidget {
  const NavigationWrapper({super.key});

  @override
  State<NavigationWrapper> createState() => _NavigationWrapperState();
}

class _NavigationWrapperState extends State<NavigationWrapper> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [SearchScreen(), BookmarkScreen()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.search), label: "Search"),
          BottomNavigationBarItem(
            icon: Icon(Icons.bookmark),
            label: "Bookmarks",
          ),
        ],
      ),
    );
  }
}
