import 'package:design_note/core/providers.dart';
import 'package:design_note/features/auth/data/auth_repository.dart';
import 'package:design_note/features/auth/domain/token.dart';
import 'package:design_note/features/auth/presentation/sign_in_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late _MockAuthRepository mockAuthRepository;

  setUp(() {
    mockAuthRepository = _MockAuthRepository();
  });

  testWidgets('sign in submits credentials and stores token', (tester) async {
    final testToken = Token(accessToken: 'jwt-token', tokenType: 'bearer');
    when(
      () => mockAuthRepository.signIn(email: 'user@example.com', password: 'secret123'),
    ).thenAnswer((_) async => testToken);


    final container = ProviderContainer(overrides: [
      authRepositoryProvider.overrideWithValue(mockAuthRepository),
    ]);
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: SignInScreen(
            onSignedIn: () {},
          ),
        ),
      ),
    );

    await tester.enterText(find.byKey(const Key('sign_in_email')), 'user@example.com');
    await tester.enterText(find.byKey(const Key('sign_in_password')), 'secret123');
    await tester.tap(find.byKey(const Key('sign_in_submit')));
    await tester.pumpAndSettle();

    verify(() => mockAuthRepository.signIn(email: 'user@example.com', password: 'secret123')).called(1);
    expect(container.read(authTokenProvider), testToken);
  });
}

