import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_portfolio/changes/links.dart';
import 'package:my_portfolio/my_site.dart';

Future<void> pumpPortfolio(
  WidgetTester tester, {
  Size size = const Size(1440, 900),
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(const MySite());
  await tester.pump(const Duration(seconds: 2));
  await tester.pump(const Duration(milliseconds: 800));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final loader = FontLoader('Poppins');
    for (final style in [
      'Regular',
      'Light',
      'Bold',
      'Medium',
      'SemiBold',
      'Italic'
    ]) {
      loader
          .addFont(rootBundle.load('assets/fonts/poppins/Poppins-$style.ttf'));
    }
    await loader.load();
  });

  testWidgets('renders portfolio content without a connectivity check',
      (WidgetTester tester) async {
    await pumpPortfolio(tester);

    expect(find.text("I'm Mohammad AlMihdi,"), findsOneWidget);
    expect(find.text('No Internet Connection'), findsNothing);
    expect(find.text('SERVICES'), findsOneWidget);
  });

  testWidgets('tablet startup renders the hero and drawer menu',
      (WidgetTester tester) async {
    await pumpPortfolio(tester, size: const Size(768, 1024));
    expect(find.text("I'm Mohammad AlMihdi,"), findsOneWidget);
    expect(find.byIcon(Icons.menu), findsOneWidget);
  });

  testWidgets('resume launch failure shows feedback without a network request',
      (WidgetTester tester) async {
    const channel = MethodChannel('plugins.flutter.io/url_launcher');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    MethodCall? launch;
    messenger.setMockMethodCallHandler(channel, (call) async {
      launch = call;
      return false;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    await pumpPortfolio(tester, size: const Size(768, 1024));
    await tester.tap(find.text('DOWNLOAD CV').hitTestable());
    await tester.pump();

    expect(launch?.arguments['url'], resume);
    expect(find.text('Unable to open this link right now.'), findsOneWidget);
  });

  testWidgets('switches between dark and light themes',
      (WidgetTester tester) async {
    await pumpPortfolio(tester);

    MaterialApp app = tester.widget(find.byType(MaterialApp));
    expect(app.theme?.brightness, Brightness.dark);

    await tester.tap(find.byIcon(Icons.light_mode));
    await tester.pump();

    app = tester.widget(find.byType(MaterialApp));
    expect(app.theme?.brightness, Brightness.light);
    expect(find.byIcon(Icons.dark_mode), findsOneWidget);

    await tester.tap(find.byIcon(Icons.dark_mode));
    await tester.pump();

    app = tester.widget(find.byType(MaterialApp));
    expect(app.theme?.brightness, Brightness.dark);
  });

  testWidgets('desktop navigation scrolls to Projects and back Home',
      (WidgetTester tester) async {
    await pumpPortfolio(tester);

    await tester.tap(find.text('Projects'));
    for (var frame = 0; frame < 12; frame++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('\nProjects').hitTestable(), findsOneWidget);
    expect(find.text('See More'), findsNothing);

    await tester.tap(find.text('HOME'));
    for (var frame = 0; frame < 12; frame++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text("I'm Mohammad AlMihdi,").hitTestable(), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
  });
}
