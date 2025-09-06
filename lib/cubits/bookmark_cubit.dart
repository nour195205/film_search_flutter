import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import '../models/movie.dart';
import 'bookmark_state.dart';

class BookmarkCubit extends Cubit<BookmarkState> {
  final Box<Movie> box;

  BookmarkCubit(this.box) : super(BookmarkInitial()) {
    loadBookmarks();
  }

  void loadBookmarks() {
    final movies = box.values.toList();
    emit(BookmarkLoaded(movies));
  }

  void addBookmark(Movie movie) {
    box.put(movie.id, movie);
    loadBookmarks();
  }

  void removeBookmark(int id) {
    box.delete(id);
    loadBookmarks();
  }

  bool isBookmarked(int id) {
    return box.containsKey(id);
  }
}
