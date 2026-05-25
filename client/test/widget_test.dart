import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spotify_clone/features/auth/repositories/auth_local_repository.dart';
import 'package:spotify_clone/features/auth/view/pages/signup_page.dart';
import 'package:spotify_clone/features/home/repositories/home_local_repository.dart';

void main() {
  testWidgets('shows the sign up screen', (tester) async {
    final tempDir = await Directory.systemTemp.createTemp('spotify_clone_test');
    Hive.init(tempDir.path);
    final songsBox = await Hive.openBox<String>('recently_played_songs_test');
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          recentSongsBoxProvider.overrideWithValue(songsBox),
        ],
        child: const MaterialApp(home: SignupPage()),
      ),
    );

    expect(find.text('Sign Up.'), findsOneWidget);
    expect(find.text('Sign up'), findsOneWidget);

    await songsBox.close();
    await tempDir.delete(recursive: true);
  });
}
