import '../models/movie.dart';

abstract class BookmarkState {}

class BookmarkInitial extends BookmarkState {}

class BookmarkLoaded extends BookmarkState {
  final List<Movie> movies;
  BookmarkLoaded(this.movies);
}
