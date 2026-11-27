import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/providers/auth_provider.dart';
import 'package:kosfinder/repositories/auth_repository.dart';
import 'package:kosfinder/views/auth/owner_auth_screen.dart';

void main() {
  group('AuthProvider & OwnerAuthScreen Tests (Task T10)', () {
    test('login berhasil mengubah status isAuthenticated menjadi true',
            () async {
          final repo = AuthRepository(
            customSignIn: (email, password) async =>
                OwnerUser(id: 'owner-123', email: email),
          );
          final provider = AuthProvider(repository: repo);

          expect(provider.isAuthenticated, isFalse);

          final result = await provider.login(
            email: 'pemilik@kosfinder.id',
            password: 'password123',
          );

          expect(result, isTrue);
          expect(provider.isAuthenticated, isTrue);
          expect(provider.currentUser?.id, 'owner-123');
          expect(provider.errorMessage, isNull);
        });

    test('login gagal menyimpan pesan error dan mengembalikan false',
            () async {
          final repo = AuthRepository(
            customSignIn: (email, password) async =>
            throw Exception('Email atau kata sandi salah.'),
          );
          final provider = AuthProvider(repository: repo);

          final result = await provider.login(
            email: 'salah@kosfinder.id',
            password: 'wrongpassword',
          );

          expect(result, isFalse);
          expect(provider.isAuthenticated, isFalse);
          expect(provider.errorMessage, 'Email atau kata sandi salah.');
        });

    test('register berhasil membuat sesi pengguna baru', () async {
      final repo = AuthRepository(
        customSignUp: (email, password) async =>
            OwnerUser(id: 'owner-new', email: email),
      );
      final provider = AuthProvider(repository: repo);

      final result = await provider.register(
        email: 'baru@kosfinder.id',
        password: 'password123',
      );

      expect(result, isTrue);
      expect(provider.isAuthenticated, isTrue);
      expect(provider.currentUser?.email, 'baru@kosfinder.id');
    });

    test('logout menghapus sesi pengguna aktif', () async {
      final repo = AuthRepository(
        customCurrentUser: () =>
        const OwnerUser(id: 'owner-123', email: 'pemilik@kosfinder.id'),
        customSignOut: () async {},
      );
      final provider = AuthProvider(repository: repo);

      expect(provider.isAuthenticated, isTrue);

      await provider.logout();

      expect(provider.isAuthenticated, isFalse);
      expect(provider.currentUser, isNull);
    });

    testWidgets('OwnerAuthScreen memvalidasi input dan menjalankan login',
            (tester) async {
          tester.view.physicalSize = const Size(412, 915);
          tester.view.devicePixelRatio = 1.0;
          addTearDown(() => tester.view.resetPhysicalSize());

          final repo = AuthRepository(
            customSignIn: (email, password) async =>
                OwnerUser(id: 'owner-123', email: email),
          );
          final provider = AuthProvider(repository: repo);
          bool successTriggered = false;

          await tester.pumpWidget(
            MaterialApp(
              home: OwnerAuthScreen(
                authProvider: provider,
                onAuthSuccess: () => successTriggered = true,
              ),
            ),
          );

          final loginBtn = find.text('Masuk ke Dashboard');
          await tester.ensureVisible(loginBtn);
          await tester.tap(loginBtn);
          await tester.pump();
          expect(find.text('Email wajib diisi'), findsOneWidget);

          await tester.enterText(
            find.widgetWithText(TextFormField, 'Email Pemilik Kos').first,
            'owner@test.com',
          );
          await tester.enterText(
            find.widgetWithText(TextFormField, 'Kata Sandi').first,
            'secret123',
          );

          await tester.ensureVisible(loginBtn);
          await tester.tap(loginBtn);
          await tester.pumpAndSettle();

          expect(successTriggered, isTrue);
          expect(provider.isAuthenticated, isTrue);
        });
  });
}