import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app/app_theme.dart';

class FlowerImage extends StatelessWidget {
  const FlowerImage({
    super.key,
    required this.imageName,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
  });

  final String? imageName;
  final BoxFit fit;
  final double? width;
  final double? height;

  static final Future<Map<String, String>> _assets = _loadAssets();

  @override
  Widget build(BuildContext context) {
    final name = imageName;
    if (name == null || name.isEmpty) return _placeholder();

    return FutureBuilder<Map<String, String>>(
      future: _assets,
      builder: (context, snapshot) {
        final assetPath = snapshot.data?[name];
        if (assetPath == null) return _placeholder();
        return Image.asset(
          assetPath,
          width: width,
          height: height,
          fit: fit,
          errorBuilder: (_, _, _) => _placeholder(),
        );
      },
    );
  }

  Widget _placeholder() => Container(
    width: width,
    height: height,
    color: AppColors.illustration,
    alignment: Alignment.center,
    child: const Icon(
      Icons.local_florist_rounded,
      size: 52,
      color: AppColors.plant,
    ),
  );

  static Future<Map<String, String>> _loadAssets() async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    return {
      for (final asset in manifest.listAssets().where(
        (path) => path.startsWith('assets/gallery/flowers/'),
      ))
        asset.split('/').last: asset,
    };
  }
}
