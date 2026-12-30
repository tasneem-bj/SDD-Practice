import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/api/health_api.dart';
import 'package:mobile/main.dart';

import 'support/fake_adapter.dart';

const okBody = '{"status":"ok","database":"ok"}';
const errorBody = '{"status":"error","database":"error"}';

void main() {
  Future<void> pumpApp(
    WidgetTester tester,
    Future<ResponseBody> Function(RequestOptions options) handler,
  ) async {
    await tester.pumpWidget(MyApp(api: HealthApi(fakeDio(handler))));
  }

  testWidgets('shows Checking while the request runs', (tester) async {
    final answer = Completer<ResponseBody>();
    await pumpApp(tester, (_) => answer.future);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Checking the server…'), findsOneWidget);

    answer.complete(jsonBody(okBody, 200));
    await tester.pumpAndSettle();
  });

  testWidgets('shows Connected on 200', (tester) async {
    await pumpApp(tester, (_) async => jsonBody(okBody, 200));
    await tester.pumpAndSettle();

    expect(find.text('Connected to the server'), findsOneWidget);
    expect(find.text('Database: ok'), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
  });

  testWidgets('shows Database unavailable on 503', (tester) async {
    await pumpApp(tester, (_) async => jsonBody(errorBody, 503));
    await tester.pumpAndSettle();

    expect(
      find.text('The server is running, but the database is unavailable'),
      findsOneWidget,
    );
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('shows Unreachable on a network error', (tester) async {
    await pumpApp(
      tester,
      (_) async => throw const SocketException('Connection refused'),
    );
    await tester.pumpAndSettle();

    expect(find.text("Can't reach the server"), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('Retry checks again', (tester) async {
    var serverUp = false;
    await pumpApp(tester, (_) async {
      if (!serverUp) throw const SocketException('Connection refused');
      return jsonBody(okBody, 200);
    });
    await tester.pumpAndSettle();
    expect(find.text("Can't reach the server"), findsOneWidget);

    serverUp = true;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Connected to the server'), findsOneWidget);
  });
}
