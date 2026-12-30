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
    expect(find.text('جارٍ فحص الخادم…'), findsOneWidget);

    answer.complete(jsonBody(okBody, 200));
    await tester.pumpAndSettle();
  });

  testWidgets('shows Connected on 200', (tester) async {
    await pumpApp(tester, (_) async => jsonBody(okBody, 200));
    await tester.pumpAndSettle();

    expect(find.text('تم الاتصال بالخادم'), findsOneWidget);
    expect(find.text('قاعدة البيانات تعمل'), findsOneWidget);
    expect(find.text('إعادة المحاولة'), findsNothing);
  });

  testWidgets('shows Database unavailable on 503', (tester) async {
    await pumpApp(tester, (_) async => jsonBody(errorBody, 503));
    await tester.pumpAndSettle();

    expect(
      find.text('الخادم يعمل، لكن قاعدة البيانات غير متاحة'),
      findsOneWidget,
    );
    expect(find.text('إعادة المحاولة'), findsOneWidget);
  });

  testWidgets('shows Unreachable on a network error', (tester) async {
    await pumpApp(
      tester,
      (_) async => throw const SocketException('Connection refused'),
    );
    await tester.pumpAndSettle();

    expect(find.text('تعذّر الاتصال بالخادم'), findsOneWidget);
    expect(find.text('إعادة المحاولة'), findsOneWidget);
  });

  testWidgets('Retry checks again', (tester) async {
    var serverUp = false;
    await pumpApp(tester, (_) async {
      if (!serverUp) throw const SocketException('Connection refused');
      return jsonBody(okBody, 200);
    });
    await tester.pumpAndSettle();
    expect(find.text('تعذّر الاتصال بالخادم'), findsOneWidget);

    serverUp = true;
    await tester.tap(find.text('إعادة المحاولة'));
    await tester.pumpAndSettle();

    expect(find.text('تم الاتصال بالخادم'), findsOneWidget);
  });
}
