import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/widgets/cache_helper.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(AuthInitial());

  final TextEditingController nameSignUpController = TextEditingController();
  final TextEditingController emailSignUpController = TextEditingController();
  final TextEditingController passwordSignUpController = TextEditingController();
  final TextEditingController confirmPasswordSignUpController =
  TextEditingController();

  final TextEditingController emailSignInController = TextEditingController();
  final TextEditingController passwordSignInController = TextEditingController();

  Future<void> signUp() async {
    final name = nameSignUpController.text.trim();
    final email = emailSignUpController.text.trim();
    final password = passwordSignUpController.text;
    final confirmPassword = confirmPasswordSignUpController.text;

    if (name.isEmpty) {
      emit(SignUpFailure('Please enter your full name.'));
      return;
    }
    if (email.isEmpty) {
      emit(SignUpFailure('Please enter your email address.'));
      return;
    }
    if (password.length < 6) {
      emit(SignUpFailure('Password must be at least 6 characters.'));
      return;
    }
    if (password != confirmPassword) {
      emit(SignUpFailure('Passwords do not match.'));
      return;
    }

    emit(SignUpLoading());
    try {
      final data = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = data.user;
      if (user == null) {
        emit(SignUpFailure("Unable to create an account"));
        return;
      }

      await user.updateDisplayName(name);

      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'name': name,
        'email': email,
        'goalCalories': 2000,
        'goalProteinG': 100,
        'goalCarbsG': 250,
        'goalFatG': 65,
        'dietaryPreference': 'Balanced',
        'remindersEnabled': true,
        'units': 'Metric',
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      emit(SignUpSuccess());
    } on FirebaseAuthException catch (e) {
      if (e.code == 'weak-password') {
        emit(SignUpFailure('The password provided is too weak.'));
      } else if (e.code == 'email-already-in-use') {
        emit(SignUpFailure('The account already exists for that email.'));
      } else if (e.code == 'invalid-email') {
        emit(SignUpFailure('Please enter a valid email address.'));
      } else {
        emit(SignUpFailure(e.message ?? "Authentication error"));
      }
    } catch (e) {
      emit(SignUpFailure(e.toString()));
    }
  }

  Future<void> signIn() async {
    final email = emailSignInController.text.trim();
    final password = passwordSignInController.text;

    if (email.isEmpty || password.isEmpty) {
      emit(SignInFailure('Please enter your email and password.'));
      return;
    }

    emit(SignInLoading());
    try {
      final data = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (data.user == null) {
        emit(SignInFailure("Unable to access an account"));
        return;
      }

      await data.user!.reload();
      final currentUser = FirebaseAuth.instance.currentUser;

      if (currentUser != null) {
        final String? token = await currentUser.getIdToken();

        if (token != null) {
          await CacheHelper.saveToken(token);
        }

        emit(SignInSuccess());
      }
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        emit(SignInFailure('No user found for that email.'));
      } else if (e.code == 'wrong-password') {
        emit(SignInFailure('Wrong password provided for that user.'));
      } else if (e.code == 'invalid-credential') {
        emit(SignInFailure('Email or password is incorrect'));
      } else {
        emit(SignInFailure(e.message ?? "Authentication error"));
      }
    } catch (e) {
      emit(SignInFailure(e.toString()));
    }
  }

  @override
  Future<void> close() {
    nameSignUpController.dispose();
    emailSignUpController.dispose();
    passwordSignUpController.dispose();
    confirmPasswordSignUpController.dispose();
    emailSignInController.dispose();
    passwordSignInController.dispose();
    return super.close();
  }
}