// import 'package:flutter/material.dart';
// import 'package:flutter_test/flutter_test.dart';
// import 'package:integration_test/integration_test.dart';
// import 'package:growmon_app/main_simple.dart' as app;

// void main() {
//   IntegrationTestWidgetsFlutterBinding.ensureInitialized();

//   group('Quick Integration Test', () {
//     testWidgets('App should start successfully', (WidgetTester tester) async {
//       // Start app
//       app.main();
//       await tester.pumpAndSettle(const Duration(seconds: 10));

//       // Verify app loaded
//       expect(find.byType(MaterialApp), findsOneWidget);
      
//       print('✅ App started successfully!');
//     });

//     testWidgets('Basic UI elements exist', (WidgetTester tester) async {
//       // App should already be running from previous test
//       await tester.pumpAndSettle();

//       // Look for common UI elements
//       final hasScaffold = find.byType(Scaffold);
//       final hasAppBar = find.byType(AppBar);
//       final hasText = find.byType(Text);

//       // At least one of these should exist
//       expect(
//         hasScaffold.evaluate().isNotEmpty || 
//         hasAppBar.evaluate().isNotEmpty || 
//         hasText.evaluate().isNotEmpty,
//         isTrue,
//         reason: 'App should have basic UI elements'
//       );

//       print('✅ Basic UI elements found!');
//     });
//   });
// }