import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class SingersImageWidget extends StatelessWidget {
  const SingersImageWidget({super.key, required this.imgFileSource});

  final String imgFileSource;

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      imageUrl: imgFileSource,
      imageBuilder: (context, imageProvider) => Container(
        height: MediaQuery.of(context).size.width / 8,
        width: MediaQuery.of(context).size.width / 8,
        decoration: BoxDecoration(
            shape: BoxShape.circle,
            image: DecorationImage(
                image: NetworkImage(imgFileSource),
                fit: BoxFit.fill
            )
        ),
      ),
      errorWidget: (context, url, error) => Icon(Icons.error),
    );
  }
}
