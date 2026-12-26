import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

/// Retry failed image requests without replacing the character list.
class CharacterImage extends StatefulWidget {
  final String url;
  final double? width, height;
  const CharacterImage({super.key, required this.url, this.width, this.height});
  @override
  State<CharacterImage> createState() => _CharacterImageState();
}

class _CharacterImageState extends State<CharacterImage> {
  int attempt = 0;
  @override
  void didUpdateWidget(covariant CharacterImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) attempt = 0;
  }
  @override
  Widget build(BuildContext context) => CachedNetworkImage(
    key: ValueKey('${widget.url}:$attempt'),
    imageUrl: widget.url, width: widget.width, height: widget.height,
    fit: BoxFit.cover,
    placeholder: (_, __) => SizedBox(width: widget.width, height: widget.height,
      child: const Center(child: CircularProgressIndicator())),
    errorWidget: (_, url, error) => SizedBox(width: widget.width, height: widget.height,
      child: Center(child: IconButton(
        tooltip: 'Повторить загрузку фото',
        icon: const Icon(Icons.refresh),
        onPressed: () => setState(() => attempt++),
      ))),
  );
}
