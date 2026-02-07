import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:chatty/feature/auth/data/models/UserModels.dart';
import 'package:chatty/feature/auth/presentation/View/widget/firebaseStorage.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

part 'users_state.dart';

class UsersCubit extends Cubit<UsersState> {
  final FirestoreService _firestoreService;
  StreamSubscription? _usersSubscription;
  StreamSubscription? _userStatusSubscription;

  UsersCubit({required FirestoreService firestoreService})
      : _firestoreService = firestoreService,
        super(UsersInitial());

  // Get current user ID
  String get currentUserId => FirebaseAuth.instance.currentUser?.uid ?? '';

  // Get all users except current user
  void getAllUsers() {
    emit(UsersLoading());
    
    try {
      _usersSubscription?.cancel();
      
      _usersSubscription = _firestoreService.getAllUsersStream().listen(
        (users) {
          final filteredUsers = users
              .where((user) => user.uid != currentUserId)
              .toList();
          emit(UsersLoaded(users: filteredUsers));
        },
        onError: (error) {
          emit(UsersError(message: error.toString()));
        },
      );
    } catch (e) {
      emit(UsersError(message: e.toString()));
    }
  }

  // Search users by name or email
  void searchUsers(String query) {
    final currentState = state;
    if (currentState is UsersLoaded) {
      if (query.isEmpty) {
        emit(UsersLoaded(users: currentState.allUsers));
      } else {
        final filteredUsers = currentState.allUsers
            .where((user) =>
                (user.name ?? '').toLowerCase().contains(query.toLowerCase()) ||
                (user.email ?? '').toLowerCase().contains(query.toLowerCase()))
            .toList();
        emit(UsersLoaded(
          users: filteredUsers,
          searchQuery: query,
          allUsers: currentState.allUsers,
        ));
      }
    }
  }

  // Update current user's online status
  void updateUserStatus(bool isOnline) {
    if (currentUserId.isNotEmpty) {
      _firestoreService.updateUserStatus(
        userId: currentUserId,
        isOnline: isOnline,
        lastSeen: DateTime.now(),
      );
    }
  }

  // Listen to specific user's online status
  void listenToUserStatus(String userId) {
    _userStatusSubscription?.cancel();
    _userStatusSubscription = _firestoreService
        .getUserStream(userId)
        .listen((user) {
      if (user != null) {
        // Update the user in the list
        final currentState = state;
        if (currentState is UsersLoaded) {
          final updatedUsers = currentState.users.map((u) {
            return u.uid == userId ? user : u;
          }).toList();
          
          final updatedAllUsers = currentState.allUsers.map((u) {
            return u.uid == userId ? user : u;
          }).toList();
          
          emit(UsersLoaded(
            users: updatedUsers,
            searchQuery: currentState.searchQuery,
            allUsers: updatedAllUsers,
          ));
        }
      }
    });
  }

  @override
  Future<void> close() {
    _usersSubscription?.cancel();
    _userStatusSubscription?.cancel();
    // Set offline when closing
    updateUserStatus(false);
    return super.close();
  }
}