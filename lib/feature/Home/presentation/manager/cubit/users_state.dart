part of 'users_cubit.dart';

@immutable
sealed class UsersState {}

final class UsersInitial extends UsersState {}

class UsersLoading extends UsersState {}

class UsersLoaded extends UsersState {
  final List<UserModel> users;
  final String? searchQuery;
  final List<UserModel> allUsers;

   UsersLoaded({
    required this.users,
    this.searchQuery,
    List<UserModel>? allUsers,
  }) : allUsers = allUsers ?? users;


}

class UsersError extends UsersState {
  final String message;

   UsersError({required this.message});
}