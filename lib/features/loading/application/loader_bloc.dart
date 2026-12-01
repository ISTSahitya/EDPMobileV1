import 'package:bloc/bloc.dart';

part 'loader_event.dart';
part 'loader_state.dart';

class LoaderBloc extends Bloc<LoaderEvent, LoaderState> {
  LoaderBloc() : super(LoaderInitialState()) {
    on<LoaderGetLocalDataEvent>(
      (event, emit) {
        emit(LoaderSuccessState());
      },
    );
  }
}
