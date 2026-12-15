import 'dart:io';

import 'package:budgetti/core/settings_rules.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:flutter/material.dart';

/// The disc that stands for the owner: the picture at [imagePath] if the file is
/// there, else the first letter of [name] on the dark face. [camera] adds the
/// amber mark of a picture that can be changed, and [busy] a veil while one is
/// being saved.
class AvatarDisc extends StatelessWidget {
  const AvatarDisc({
    super.key,
    required this.name,
    this.imagePath,
    this.size = 52,
    this.camera = false,
    this.busy = false,
  });

  final String name;
  final String? imagePath;
  final double size;
  final bool camera;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final path = imagePath;
    final hasImage = path != null && File(path).existsSync();
    // the board's badge: 44 on the 128 disc, on its rim at the lower right
    final badge = size * 0.34;
    return SizedBox.square(
      dimension: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: ClipOval(
              child: hasImage
                  ? Image.file(File(path), fit: BoxFit.cover)
                  : ColoredBox(
                      color: t.inverseFace,
                      child: Center(
                        child: Text(
                          avatarInitial(name),
                          style: StrumentoText.name.copyWith(
                            fontSize: size * 0.42,
                            fontWeight: FontWeight.w600,
                            color: t.inverseText,
                          ),
                        ),
                      ),
                    ),
            ),
          ),
          if (busy)
            Positioned.fill(
              child: ClipOval(
                child: ColoredBox(
                  color: t.ink.withValues(alpha: 0.5),
                  child: const Center(
                    child: SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                ),
              ),
            ),
          if (camera)
            Positioned(
              right: -size * 0.016,
              bottom: 0,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: t.amber,
                  shape: BoxShape.circle,
                  border: Border.all(color: t.screen, width: 3),
                ),
                child: SizedBox.square(
                  dimension: badge,
                  child: Icon(
                    Icons.photo_camera_outlined,
                    size: badge * 0.4,
                    color: t.onAmber,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
