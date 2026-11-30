import 'dart:async';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repforge/data/images/image_caches.dart';
import 'package:repforge/features/library/data/exercise_images.dart';

class FakeResponse implements FileServiceResponse {
  @override
  Stream<List<int>> get content => Stream.value([1, 2, 3]);
  @override
  int? get contentLength => 3;
  @override
  int get statusCode => 200;
  // Stale at once, as a server with no-cache.
  @override
  DateTime get validTill => DateTime.now();
  @override
  String? get eTag => null;
  @override
  String get fileExtension => '.jpg';
}

class FakeService extends FileService {
  var calls = 0;
  var offline = false;
  Completer<void>? hold;

  @override
  Future<FileServiceResponse> get(
    String url, {
    Map<String, String>? headers,
  }) async {
    calls++;
    await hold?.future;
    if (offline) throw const SocketException('offline');
    return FakeResponse();
  }
}

const url = 'https://x/p.jpg';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // The caches' folder comes from the platform.
  const channel = MethodChannel('plugins.flutter.io/path_provider');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late Directory dir;
  setUpAll(() {
    dir = Directory.systemTemp.createTempSync('rf_img');
    messenger.setMockMethodCallHandler(channel, (_) async => dir.path);
  });
  tearDownAll(() async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    messenger.setMockMethodCallHandler(channel, null);
    dir.deleteSync(recursive: true);
  });

  List<File> filesOf(String key) {
    final d = Directory('${dir.path}/$key');
    return d.existsSync()
        ? d.listSync(recursive: true).whereType<File>().toList()
        : const [];
  }

  // The index is written a moment after the file.
  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 200));

  group('IMG-01 loading', () {
    test('AC1 nothing loads a network image outside the caches', () {
      final direct = RegExp(
        r'\bNetworkImage\b|Image\.network\b|FadeInImage|SvgNetworkLoader|'
        r'CachedNetworkImage(Provider)?\b|SvgPicture\.network\b',
      );
      final found = [
        for (final f in Directory('lib').listSync(recursive: true))
          if (f is File && f.path.endsWith('.dart'))
            if (!f.path.endsWith('image_caches.dart') &&
                direct.hasMatch(f.readAsStringSync()))
              f.path,
      ];
      expect(found, isEmpty);
    });

    test('AC2 AC3 each loader uses its own cache', () {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      final exercise =
          c.read(exerciseImageProvider)('A/0.jpg')
              as CachedNetworkImageProvider;
      final account =
          c.read(accountImageProvider)(url) as CachedNetworkImageProvider;
      expect(exercise.cacheManager, same(exerciseImages));
      expect(exercise.url, exerciseImageUrl('A/0.jpg').toString());
      expect(account.cacheManager, same(accountImages.manager));
    });

    test('AC2 the exercise cache holds the whole catalog for a year', () {
      final pictures = RegExp(
        r'/\d+\.jpg',
      ).allMatches(File('assets/exercises/seed.json').readAsStringSync());
      expect(pictures.length, greaterThan(1000));
      expect(
        exerciseImages.config.maxNrOfCacheObjects,
        greaterThan(pictures.length),
      );
      expect(exerciseImages.config.stalePeriod, const Duration(days: 365));
    });

    test('AC2 NFR-10 a kept picture is never asked for again', () async {
      final service = FakeService();
      final cache = exerciseCache('ex_once', service: service);
      await cache.getSingleFile(url);
      await settle();
      await cache.getSingleFile(url);
      await settle();
      expect(service.calls, 1);
    });

    test('AC2 a kept picture shows offline after a restart', () async {
      await exerciseCache('ex_off', service: FakeService()).getSingleFile(url);
      await settle();
      final again = exerciseCache(
        'ex_off',
        service: FakeService()..offline = true,
      );
      expect((await again.getSingleFile(url)).existsSync(), isTrue);
    });

    test('AC3 the account photo shows offline after a restart', () async {
      final first = AccountImages('ac_off', service: FakeService());
      await first.manager.getSingleFile(url);
      await settle();
      final again = AccountImages(
        'ac_off',
        service: FakeService()..offline = true,
      );
      // As the image provider reads it: the kept file, then a failed refresh.
      final got = await again.manager.getFileStream(url).toList();
      expect(got.whereType<FileInfo>().single.file.existsSync(), isTrue);
    });
  });

  group('IMG-01 clearing', () {
    test('AC4 files and index go; another cache stays', () async {
      final account = AccountImages('ac_clear', service: FakeService());
      final catalog = exerciseCache('ex_stay', service: FakeService());
      await account.manager.getSingleFile(url);
      await catalog.getSingleFile(url);
      await settle();
      expect(filesOf('ac_clear'), hasLength(1));
      expect(
        File(indexPath(dir, 'ac_clear')).readAsStringSync(),
        contains(url),
        reason: 'the index is in the cache folder, which is not backed up',
      );
      await account.clear();
      await settle();
      expect(filesOf('ac_clear'), isEmpty);
      final index = File(indexPath(dir, 'ac_clear'));
      expect(
        !index.existsSync() || !index.readAsStringSync().contains(url),
        isTrue,
      );
      expect(filesOf('ex_stay'), hasLength(1));
    });

    test('AC4 a download in flight never reaches the phone', () async {
      final service = FakeService()..hold = Completer();
      final account = AccountImages('ac_flight', service: service);
      final load = account.manager.getSingleFile(url);
      final failed = expectLater(load, throwsStateError);
      await settle();
      await account.clear();
      service.hold!.complete();
      await failed;
      await settle();
      expect(filesOf('ac_flight'), isEmpty);
    });

    test('AC4 a file with no index row is removed too', () async {
      final account = AccountImages('ac_orphan', service: FakeService());
      await account.manager.getSingleFile(url);
      File('${dir.path}/ac_orphan/left.jpg').writeAsBytesSync([1]);
      await account.clear();
      expect(filesOf('ac_orphan'), isEmpty);
    });

    test('AC4 the next account can load its photo', () async {
      final account = AccountImages('ac_next', service: FakeService());
      await account.manager.getSingleFile(url);
      await settle();
      await account.clear();
      final file = await account.manager.getSingleFile('https://x/q.jpg');
      expect(file.existsSync(), isTrue);
    });

    test('AC4 decoded copies in memory go', () async {
      final account = AccountImages('ac_mem', service: FakeService());
      final memory = PaintingBinding.instance.imageCache;
      MemoryImage(Uint8List.fromList([1]))
          .resolve(ImageConfiguration.empty)
          .addListener(ImageStreamListener((_, _) {}, onError: (_, _) {}));
      expect(memory.liveImageCount, greaterThan(0));
      await account.clear();
      expect(memory.liveImageCount + memory.pendingImageCount, 0);
    });
  });
}
