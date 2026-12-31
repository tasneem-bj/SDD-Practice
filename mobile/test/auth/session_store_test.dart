import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/auth/session.dart';
import 'package:mobile/auth/session_store.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../support/fake_storage.dart';

const session = Session(
  token: '1|token',
  parent: Parent(id: 1, name: 'Test Parent', email: 'test@example.com'),
);
const savedSession =
    '{"token":"1|token","user":{"id":1,"name":"Test Parent","email":"test@example.com"}}';
const savedDeviceId = '11111111-1111-4111-8111-111111111111';

void main() {
  late FakeStorage storage;
  late SessionStore store;

  void launchedBefore(bool value) {
    SharedPreferences.setMockInitialValues({
      if (value) SessionStore.launchedKey: true,
    });
  }

  Future<bool?> savedFlag() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(SessionStore.launchedKey);
  }

  setUp(() {
    launchedBefore(true);
    storage = FakeStorage();
    store = SessionStore(storage: storage);
  });

  test('nothing saved is logged out', () async {
    expect(await store.read(), isNull);
  });

  test('reads back what it saved', () async {
    await store.save(session);
    final read = await store.read();

    expect(read!.token, '1|token');
    expect(read.parent.id, 1);
    expect(read.parent.name, 'Test Parent');
    expect(read.parent.email, 'test@example.com');
  });

  test(
    'the device_id is a UUID and stays the same, also after clearing',
    () async {
      final id = await store.deviceId();
      expect(Uuid.isValidUUID(fromString: id), isTrue);
      expect(await store.deviceId(), id);

      await store.save(session);
      await store.clear();

      expect(await store.read(), isNull);
      expect(await store.deviceId(), id);
    },
  );

  group('first launch after an install', () {
    setUp(() {
      launchedBefore(false);
      storage.values[SessionStore.sessionKey] = savedSession;
      storage.values[SessionStore.deviceIdKey] = savedDeviceId;
    });

    test('deletes an old log-in and keeps the device_id', () async {
      expect(await store.read(), isNull);

      expect(storage.values.containsKey(SessionStore.sessionKey), isFalse);
      expect(await store.deviceId(), savedDeviceId);
      expect(await savedFlag(), isTrue);
    });

    test('happens once: the next launch keeps the log-in', () async {
      await store.read();
      await store.save(session);

      expect((await store.read())!.token, '1|token');
    });

    test('is tried again when the deletion fails', () async {
      storage.failDeletes = true;
      expect(await store.read(), isNull);
      expect(await savedFlag(), isNull);

      storage.failDeletes = false;
      expect(await store.read(), isNull);
      expect(storage.values.containsKey(SessionStore.sessionKey), isFalse);
      expect(await savedFlag(), isTrue);
    });
  });

  group('storage that cannot be read', () {
    test('is cleared and counts as logged out', () async {
      storage.values[SessionStore.sessionKey] = savedSession;
      storage.failReads = true;
      expect(await store.read(), isNull);
      expect(storage.values, isEmpty);
    });

    test('is logged out even when clearing fails too', () async {
      storage
        ..failReads = true
        ..failDeletes = true;
      expect(await store.read(), isNull);
    });

    test('a broken log-in is deleted, and the device_id stays', () async {
      storage.values[SessionStore.sessionKey] = '{"token":1}';
      storage.values[SessionStore.deviceIdKey] = savedDeviceId;

      expect(await store.read(), isNull);
      expect(storage.values.keys, [SessionStore.deviceIdKey]);
    });

    test('gives a new device_id', () async {
      storage.failReads = true;
      expect(Uuid.isValidUUID(fromString: await store.deviceId()), isTrue);
    });
  });
}
