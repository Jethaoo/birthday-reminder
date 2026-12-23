import 'dart:typed_data';

import 'package:birthday_reminder/core/api/api_exception.dart';
import 'package:birthday_reminder/features/birthdays/presentation/birthday_form_screen.dart';
import 'package:birthday_reminder/features/photos/presentation/photo_viewer_screen.dart';
import 'package:birthday_reminder/shared/widgets/person_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_api.dart';
import '../support/fake_photos.dart';
import '../support/harness.dart';

void main() {
  setUp(() {
    setUpPrefs();
  });

  testWidgets('requires a name and a date', (tester) async {
    await useTallSurface(tester);
    final api = FakeApi();

    await tester.pumpWidget(
      wrapWithRouter(const BirthdayFormScreen(), api: api, auth: signedInState),
    );
    await tester.pump();

    await tapVisible(tester, find.widgetWithText(FilledButton, 'Save birthday'));

    expect(find.text('Name is required.'), findsOneWidget);
    expect(api.created, isEmpty);

    // With a name supplied the form then asks for the date.
    await tester.enterText(find.byType(TextFormField).first, 'Sarah Tan');
    await tapVisible(tester, find.widgetWithText(FilledButton, 'Save birthday'));

    expect(find.text('Pick the birthday date.'), findsOneWidget);
    expect(api.created, isEmpty);
  });

  testWidgets('saves a birthday with only a name and date', (tester) async {
    await useTallSurface(tester);
    final api = FakeApi();

    await tester.pumpWidget(
      wrapWithRouter(const BirthdayFormScreen(), api: api, auth: signedInState),
    );
    await tester.pump();

    await tester.enterText(find.byType(TextFormField).first, 'Sarah Tan');
    await tapVisible(tester, find.text('Select month and day'));
    await tester.pump(const Duration(milliseconds: 300));
    await tapVisible(tester, find.widgetWithText(FilledButton, 'Set'));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('January'), findsOneWidget);

    await tapVisible(tester, find.widgetWithText(FilledButton, 'Save birthday'));
    await tester.pump(const Duration(milliseconds: 300));

    expect(api.created, hasLength(1));
    expect(api.created.single.name, 'Sarah Tan');
    expect(api.created.single.birthdayMonth, 1);
    expect(api.created.single.giftIdeas, isEmpty);
  });

  testWidgets('offers to update an existing duplicate without losing its data', (tester) async {
    await useTallSurface(tester);
    final api = FakeApi(birthdays: [sampleBirthday(id: 'birthday-9', notes: 'Allergic to nuts')])
      ..nextError = ApiException(
        ApiErrorCode.conflict,
        'This birthday already exists.',
        details: const {'existingBirthdayId': 'birthday-9'},
      );

    await tester.pumpWidget(
      wrapWithRouter(const BirthdayFormScreen(), api: api, auth: signedInState),
    );
    await tester.pump();

    await tester.enterText(find.byType(TextFormField).first, 'Sarah Tan');
    await tapVisible(tester, find.text('Select month and day'));
    await tester.pump(const Duration(milliseconds: 300));
    await tapVisible(tester, find.widgetWithText(FilledButton, 'Set'));
    await tester.pump(const Duration(milliseconds: 300));

    await tapVisible(tester, find.widgetWithText(FilledButton, 'Save birthday'));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('This birthday already exists. Update the existing entry instead?'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Update existing'), findsOneWidget);

    await tapVisible(tester, find.widgetWithText(FilledButton, 'Update existing'));
    await tester.pump(const Duration(milliseconds: 300));

    expect(api.updated, hasLength(1));
    final merged = api.updated.single;
    expect(merged.id, 'birthday-9');
    // Regression: the update used to overwrite every field with the new form's
    // mostly empty values, wiping the saved notes and gift ideas.
    expect(merged.notes, 'Allergic to nuts');
    expect(merged.giftIdeas, contains('Perfume'));
    expect(merged.relationship, 'Friend');
  });

  testWidgets('relationship is optional and can be cleared again', (tester) async {
    await useTallSurface(tester);
    final api = FakeApi(birthdays: [sampleBirthday(id: 'birthday-1', relationship: 'Friend')]);

    await tester.pumpWidget(
      wrapWithRouter(
        const BirthdayFormScreen(birthdayId: 'birthday-1'),
        api: api,
        auth: signedInState,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tapVisible(tester, find.widgetWithText(ChoiceChip, 'Friend'));
    await tapVisible(tester, find.widgetWithText(FilledButton, 'Save changes'));
    await tester.pump(const Duration(milliseconds: 300));

    expect(api.updated.single.relationship, isNull);
  });

  testWidgets('adds gift ideas to the list', (tester) async {
    await useTallSurface(tester);
    final api = FakeApi();

    await tester.pumpWidget(
      wrapWithRouter(const BirthdayFormScreen(), api: api, auth: signedInState),
    );
    await tester.pump();

    await tapVisible(tester, find.text('More details'));
    await tester.pump();
    await tester.enterText(find.widgetWithText(TextField, 'Add a gift idea'), 'Perfume');
    await tapVisible(tester, find.byTooltip('Add gift idea'));

    expect(find.widgetWithText(Chip, 'Perfume'), findsOneWidget);
  });

  testWidgets('edit mode prefills the existing birthday', (tester) async {
    await useTallSurface(tester);
    // Regression: this screen was blank because it hydrated its fields during
    // build and then rendered nothing, with no rebuild to follow.
    final api = FakeApi(
      birthdays: [
        sampleBirthday(
          id: 'birthday-1',
          // Deliberately not the field hint text, which stays in the tree.
          name: 'Alex Lim',
          month: 9,
          day: 30,
          relationship: 'Friend',
          notes: 'Likes travelling',
        ),
      ],
    );

    await tester.pumpWidget(
      wrapWithRouter(
        const BirthdayFormScreen(birthdayId: 'birthday-1'),
        api: api,
        auth: signedInState,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Alex Lim'), findsOneWidget);
    expect(find.text('30'), findsOneWidget);
    expect(find.text('September'), findsOneWidget);
    expect(find.text('Likes travelling'), findsOneWidget);
    expect(find.text('Friend'), findsWidgets);
    expect(find.widgetWithText(FilledButton, 'Save changes'), findsOneWidget);
  });

  testWidgets('saving an edit updates the same record', (tester) async {
    await useTallSurface(tester);
    final api = FakeApi(birthdays: [sampleBirthday(id: 'birthday-1', name: 'Sarah Tan')]);

    await tester.pumpWidget(
      wrapWithRouter(
        const BirthdayFormScreen(birthdayId: 'birthday-1'),
        api: api,
        auth: signedInState,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.enterText(find.byType(TextFormField).first, 'Sarah Tan-Lim');
    await tapVisible(tester, find.widgetWithText(FilledButton, 'Save changes'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(api.updated, hasLength(1));
    expect(api.updated.single.id, 'birthday-1');
    expect(api.updated.single.name, 'Sarah Tan-Lim');
    expect(api.created, isEmpty);
  });

  testWidgets('pins Save so a long form needs no scrolling to reach it', (tester) async {
    // Phone height: the form itself is far taller than this.
    await tester.binding.setSurfaceSize(const Size(430, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final api = FakeApi();

    await tester.pumpWidget(
      wrapWithRouter(const BirthdayFormScreen(), api: api, auth: signedInState),
    );
    await tester.pump();

    // Regression: both actions used to be the last children of the scrolling
    // list, so reaching them meant scrolling past every field.
    expect(find.widgetWithText(FilledButton, 'Save birthday').hitTestable(), findsOneWidget);
    expect(find.widgetWithText(OutlinedButton, 'Import').hitTestable(), findsOneWidget);
  });

  testWidgets('editing offers no import from contacts', (tester) async {
    final api = FakeApi(birthdays: [sampleBirthday(id: 'birthday-1', name: 'Sarah Tan')]);

    await tester.pumpWidget(
      wrapWithRouter(
        const BirthdayFormScreen(birthdayId: 'birthday-1'),
        api: api,
        auth: signedInState,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.widgetWithText(FilledButton, 'Save changes'), findsOneWidget);
    expect(find.text('Import'), findsNothing);
  });

  testWidgets('uploads the cropped photo, not the picked one', (tester) async {
    await useTallSurface(tester);
    final api = FakeApi();
    final cropped = Uint8List.fromList([7, 7, 7]);
    final editor = FakePhotoEditor(bytes: cropped);

    await tester.pumpWidget(
      wrapWithRouter(
        const BirthdayFormScreen(),
        api: api,
        auth: signedInState,
        photoEditor: editor,
      ),
    );
    await tester.pump();

    await tapVisible(tester, find.text('Add photo'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(editor.calls, 1);
    expect(api.calls['uploadPhoto'], 1);
    expect(api.uploads.single, cropped);
    expect(find.text('Change photo'), findsOneWidget);
  });

  testWidgets('backing out of the crop uploads nothing', (tester) async {
    await useTallSurface(tester);
    final api = FakeApi();
    final editor = FakePhotoEditor();

    await tester.pumpWidget(
      wrapWithRouter(
        const BirthdayFormScreen(),
        api: api,
        auth: signedInState,
        photoEditor: editor,
      ),
    );
    await tester.pump();

    await tapVisible(tester, find.text('Add photo'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(editor.calls, 1);
    expect(api.calls['uploadPhoto'], isNull);
    expect(find.text('Add photo'), findsOneWidget);
  });

  testWidgets('retries a failed upload without cropping again', (tester) async {
    await useTallSurface(tester);
    final api = FakeApi()
      ..nextError = ApiException(ApiErrorCode.server, 'No connection.');
    final editor = FakePhotoEditor(bytes: Uint8List.fromList([1, 2]));

    await tester.pumpWidget(
      wrapWithRouter(
        const BirthdayFormScreen(),
        api: api,
        auth: signedInState,
        photoEditor: editor,
      ),
    );
    await tester.pump();

    await tapVisible(tester, find.text('Add photo'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('No connection.'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(editor.calls, 1);
    expect(api.calls['uploadPhoto'], 2);
    expect(find.text('Change photo'), findsOneWidget);
  });

  testWidgets('opens an existing photo instead of starting a crop', (tester) async {
    await useTallSurface(tester);
    final api = FakeApi(
      birthdays: [
        sampleBirthday(
          id: 'birthday-1',
          photoUrl: '/api/photos/photos/user-1/sarah.png',
        ),
      ],
    );

    await tester.pumpWidget(
      wrapWithRouter(
        const BirthdayFormScreen(birthdayId: 'birthday-1'),
        api: api,
        auth: signedInState,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.byType(PersonAvatar));
    await tester.pumpAndSettle();

    expect(find.byType(PhotoViewerScreen), findsOneWidget);
    expect(api.calls['uploadPhoto'], isNull);
  });
}
