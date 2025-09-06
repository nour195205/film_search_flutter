import 'package:flutter_bloc/flutter_bloc.dart';
import '../services/api_service.dart';
import '../models/movie.dart';
import 'search_state.dart';

class SearchCubit extends Cubit<SearchState> {
  final ApiService apiService;
  SearchCubit(this.apiService) : super(SearchInitial());

  void searchMovies(String query) async {
    if (query.isEmpty) return;
    emit(SearchLoading());
    try {
      final List<Movie> results = await apiService.searchMovies(query);
      emit(SearchSuccess(results));
    } catch (e) {
      emit(SearchError("Something went wrong: $e"));
    }
  }
}
