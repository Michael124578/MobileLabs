import 'package:flutter_test/flutter_test.dart';
import 'package:lab_work/state/favorites_cubit.dart';

void main() {
  group('FavoritesCubit', () {
    test('starts with an empty set', () async {
      final cubit = FavoritesCubit();
      expect(cubit.state, isEmpty);
      await cubit.close();
    });

    test('toggle adds a game', () async {
      final cubit = FavoritesCubit();
      cubit.toggle('Fortnite');
      expect(cubit.state, contains('Fortnite'));
      await cubit.close();
    });

    test('toggling twice removes it', () async {
      final cubit = FavoritesCubit();
      cubit.toggle('Fortnite');
      cubit.toggle('Fortnite');
      expect(cubit.state, isEmpty);
      await cubit.close();
    });

    test('toggle emits a NEW set', () async {
      final cubit = FavoritesCubit();
      final oldState = cubit.state;
      cubit.toggle('Overwatch');
      expect(identical(oldState, cubit.state), isFalse);
      await cubit.close();
    });
  });
}
