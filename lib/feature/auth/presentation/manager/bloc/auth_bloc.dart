import 'package:bloc/bloc.dart';
import 'package:chatty/feature/auth/data/models/UserModels.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:meta/meta.dart';
import 'package:uuid/uuid.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  AuthBloc() : super(AuthInitial()) {
    on<AuthSignUpRequested>(_onSignUpRequested);
    on<AuthLoginRequested>(_onLoginRequested);
  }

  Future<void> _onSignUpRequested(
    AuthSignUpRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      final UserCredential userCredential = 
          await _auth.createUserWithEmailAndPassword(
        email: event.email,
        password: event.password,
      );

      UserModel userModel = UserModel(
        name: event.name,
        uid:const Uuid().v4(),
        phone: event.phone,
        email: event.email,
        profileImageUrl: event.image ?? '',
      );

      await _firestore
          .collection('users')
          .doc(userCredential.user!.uid)
          .set(userModel.toMap());

      emit(AuthSuccess(userModel));
    } catch (e) {
      emit(AuthFailure(e.toString()));
    }
  }

  Future<void> _onLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      final UserCredential userCredential = 
          await _auth.signInWithEmailAndPassword(
        email: event.email,
        password: event.password,
      );

      final doc = await _firestore
          .collection('users')
          .doc(userCredential.user!.uid)
          .get();

      final userModel = UserModel.fromMap(doc.data()!);

      emit(AuthSuccess(userModel));
    } catch (e) {
      emit(AuthFailure(e.toString()));
    }
  }
}