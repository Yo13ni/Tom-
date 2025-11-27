// lib/widgets/cat_image_card.dart
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/cat_model.dart';

class CatImageCard extends StatelessWidget {
  final CatImage catImage;
  final VoidCallback onImageTap;

  const CatImageCard({
    Key? key,
    required this.catImage,
    required this.onImageTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(4),
      child: InkWell(
        onTap: onImageTap,
        child: CachedNetworkImage(
          imageUrl: catImage.url,
          fit: BoxFit.cover,
          placeholder: (context, url) => Container(
            color: Colors.grey[900],
            child: const Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),
          ),
          errorWidget: (context, url, error) => Container(
            color: Colors.grey[900],
            child: const Center(
              child: Icon(Icons.error, color: Colors.red, size: 30),
            ),
          ),
        ),
      ),
    );
  }
}