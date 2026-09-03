import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:job_application_tracker/main.dart';
import 'package:job_application_tracker/models/job_application.dart';
import 'package:job_application_tracker/services/storage_service.dart';

class MemoryStorageService extends StorageService {
  final saved = <JobApplication>[];

  @override
  Future<void> initialize() async {}

  @override
  Future<List<JobApplication>> loadApplications() async => List.of(saved);

  @override
  Future<void> saveApplications(List<JobApplication> applications) async {
    saved
      ..clear()
      ..addAll(applications);
  }
}

void main() {
  testWidgets('adds and filters an application', (tester) async {
    await tester.pumpWidget(
      JobApplicationTracker(storage: MemoryStorageService()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Track your first application'), findsOneWidget);
    await tester.tap(find.byKey(const Key('open-about')));
    await tester.pumpAndSettle();
    expect(find.text('Private and offline'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('add-job')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('company-field')), 'Acme');
    await tester.enterText(
      find.byKey(const Key('position-field')),
      'Developer',
    );
    await tester.tap(find.byKey(const Key('save-application')));
    await tester.pumpAndSettle();

    expect(find.text('Developer'), findsOneWidget);
    expect(find.text('Acme'), findsOneWidget);
  });

  testWidgets('deletes an application after confirmation', (tester) async {
    await tester.pumpWidget(
      JobApplicationTracker(storage: MemoryStorageService()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('add-job')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('company-field')), 'Acme');
    await tester.enterText(
      find.byKey(const Key('position-field')),
      'Developer',
    );
    await tester.tap(find.byKey(const Key('save-application')));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(PopupMenuButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete application?'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Track your first application'), findsOneWidget);
  });
}
