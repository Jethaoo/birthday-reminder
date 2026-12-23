import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../core/providers.dart';

/// A person's photo, or their initials.
class PersonAvatar extends StatelessWidget {
  const PersonAvatar({
    super.key,
    required this.initials,
    this.size = 48,
    this.photoUrl,
    this.background,
    this.foreground,
  });

  final String initials;
  final double size;
  final String? photoUrl;

  /// The colours behind and of the initials, when the default would not stand out.
  final Color? background;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final palette = paletteOf(context);
    final initialsAvatar = _Initials(
      initials: initials,
      size: size,
      background: background ?? palette.tint,
      foreground: foreground ?? palette.textPrimary,
    );

    if (photoUrl != null && photoUrl!.isNotEmpty) {
      return ClipOval(
        child: SizedBox(
          width: size,
          height: size,
          child: AuthenticatedPhoto(
            relativeUrl: photoUrl!,
            fallback: initialsAvatar,
          ),
        ),
      );
    }

    return initialsAvatar;
  }
}

class _Initials extends StatelessWidget {
  const _Initials({
    required this.initials,
    required this.size,
    required this.background,
    required this.foreground,
  });

  final String initials;
  final double size;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: background, shape: BoxShape.circle),
      child: Text(
        initials,
        textScaler: TextScaler.noScaling,
        style: TextStyle(
          fontFamily: AppFonts.body,
          color: foreground,
          fontWeight: FontWeight.w700,
          fontSize: size * 0.36,
        ),
      ),
    );
  }
}

/// Loads a private photo with the bearer token, falling back to initials.
class AuthenticatedPhoto extends ConsumerStatefulWidget {
  const AuthenticatedPhoto({super.key, required this.relativeUrl, required this.fallback});

  final String relativeUrl;
  final Widget fallback;

  @override
  ConsumerState<AuthenticatedPhoto> createState() => _AuthenticatedPhotoState();
}

class _AuthenticatedPhotoState extends ConsumerState<AuthenticatedPhoto> {
  late Future<Uint8List> _future;

  @override
  void initState() {
    super.initState();
    _future = ref.read(apiProvider).photoBytes(widget.relativeUrl);
  }

  @override
  void didUpdateWidget(covariant AuthenticatedPhoto oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.relativeUrl != widget.relativeUrl) {
      _future = ref.read(apiProvider).photoBytes(widget.relativeUrl);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List>(
      future: _future,
      builder: (context, snapshot) {
        final bytes = snapshot.data;
        if (bytes == null || bytes.isEmpty) return widget.fallback;
        return Image.memory(bytes, fit: BoxFit.cover, width: double.infinity, height: double.infinity);
      },
    );
  }
}
