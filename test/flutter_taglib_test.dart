// ignore_for_file: avoid_print

import 'dart:io';
import 'package:test/test.dart';
import 'package:flutter_taglib/flutter_taglib.dart';

void main() {
  group('TagLib Basic Reading', () {
    test('Read MP3 metadata', () {
      final file = TagLibFile.open('test/assets/01 TempleOS Hymn Risen (Remix).mp3');
      expect(file, isNotNull);
      if (file != null) {
        print('MP3 Title: "${file.title}"');
        print('MP3 Artist: "${file.artist}"');
        print('MP3 Album: "${file.album}"');
        print('MP3 Duration: ${file.duration}');
        print('MP3 Bitrate: ${file.bitrate} kbps');
        print('MP3 SampleRate: ${file.sampleRate} Hz');
        print('MP3 Channels: ${file.channels}');
        
        print('MP3 BitrateMode: ${file.bitrateMode}');
        print('MP3 AudioInfo: ${file.audioInfo}');
        
        expect(file.title, isNotEmpty);
        expect(file.artist, isNotEmpty);
        expect(file.duration.inSeconds, greaterThan(0));
        expect(file.bitrateMode, anyOf('CBR', 'VBR'));
        expect(file.audioInfo.duration, equals(file.duration));
        expect(file.audioInfo.bitrate, equals(file.bitrate));
        expect(file.audioInfo.bitrateMode, equals(file.bitrateMode));
        expect(file.bitDepth, isNull);
        expect(file.audioInfo.bitDepth, isNull);
        file.close();
      }
    });

    test('Read FLAC metadata', () {
      final file = TagLibFile.open('test/assets/01 TempleOS Hymn Risen (Remix).flac');
      expect(file, isNotNull);
      if (file != null) {
        print('FLAC Title: "${file.title}"');
        print('FLAC Artist: "${file.artist}"');
        print('FLAC Duration: ${file.duration}');
        print('FLAC BitrateMode: ${file.bitrateMode}');
        print('FLAC AudioInfo: ${file.audioInfo}');
        expect(file.title, isNotEmpty);
        expect(file.artist, isNotEmpty);
        expect(file.bitrateMode, equals('VBR'));
        expect(file.audioInfo.bitrateMode, equals('VBR'));
        expect(file.bitDepth, equals(16));
        expect(file.audioInfo.bitDepth, equals(16));
        file.close();
      }
    });

    test('Read M4A metadata', () {
      final file = TagLibFile.open('test/assets/01 TempleOS Hymn Risen (Remix).m4a');
      expect(file, isNotNull);
      if (file != null) {
        print('M4A Title: "${file.title}"');
        print('M4A Artist: "${file.artist}"');
        expect(file.title, isNotEmpty);
        file.close();
      }
    });

    test('Read OGG metadata', () {
      final file = TagLibFile.open('test/assets/01 TempleOS Hymn Risen (Remix).ogg');
      expect(file, isNotNull);
      if (file != null) {
        print('OGG Title: "${file.title}"');
        expect(file.title, isNotEmpty);
        file.close();
      }
    });

    test('Read WAV metadata', () {
      final file = TagLibFile.open('test/assets/01 TempleOS Hymn Risen (Remix).wav');
      expect(file, isNotNull);
      if (file != null) {
        print('WAV Title: "${file.title}"');
        print('WAV BitrateMode: ${file.bitrateMode}');
        print('WAV AudioInfo: ${file.audioInfo}');
        expect(file.title, isNotEmpty);
        expect(file.bitrateMode, equals('CBR'));
        expect(file.audioInfo.bitrateMode, equals('CBR'));
        expect(file.bitDepth, equals(16));
        expect(file.audioInfo.bitDepth, equals(16));
        file.close();
      }
    });

    test('Read APE metadata', () {
      final file = TagLibFile.open('test/assets/01 TempleOS Hymn Risen (Remix).ape');
      expect(file, isNotNull);
      if (file != null) {
        print('APE Title: "${file.title}"');
        print('APE Artist: "${file.artist}"');
        print('APE Album: "${file.album}"');
        print('APE Duration: ${file.duration}');
        print('APE SampleRate: ${file.sampleRate} Hz');
        print('APE Channels: ${file.channels}');
        expect(file.title, equals('TempleOS Hymn Risen (Remix)'));
        expect(file.artist, equals('Terry A. Davis'));
        expect(file.album, equals('TempleOS Hymns'));
        expect(file.genre, equals('Electronic'));
        expect(file.year, equals(2020));
        expect(file.track, equals(1));
        expect(file.duration.inSeconds, equals(3));
        expect(file.sampleRate, equals(44100));
        expect(file.channels, equals(2));
        expect(file.bitDepth, equals(16));
        expect(file.audioInfo.bitDepth, equals(16));
        file.close();
      }
    });

    test('Read AIFF metadata', () {
      final file = TagLibFile.open('test/assets/01 TempleOS Hymn Risen (Remix).aiff');
      expect(file, isNotNull);
      if (file != null) {
        print('AIFF Title: "${file.title}"');
        print('AIFF Artist: "${file.artist}"');
        print('AIFF Album: "${file.album}"');
        print('AIFF Duration: ${file.duration}');
        print('AIFF SampleRate: ${file.sampleRate} Hz');
        print('AIFF Channels: ${file.channels}');
        expect(file.title, equals('TempleOS Hymn Risen (Remix)'));
        expect(file.artist, equals('Terry A. Davis'));
        expect(file.album, equals('TempleOS Hymns'));
        expect(file.genre, equals('Electronic'));
        expect(file.year, equals(2020));
        expect(file.track, equals(1));
        expect(file.bitDepth, equals(16));
        expect(file.audioInfo.bitDepth, equals(16));
        expect(file.duration.inSeconds, equals(3));
        expect(file.sampleRate, equals(44100));
        expect(file.channels, equals(2));
        file.close();
      }
    });
  });

  group('TagLib Format Detection', () {
    final expectedFormats = <String, Object>{
      'mp3': 'MP3',
      'flac': 'FLAC',
      'ogg': 'VORBIS',
      'opus': 'OPUS',
      'wav': 'WAV',
      'aiff': 'AIFF',
      // The container reports its codec, which depends on how the asset was encoded.
      'm4a': anyOf('AAC', 'ALAC', 'MP4'),
    };

    for (final entry in expectedFormats.entries) {
      test('Detect ${entry.key.toUpperCase()} format', () {
        final path =
            'test/assets/01 TempleOS Hymn Risen (Remix).${entry.key}';
        if (!File(path).existsSync()) {
          markTestSkipped('Missing asset: $path');
          return;
        }

        final file = TagLibFile.open(path);
        expect(file, isNotNull);
        if (file != null) {
          print('${entry.key.toUpperCase()} Format: ${file.format}');
          expect(file.format, entry.value);
          expect(file.audioInfo.format, equals(file.format));
          file.close();
        }
      });
    }
  });

  group('TagLib Lossless Detection', () {
    final expectedLossless = <String, bool>{
      'mp3': false,
      'flac': true,
      'ogg': false,
      'opus': false,
      'wav': true,
      'aiff': true,
    };

    for (final entry in expectedLossless.entries) {
      test('Detect lossless for ${entry.key.toUpperCase()}', () {
        final path = 'test/assets/01 TempleOS Hymn Risen (Remix).${entry.key}';
        if (!File(path).existsSync()) {
          markTestSkipped('Missing asset: $path');
          return;
        }

        final file = TagLibFile.open(path);
        expect(file, isNotNull);
        if (file != null) {
          print('${entry.key.toUpperCase()} isLossless: ${file.isLossless}');
          expect(file.isLossless, equals(entry.value));
          expect(file.audioInfo.isLossless, equals(file.isLossless));
          file.close();
        }
      });
    }

    test('M4A resolves lossless from its codec', () {
      final file = TagLibFile.open(
        'test/assets/01 TempleOS Hymn Risen (Remix).m4a',
      );
      expect(file, isNotNull);
      if (file != null) {
        // The container holds either AAC (lossy) or ALAC (lossless), so the
        // verdict must agree with the codec reported by [format].
        print('M4A format: ${file.format}, isLossless: ${file.isLossless}');
        switch (file.format) {
          case 'ALAC':
            expect(file.isLossless, isTrue);
          case 'AAC':
            expect(file.isLossless, isFalse);
          default:
            expect(file.isLossless, isNull);
        }
        file.close();
      }
    });
  });

  group('TagLib Front Cover', () {
    test('frontCover matches the picture list result', () {
      final file = TagLibFile.open(
        'test/assets/01 TempleOS Hymn Risen (Remix).mp3',
      );
      expect(file, isNotNull);
      if (file != null) {
        final frontCover = file.coverData;
        final pictures = file.pictures;

        if (pictures.isEmpty) {
          expect(frontCover, isNull);
        } else {
          expect(frontCover, isNotNull);
          print('Front cover: ${frontCover!.length} bytes');
          final expected = pictures.firstWhere(
            (picture) => picture.pictureType == 'Front Cover',
            orElse: () => pictures.first,
          );
          expect(frontCover, equals(expected.bytes));
        }
        file.close();
      }
    });

    test('frontCover is repeatable', () {
      final file = TagLibFile.open(
        'test/assets/01 TempleOS Hymn Risen (Remix).flac',
      );
      expect(file, isNotNull);
      if (file != null) {
        // The native side caches then releases the bytes per call, so a second
        // read must return the same data rather than null or a truncated buffer.
        expect(file.coverData, equals(file.coverData));
        file.close();
      }
    });
  });

  group('TagLib Metadata Modifying', () {
    late Directory tempDir;
    late File tempFile;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('taglib_test');
      final original = File('test/assets/01 TempleOS Hymn Risen (Remix).mp3');
      tempFile = File('${tempDir.path}/temp_test.mp3');
      original.copySync(tempFile.path);
    });

    tearDown(() {
      try {
        tempDir.deleteSync(recursive: true);
      } catch (e) {
        print('Failed to delete temp dir: $e');
      }
    });

    test('Write and read back metadata fields', () {
      final file = TagLibFile.open(tempFile.path);
      expect(file, isNotNull);

      file!.title = 'Modified Title FFI';
      file.artist = 'Modified Artist FFI';
      file.album = 'Modified Album FFI';
      file.genre = 'Electronic';
      file.comment = 'Test Comment for FFI';
      file.year = 2026;
      file.track = 12;

      final saved = file.save();
      expect(saved, isTrue);
      file.close();

      // Read back to verify
      final file2 = TagLibFile.open(tempFile.path);
      expect(file2, isNotNull);
      expect(file2!.title, equals('Modified Title FFI'));
      expect(file2.artist, equals('Modified Artist FFI'));
      expect(file2.album, equals('Modified Album FFI'));
      expect(file2.genre, equals('Electronic'));
      expect(file2.comment, equals('Test Comment for FFI'));
      expect(file2.year, equals(2026));
      expect(file2.track, equals(12));
      file2.close();
    });

    test('Write, read and remove cover art', () {
      final file = TagLibFile.open(tempFile.path);
      expect(file, isNotNull);

      final coverBytes = File('test/assets/cover.jpg').readAsBytesSync();
      
      // Write cover
      final success = file!.setCover(data: coverBytes, mimeType: 'image/jpeg');
      expect(success, isTrue);
      
      final saved = file.save();
      expect(saved, isTrue);
      file.close();

      // Read back
      final file2 = TagLibFile.open(tempFile.path);
      expect(file2, isNotNull);
      expect(file2!.hasCover, isTrue);
      expect(file2.coverMimeType, equals('image/jpeg'));
      
      final readBytes = file2.coverData;
      expect(readBytes, isNotNull);
      expect(readBytes!.length, equals(coverBytes.length));
      expect(readBytes[0], equals(coverBytes[0])); // Verify header bytes match

      // Remove cover
      final removeSuccess = file2.setCover(data: null);
      expect(removeSuccess, isTrue);
      final saved2 = file2.save();
      expect(saved2, isTrue);
      file2.close();

      // Check that cover is gone
      final file3 = TagLibFile.open(tempFile.path);
      expect(file3, isNotNull);
      expect(file3!.hasCover, isFalse);
      expect(file3.coverData, isNull);
      file3.close();
    });

    test('Write and read back multiple embedded pictures', () {
      final tempMultiPic = File('${tempDir.path}/temp_multi_pic.mp3');
      File('test/assets/01 TempleOS Hymn Risen (Remix).mp3').copySync(
        tempMultiPic.path,
      );

      final file = TagLibFile.open(tempMultiPic.path);
      expect(file, isNotNull);
      if (file != null) {
        final coverBytes = File('test/assets/cover.jpg').readAsBytesSync();
        final saved = file.setPictures([
          Picture(
            bytes: coverBytes,
            mimeType: 'image/jpeg',
            pictureType: 'Front Cover',
            description: 'front',
          ),
          Picture(
            bytes: coverBytes,
            mimeType: 'image/jpeg',
            pictureType: 'Back Cover',
            description: 'back',
          ),
        ]);
        expect(saved, isTrue);
        expect(file.save(), isTrue);
        file.close();

        final file2 = TagLibFile.open(tempMultiPic.path);
        expect(file2, isNotNull);
        if (file2 != null) {
          expect(file2.pictures.length, equals(2));
          expect(file2.pictures.first.pictureType, equals('Front Cover'));
          expect(file2.pictures.first.description, equals('front'));
          expect(file2.pictures.last.pictureType, equals('Back Cover'));
          expect(file2.pictures.last.description, equals('back'));
          file2.close();
        }
      }
    });

    test('Write and read back metadata fields for APE', () {
      final tempApe = File('${tempDir.path}/temp_test.ape');
      File('test/assets/01 TempleOS Hymn Risen (Remix).ape').copySync(tempApe.path);

      final file = TagLibFile.open(tempApe.path);
      expect(file, isNotNull);
      if (file != null) {
        expect(file.duration.inSeconds, equals(3));
        expect(file.sampleRate, equals(44100));

        file.title = 'APE Modified Title';
        file.artist = 'APE Modified Artist';
        file.album = 'APE Modified Album';

        final saved = file.save();
        expect(saved, isTrue);
        file.close();

        // Read back to verify
        final file2 = TagLibFile.open(tempApe.path);
        expect(file2, isNotNull);
        if (file2 != null) {
          expect(file2.title, equals('APE Modified Title'));
          expect(file2.artist, equals('APE Modified Artist'));
          expect(file2.album, equals('APE Modified Album'));
          file2.close();
        }
      }
    });

    test('Write and read back metadata fields for AIFF', () {
      final tempAiff = File('${tempDir.path}/temp_test.aiff');
      File('test/assets/01 TempleOS Hymn Risen (Remix).aiff').copySync(tempAiff.path);

      final file = TagLibFile.open(tempAiff.path);
      expect(file, isNotNull);
      if (file != null) {
        expect(file.duration.inSeconds, equals(3));
        expect(file.sampleRate, equals(44100));

        file.title = 'AIFF Modified Title';
        file.artist = 'AIFF Modified Artist';
        file.album = 'AIFF Modified Album';

        final saved = file.save();
        expect(saved, isTrue);
        file.close();

        // Read back to verify
        final file2 = TagLibFile.open(tempAiff.path);
        expect(file2, isNotNull);
        if (file2 != null) {
          expect(file2.title, equals('AIFF Modified Title'));
          expect(file2.artist, equals('AIFF Modified Artist'));
          expect(file2.album, equals('AIFF Modified Album'));
          file2.close();
        }
      }
    });

    test('Read, write and read back properties (PropertyMap)', () {
      final file = TagLibFile.open(tempFile.path);
      expect(file, isNotNull);

      // Read current properties
      final initialProps = file!.properties;
      expect(initialProps, isNotEmpty);
      expect(initialProps.containsKey(TagProperties.title), isTrue);

      // Set new properties
      final unsupported = file.setProperties({
        TagProperties.albumArtist: ['Custom Album Artist'],
        TagProperties.composer: ['Custom Composer'],
      });
      // MP3 should support ALBUMARTIST and COMPOSER via ID3v2
      expect(unsupported, isEmpty);

      final saved = file.save();
      expect(saved, isTrue);
      file.close();

      // Read back to verify
      final file2 = TagLibFile.open(tempFile.path);
      expect(file2, isNotNull);
      final newProps = file2!.properties;
      expect(newProps[TagProperties.albumArtist], equals(['Custom Album Artist']));
      expect(newProps[TagProperties.composer], equals(['Custom Composer']));
      file2.close();
    });

    test('Read, write and read back rating via properties and TagLibFile.rating', () {
      final tempFlac = File('${tempDir.path}/temp_test.flac');
      File('test/assets/01 TempleOS Hymn Risen (Remix).flac').copySync(tempFlac.path);

      final file = TagLibFile.open(tempFlac.path);
      expect(file, isNotNull);
      expect(file!.rating, equals(0)); // Initially unrated

      // Set rating as '4' (out of 5 stars)
      file.setProperties({
        TagProperties.rating: ['4'],
      });
      final saved = file.save();
      expect(saved, isTrue);
      file.close();

      // Re-open and verify file.rating returns 4
      final file2 = TagLibFile.open(tempFlac.path);
      expect(file2, isNotNull);
      expect(file2!.rating, equals(4));
      file2.close();

      // Test rating percentage '80' -> 4 stars
      final file3 = TagLibFile.open(tempFlac.path);
      file3!.setProperties({
        TagProperties.rating: ['80'],
      });
      file3.save();
      file3.close();

      final file4 = TagLibFile.open(tempFlac.path);
      expect(file4!.rating, equals(4));
      file4.close();

      // Test rating fractional '1.0' -> 5 stars
      final file5 = TagLibFile.open(tempFlac.path);
      file5!.setProperties({
        TagProperties.rating: ['1.0'],
      });
      file5.save();
      file5.close();

      final file6 = TagLibFile.open(tempFlac.path);
      expect(file6!.rating, equals(5));
      file6.close();

      // Test MP3 TXXX rating
      final mp3File = TagLibFile.open(tempFile.path);
      expect(mp3File, isNotNull);
      mp3File!.setProperties({
        TagProperties.rating: ['4/5'],
      });
      mp3File.save();
      mp3File.close();

      final mp3File2 = TagLibFile.open(tempFile.path);
      expect(mp3File2!.rating, equals(4));
      mp3File2.close();
    });

    test('Batch read with auto isolate count (readBatchAsync)', () async {
      final paths = [
        'test/assets/01 TempleOS Hymn Risen (Remix).mp3',
        'test/assets/01 TempleOS Hymn Risen (Remix).flac',
        'test/assets/01 TempleOS Hymn Risen (Remix).wav',
      ];
      final results = await TagLibFile.readBatchAsync(
        paths,
        isolateCount: 0, // Auto CPU cores
      );
      expect(results.length, equals(3));
      expect(results[0].title, equals('TempleOS Hymn Risen (Remix)'));
      expect(results[0].rating, equals(0));
      expect(results[1].title, equals('TempleOS Hymn Risen (Remix)'));
      expect(results[1].rating, equals(0));
      expect(results[2].title, equals('TempleOS Hymn Risen (Remix)'));
      expect(results[2].rating, equals(0));
    });

    test('Batch read with readCover enabled (readBatchAsync)', () async {
      final paths = [
        'test/assets/01 TempleOS Hymn Risen (Remix).mp3',
        'test/assets/01 TempleOS Hymn Risen (Remix).flac',
      ];
      final results = await TagLibFile.readBatchAsync(
        paths,
        readCover: true,
      );
      expect(results.length, equals(2));
      for (final res in results) {
        expect(res.success, isTrue);
        if (res.hasCover) {
          expect(res.coverData, isNotNull);
          expect(res.coverData!.isNotEmpty, isTrue);
        }
      }
    });
  });

  group('HTTP Range Streaming', () {
    late HttpServer server;
    int totalBytesServed = 0;
    int rangeRequestCount = 0;

    setUp(() async {
      totalBytesServed = 0;
      rangeRequestCount = 0;
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((HttpRequest request) async {
        final filePath = 'test/assets/01 TempleOS Hymn Risen (Remix).flac';
        final file = File(filePath);
        if (!file.existsSync()) {
          request.response.statusCode = HttpStatus.notFound;
          await request.response.close();
          return;
        }

        final fileLength = await file.length();
        final rangeHeader = request.headers.value('Range');

        if (rangeHeader != null && rangeHeader.startsWith('bytes=')) {
          rangeRequestCount++;
          final parts = rangeHeader.substring(6).split('-');
          final start = int.parse(parts[0]);
          final end = parts.length > 1 && parts[1].isNotEmpty
              ? int.parse(parts[1])
              : fileLength - 1;
          final clampedEnd = end.clamp(start, fileLength - 1);
          final length = clampedEnd - start + 1;

          final raf = await file.open();
          await raf.setPosition(start);
          final bytes = await raf.read(length);
          await raf.close();

          totalBytesServed += bytes.length;

          request.response.statusCode = HttpStatus.partialContent;
          request.response.headers.set(HttpHeaders.acceptRangesHeader, 'bytes');
          request.response.headers.set(
            HttpHeaders.contentRangeHeader,
            'bytes $start-$clampedEnd/$fileLength',
          );
          request.response.headers.contentLength = bytes.length;
          request.response.add(bytes);
          await request.response.close();
        } else {
          request.response.headers.set(HttpHeaders.acceptRangesHeader, 'bytes');
          request.response.headers.contentLength = fileLength;
          final bytes = await file.readAsBytes();
          totalBytesServed += bytes.length;
          request.response.add(bytes);
          await request.response.close();
        }
      });
    });

    tearDown(() async {
      await server.close(force: true);
    });

    test('Read metadata via HTTP Range requests without downloading full song', () async {
      final url = 'http://127.0.0.1:${server.port}/song.flac';
      final file = await TagLibFile.openUrlAsync(
        url,
        headers: {'Authorization': 'Bearer test-token'},
      );
      expect(file, isNotNull);
      if (file != null) {
        expect(file.title, equals('TempleOS Hymn Risen (Remix)'));
        expect(file.artist, equals('Terry A. Davis'));
        expect(file.duration.inSeconds, greaterThan(0));
        expect(file.format, equals('FLAC'));
        expect(file.isLossless, isTrue);
        file.close();
      }

      print('HTTP Range Requests count: $rangeRequestCount, Total bytes served: $totalBytesServed');
      expect(rangeRequestCount, greaterThan(0));
      expect(totalBytesServed, lessThan(300 * 1024));
    });

    test('readMetadataAsync reads metadata and cover off-isolate via HTTP Range requests', () async {
      final url = 'http://127.0.0.1:${server.port}/song.flac';
      final meta = await TagLibFile.readMetadataAsync(
        url,
        headers: {'Authorization': 'Bearer test-token'},
        readCover: true,
      );
      expect(meta, isNotNull);
      if (meta != null) {
        expect(meta.success, isTrue);
        expect(meta.title, equals('TempleOS Hymn Risen (Remix)'));
        expect(meta.artist, equals('Terry A. Davis'));
        expect(meta.duration.inSeconds, greaterThan(0));
      }
    });

    test('readMetadataAsync reads local file metadata and cover', () async {
      final meta = await TagLibFile.readMetadataAsync(
        'test/assets/01 TempleOS Hymn Risen (Remix).mp3',
        readCover: true,
      );
      expect(meta, isNotNull);
      if (meta != null) {
        expect(meta.success, isTrue);
        expect(meta.title, isNotEmpty);
        expect(meta.artist, isNotEmpty);
        expect(meta.duration.inSeconds, greaterThan(0));
      }
    });
  });

  group('Concurrent Read-Only Open', () {
    test('simultaneous TagLibFile.open(readOnly: true) handles succeed on M4A and MP3', () {
      for (final asset in const [
        'test/assets/01 TempleOS Hymn Risen (Remix).m4a',
        'test/assets/01 TempleOS Hymn Risen (Remix).mp3',
      ]) {
        final first = TagLibFile.open(asset, readOnly: true);
        final second = TagLibFile.open(asset, readOnly: true);
        expect(first, isNotNull, reason: 'first read-only handle failed for $asset');
        expect(second, isNotNull, reason: 'second concurrent read-only handle failed for $asset');
        try {
          expect(first!.title, isNotEmpty);
          expect(second!.title, equals(first.title));
          expect(second.hasCover, equals(first.hasCover));
          expect(second.pictures.length, equals(first.pictures.length));
        } finally {
          first?.close();
          second?.close();
        }
      }
    });

    test('concurrent TagLibFile.openAsync(writeAccess: false) calls succeed simultaneously', () async {
      const asset = 'test/assets/01 TempleOS Hymn Risen (Remix).m4a';
      final results = await Future.wait([
        TagLibFile.openAsync(asset),
        TagLibFile.openAsync(asset),
        TagLibFile.openAsync(asset),
      ]);
      try {
        for (final file in results) {
          expect(file, isNotNull);
          expect(file!.title, isNotEmpty);
        }
      } finally {
        for (final file in results) {
          file?.close();
        }
      }
    });

    test('save() returns false on readOnly: true and succeeds on writable handle', () {
      final tempDir = Directory.systemTemp.createTempSync('taglib_ro_test_');
      try {
        final tempFile = File('${tempDir.path}/copy.m4a');
        File('test/assets/01 TempleOS Hymn Risen (Remix).m4a').copySync(tempFile.path);

        final roFile = TagLibFile.open(tempFile.path, readOnly: true);
        expect(roFile, isNotNull);
        try {
          roFile!.title = 'Should Not Save';
          expect(roFile.save(), isFalse);
        } finally {
          roFile?.close();
        }

        final rwFile = TagLibFile.open(tempFile.path, readOnly: false);
        expect(rwFile, isNotNull);
        try {
          rwFile!.title = 'Saved Title';
          expect(rwFile.save(), isTrue);
        } finally {
          rwFile?.close();
        }

        final verify = TagLibFile.open(tempFile.path, readOnly: true);
        expect(verify, isNotNull);
        try {
          expect(verify!.title, equals('Saved Title'));
        } finally {
          verify?.close();
        }
      } finally {
        tempDir.deleteSync(recursive: true);
      }
    });
  });
}
