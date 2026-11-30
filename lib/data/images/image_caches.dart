import 'dart:io';
import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'image_caches.g.dart';

typedef ImageLoader = ImageProvider Function(String url);

const imageKeep = Duration(days: 365);
const exerciseCacheLimit = 4000;

// IMG-01. Two caches, so sign-out can clear the account's without losing the
// catalog's. The package default (200 files, 30 days) drops pictures that
// EXL-02 AC6 promises to keep.
final exerciseImages = exerciseCache('rf_exercise_images');
final accountImages = AccountImages('rf_account_images');

@visibleForTesting
CacheManager exerciseCache(String key, {FileService? service}) => CacheManager(
  Config(
    key,
    stalePeriod: imageKeep,
    maxNrOfCacheObjects: exerciseCacheLimit,
    repo: TempIndex(key),
    fileService: PinnedFileService(service ?? HttpFileService()),
  ),
);

// AC2; tests override it.
@Riverpod(keepAlive: true)
ImageLoader catalogImage(Ref ref) =>
    (url) => CachedNetworkImageProvider(url, cacheManager: exerciseImages);

// AC3; tests override it.
@Riverpod(keepAlive: true)
ImageLoader accountImage(Ref ref) =>
    (url) =>
        CachedNetworkImageProvider(url, cacheManager: accountImages.manager);

// AC4.
Future<void> clearAccountImages() => accountImages.clear();

class AccountImages {
  AccountImages(String key, {FileService? service})
    : this._(key, RevocableFileService(service ?? HttpFileService()));

  AccountImages._(this._key, this._service)
    : manager = CacheManager(
        Config(
          _key,
          stalePeriod: imageKeep,
          maxNrOfCacheObjects: 10,
          repo: TempIndex(_key),
          fileService: _service,
        ),
      );

  final String _key;
  final RevocableFileService _service;
  final CacheManager manager;

  // The package deletes only indexed files and lets downloads finish, so
  // those are refused and the folder goes too. Memory last: until the disk
  // is clean a mounted avatar could read the photo back.
  Future<void> clear() async {
    _service.revoke();
    try {
      await manager.emptyCache();
    } finally {
      try {
        final tmp = await getTemporaryDirectory();
        final dir = Directory('${tmp.path}/$_key');
        if (dir.existsSync()) await dir.delete(recursive: true);
        final index = File(indexPath(tmp, _key));
        if (index.existsSync()) await index.delete();
      } finally {
        PaintingBinding.instance.imageCache
          ..clear()
          ..clearLiveImages();
      }
    }
  }
}

@visibleForTesting
String indexPath(Directory tmp, String key) => '${tmp.path}/$key.json';

// The index holds picture URLs. The default place is backed up by the phone;
// the cache folder isn't (NFR-05).
class TempIndex extends JsonCacheInfoRepository {
  TempIndex(this._key);

  final String _key;

  @override
  Future<bool> open() async {
    path ??= indexPath(await getTemporaryDirectory(), _key);
    return super.open();
  }
}

// Catalog pictures are pinned to a commit and never change, so a kept one is
// not asked for again, nor dropped if its source goes (EXL-02 AC6, NFR-10).
class PinnedFileService extends FileService {
  PinnedFileService(this._inner);

  final FileService _inner;

  @override
  Future<FileServiceResponse> get(
    String url, {
    Map<String, String>? headers,
  }) async {
    final r = await _inner.get(url, headers: headers);
    return _Response(
      r,
      content: r.content,
      validTill: DateTime.now().add(imageKeep),
    );
  }
}

// Downloads started before [revoke] fail instead of reaching the disk.
class RevocableFileService extends FileService {
  RevocableFileService(this._inner);

  final FileService _inner;
  var _generation = 0;

  void revoke() => _generation++;

  @override
  Future<FileServiceResponse> get(
    String url, {
    Map<String, String>? headers,
  }) async {
    final started = _generation;
    void check() {
      if (_generation != started) {
        throw StateError('account images were cleared');
      }
    }

    final r = await _inner.get(url, headers: headers);
    // Whole, so nothing is written until the download is complete. A profile
    // photo is small.
    final bytes = BytesBuilder();
    await r.content.forEach(bytes.add);
    check();
    return _Response(
      r,
      content: () async* {
        check();
        yield bytes.takeBytes();
      }(),
      validTill: r.validTill,
    );
  }
}

class _Response implements FileServiceResponse {
  _Response(this._inner, {required this.content, required this.validTill});

  final FileServiceResponse _inner;

  @override
  final Stream<List<int>> content;

  @override
  final DateTime validTill;

  @override
  int? get contentLength => _inner.contentLength;

  @override
  int get statusCode => _inner.statusCode;

  @override
  String? get eTag => _inner.eTag;

  @override
  String get fileExtension => _inner.fileExtension;
}
