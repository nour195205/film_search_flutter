import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/movie.dart';
import '../cubits/bookmark_cubit.dart';
import '../cubits/bookmark_state.dart';
import 'movie_details_screen.dart';

class BookmarkScreen extends StatelessWidget {
  const BookmarkScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("My Bookmarks")),
      body: BlocBuilder<BookmarkCubit, BookmarkState>(
        builder: (context, state) {
          if (state is BookmarkLoaded) {
            final movies = state.movies;

            if (movies.isEmpty) {
              return const Center(child: Text("No bookmarks yet"));
            }

            return ListView.builder(
              itemCount: movies.length,
              itemBuilder: (context, index) {
                final Movie movie = movies[index];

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
                            placeholder: (c, url) => const SizedBox(
                              width: 60,
                              height: 90,
                              child: Center(child: CircularProgressIndicator()),
                            ),
                            errorWidget: (c, url, err) => const SizedBox(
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
                      const Icon(Icons.star, color: Colors.amber, size: 16),
                      const SizedBox(width: 6),
                      Text(movie.voteAverage.toStringAsFixed(1)),
                    ],
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.bookmark, color: Colors.red),
                    onPressed: () {
                      context.read<BookmarkCubit>().removeBookmark(movie.id);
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
            );
          }

          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }
}
