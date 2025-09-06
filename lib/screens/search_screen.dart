import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';

import '../models/movie.dart';
import '../cubits/bookmark_cubit.dart';
import '../cubits/bookmark_state.dart';
import 'movie_details_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({Key? key}) : super(key: key);

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  List<Movie> _movies = [];
  bool _loading = false;

  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: "https://api.themoviedb.org/3",
      headers: {
        "Authorization":
            "Bearer eyJhbGciOiJIUzI1NiJ9.eyJhdWQiOiIwMzNmNDFjNzZlOGRhYzRjZjRjNDZlMTUxNDI5YWQ4ZSIsIm5iZiI6MTc1NzE1ODg1Ny40Miwic3ViIjoiNjhiYzFkYzkxNThlNTY2OTJhOWJiY2ZlIiwic2NvcGVzIjpbImFwaV9yZWFkIl0sInZlcnNpb24iOjF9.BarO6OutwlhuLE6zgUCHLuZjfJiLzoiUe0BGx91zTWg",
      },
    ),
  );

  Future<void> _searchMovies(String query) async {
    if (query.isEmpty) return;

    setState(() => _loading = true);

    try {
      final response = await _dio.get(
        "/search/movie",
        queryParameters: {"query": query},
      );

      final results = response.data['results'] as List;

      setState(() {
        _movies = results.map((json) => Movie.fromJson(json)).toList();
      });
    } catch (e) {
      debugPrint("Error fetching movies: $e");
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Movie Search")),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _controller,
              onSubmitted: _searchMovies,
              decoration: InputDecoration(
                hintText: "Search movies...",
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: () => _searchMovies(_controller.text),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _movies.isEmpty
                ? const Center(child: Text("No movies found"))
                : ListView.builder(
                    itemCount: _movies.length,
                    itemBuilder: (context, index) {
                      final movie = _movies[index];

                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: movie.posterPath.isNotEmpty
                              ? CachedNetworkImage(
                                  imageUrl:
                                      "https://image.tmdb.org/t/p/w200${movie.posterPath}",
                                  width: 60,
                                  height: 90,
                                  fit: BoxFit.cover,
                                  placeholder: (context, url) => const SizedBox(
                                    width: 60,
                                    height: 90,
                                    child: Center(
                                      child: CircularProgressIndicator(),
                                    ),
                                  ),
                                  errorWidget: (context, url, error) =>
                                      const SizedBox(
                                        width: 60,
                                        height: 90,
                                        child: Icon(Icons.broken_image),
                                      ),
                                )
                              : const SizedBox(
                                  width: 60,
                                  height: 90,
                                  child: Icon(Icons.movie, size: 36),
                                ),
                        ),
                        title: Text(
                          movie.title,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Row(
                          children: [
                            const Icon(
                              Icons.star,
                              color: Colors.amber,
                              size: 16,
                            ),
                            const SizedBox(width: 6),
                            Text(movie.voteAverage.toStringAsFixed(1)),
                          ],
                        ),
                        trailing: BlocBuilder<BookmarkCubit, BookmarkState>(
                          builder: (context, state) {
                            final bookmarkCubit = context.read<BookmarkCubit>();
                            final isSaved = bookmarkCubit.isBookmarked(
                              movie.id,
                            );

                            return IconButton(
                              icon: Icon(
                                isSaved
                                    ? Icons.bookmark
                                    : Icons.bookmark_border,
                                color: isSaved ? Colors.red : null,
                              ),
                              onPressed: () {
                                if (isSaved) {
                                  bookmarkCubit.removeBookmark(movie.id);
                                } else {
                                  bookmarkCubit.addBookmark(movie);
                                }
                              },
                            );
                          },
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => MovieDetailsScreen(movie: movie),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
