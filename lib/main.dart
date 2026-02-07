import 'package:chatty/core/utils/Routers.dart';
import 'package:chatty/feature/Home/presentation/manager/cubit/users_cubit.dart';
import 'package:chatty/feature/auth/presentation/View/widget/firebaseStorage.dart';
import 'package:chatty/feature/auth/presentation/manager/bloc/auth_bloc.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform, // ← أضف السطر ده
    );
  } catch (e) {
    print("Firebase initialization error: $e");
    return;
  }

  runApp(const Chatty());
}

class Chatty extends StatelessWidget {
  const Chatty({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => AuthBloc()),
        BlocProvider(create: (context) => UsersCubit(firestoreService: FirestoreService())),
      ],
      child: MaterialApp.router(
        routerConfig: Routers.routers,
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
