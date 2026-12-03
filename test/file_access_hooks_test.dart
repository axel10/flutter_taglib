import 'package:flutter/services.dart';
import 'package:flutter_taglib/flutter_taglib.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    TagLibFile.configureFileAccess();
    TagLibFile.isAndroidOverride = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('flutter_taglib'), null);
  });

  test('configureFileAccess sets and clears external hooks', () {
    Future<String> uriResolver(String path) async => path;
    Future<Map<String, String>> batchResolver(List<String> paths) async =>
        <String, String>{};
    Future<int?> fdOpener(String uriOrPath, {String mode = 'r'}) async => 1;

    TagLibFile.configureFileAccess(
      uriResolver: uriResolver,
      batchUriResolver: batchResolver,
      fileDescriptorOpener: fdOpener,
    );
    expect(TagLibFile.uriResolver, same(uriResolver));
    expect(TagLibFile.batchUriResolver, same(batchResolver));
    expect(TagLibFile.fileDescriptorOpener, same(fdOpener));

    TagLibFile.configureFileAccess();
    expect(TagLibFile.uriResolver, isNull);
    expect(TagLibFile.batchUriResolver, isNull);
    expect(TagLibFile.fileDescriptorOpener, isNull);
  });

  test('openAsync invokes uriResolver for read opens', () async {
    String? receivedInput;
    TagLibFile.configureFileAccess(
      uriResolver: (path) async {
        receivedInput = path;
        return 'test/assets/01 TempleOS Hymn Risen (Remix).mp3';
      },
    );

    final file = await TagLibFile.openAsync('logical://alias/song.mp3');
    expect(receivedInput, 'logical://alias/song.mp3');
    expect(file, isNotNull);
    expect(file!.title, isNotEmpty);
    file.close();
  });

  test('resolveBatchReadableUris prefers batchUriResolver over MethodChannel', () async {
    var channelCalled = false;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('flutter_taglib'), (
          call,
        ) async {
          channelCalled = true;
          return null;
        });

    TagLibFile.configureFileAccess(
      batchUriResolver: (paths) async => <String, String>{
        for (final p in paths) p: 'content://external/doc/${p.split('/').last}',
      },
    );

    final resolved = await TagLibFile.resolveBatchReadableUris(<String>[
      '/storage/emulated/0/Music/a.flac',
      '/storage/emulated/0/Music/b.mp3',
    ]);

    expect(channelCalled, isFalse);
    expect(resolved, <String, String>{
      '/storage/emulated/0/Music/a.flac': 'content://external/doc/a.flac',
      '/storage/emulated/0/Music/b.mp3': 'content://external/doc/b.mp3',
    });
  });

  test('fileDescriptorOpener is consulted before flutter_taglib MethodChannel and falls back on null', () async {
    TagLibFile.isAndroidOverride = true;
    final calls = <String>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('flutter_taglib'), (
          call,
        ) async {
          calls.add('channel:${call.method}:${call.arguments}');
          return 77;
        });

    TagLibFile.configureFileAccess(
      fileDescriptorOpener: (uri, {String mode = 'r'}) async {
        calls.add('external:$mode:$uri');
        return uri == 'content://primary/1' ? 42 : null;
      },
    );

    final externalFd = await TagLibFile.openAndroidFileDescriptorForTest(
      'content://primary/1',
      mode: 'r',
    );
    expect(externalFd, 42);
    expect(calls, <String>['external:r:content://primary/1']);

    final fallbackFd = await TagLibFile.openAndroidFileDescriptorForTest(
      'content://media/external/audio/media/9',
      mode: 'rw',
    );
    expect(fallbackFd, 77);
    expect(calls.last, startsWith('channel:openFileDescriptor:'));
  });
}
