
part of '../bloc/prodi_bloc.dart';

@immutable
sealed class ProdiState {}

final class ProdiStateInitial extends ProdiState {}

final class ProdiStateLoadedList extends ProdiState {
  final List<Prodi> prodi;

  ProdiStateLoadedList(this.prodi);
}

final class ProdiStateLoaded extends ProdiState {
  final Prodi prodi;

  ProdiStateLoaded(this.prodi);
}

final class ProdiStateLoading extends ProdiState {}

final class ProdiStateError extends ProdiState {
  final String message;

  ProdiStateError(this.message);
}

final class ProdiStateSaved extends ProdiState {
  final String message;

  ProdiStateSaved(this.message);
}

final class ProdiStateDeleted extends ProdiState {
  final String message;

  ProdiStateDeleted(this.message);
}

final class ProdiStateUpdated extends ProdiState {
  final Prodi prodi;

  ProdiStateUpdated(this.prodi);
}
