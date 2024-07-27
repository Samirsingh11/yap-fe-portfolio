import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
// ignore: depend_on_referenced_packages
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:yap/utils/constants.dart';
import 'package:yap/utils/custom_bloc_observer.dart';
import 'package:yap/utils/generics.dart';
import 'package:yap/widgets/custom_cached_network_image.dart';
import 'package:yap/widgets/custom_loader.dart';

class EmojiBuilder extends StatefulWidget {
  static const _id = 'EmojiBuilder';

  EmojiBuilder({
    super.key,
    required String emoji,
    this.height,
  }) : emoji = emoji.trim();

  final String emoji;
  final double? height;

  static const _folderName = 'emojis';

  static final _cachedEmojis = <String, File Function()>{};
  static final _cacheFutures = <String, Future<File>>{};

  static Future<Directory> _getFolder() async {
    final tempDir = await getApplicationDocumentsDirectory();
    final folder = path.join(tempDir.path, _folderName);

    return Directory(folder);
  }

  static Future<void> initialize() async {
    final dir = await _getFolder();

    if (!(await dir.exists())) await dir.create();

    final files = await dir.list().toList();
    for (final file in files) {
      if (file is File) {
        final fileName = path.basename(file.path);
        final emoji = fileName.split('.').first;
        _cachedEmojis[emoji] = () => file;
      }
    }

    // log<EmojiBuilder>(msg: 'Initialized with ${_cachedEmojis.length} emojis');
  }

  static Future<File> cacheEmoji(BuildContext context, String emoji) async {
    emoji = emoji.trim();

    Future<File> cache(String emoji) async {
      // Uncomment for logging
      // log<EmojiBuilder>(msg: 'Caching emoji $emoji');

      final emojiCache = await imageFromWidget(
        context,
        Text(
          emoji,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 100), // Adjust size as needed
        ),
        fileName: '$_folderName/$emoji.png',
      );

      _cachedEmojis[emoji] = () => emojiCache;
      _cacheFutures.remove(emoji);

      // Uncomment for logging
      // log<EmojiBuilder>(
      //   msg: 'Cached emoji $emoji! (${_cacheFutures.length} left)',
      // );

      return _cachedEmojis[emoji]!();
    }

    // Check if the emoji is already cached
    if (_cachedEmojis.containsKey(emoji)) {
      return _cachedEmojis[emoji]!();
    }

    // Check if a future for caching this emoji is already in progress
    if (!_cacheFutures.containsKey(emoji)) {
      _cacheFutures[emoji] = cache(emoji);
    }

    // Wait for the future to complete and return the cached emoji
    return await _cacheFutures[emoji]!;
  }

  static Future<void> clearCache() async {
    final dir = await _getFolder();
    if (await dir.exists()) await dir.delete(recursive: true);
  }

  static File? getCachedEmoji(String emoji) {
    emoji = emoji.trim();

    File? file = _cachedEmojis[emoji]?.call();

    if (file != null) {
      if (!file.existsSync()) {
        file = null;
        _cachedEmojis.remove(emoji);
      }
    }

    return file;
  }

  @override
  State<EmojiBuilder> createState() => _EmojiBuilderState();
}

class _EmojiBuilderState extends State<EmojiBuilder> {
  @override
  void setState(VoidCallback fn) {
    if (mounted) super.setState(fn);
  }

  late bool _isLoading;
  Uint8List? _emojiData;

  @override
  void initState() {
    final cached = EmojiBuilder.getCachedEmoji(widget.emoji);
    _isLoading = cached == null;

    (() async {
      if (cached != null) {
        try {
          _emojiData = cached.readAsBytesSync();
        } catch (e, s) {
          handleError(
            e,
            stackTrace: s,
            id: '${EmojiBuilder._id}.initState',
            showSnackBar: false,
          );
        }
      } else {
        await Future.delayed(Duration.zero);

        if (!mounted) return;
        try {
          final file = await EmojiBuilder.cacheEmoji(context, widget.emoji);
          _emojiData = await file.readAsBytes();
        } catch (e, s) {
          handleError(
            e,
            stackTrace: s,
            id: '${EmojiBuilder._id}.initState',
            showSnackBar: false,
          );
        }

        if (mounted) {
          _isLoading = false;
          setState(() {});
        }
      }
    })();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const CustomLoader();
    } else {
      final height = widget.height ?? 100.r;

      final errorWidget = CustomCachedNetworkImage(
        url: Constants.smileEmojiUrl,
        isCircle: true,
        height: height,
      );

      if (_emojiData == null) return errorWidget;

      return Padding(
        padding: EdgeInsets.only(left: Platform.isIOS ? height / 5 : 0),
        child: Image.memory(
          _emojiData!,
          height: height,
          fit: BoxFit.cover,
          alignment: Alignment.center,
          errorBuilder: (_, __, ___) => errorWidget,
        ),
      );
    }
  }
}
