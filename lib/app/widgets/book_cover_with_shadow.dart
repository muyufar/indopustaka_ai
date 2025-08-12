import 'package:flutter/material.dart';
import 'package:palette_generator/palette_generator.dart';

class BookCoverWithShadow extends StatefulWidget {
  final String imageUrl;
  final double width;
  final double height;

  const BookCoverWithShadow({
    Key? key,
    required this.imageUrl,
    required this.width,
    required this.height,
  }) : super(key: key);

  @override
  State<BookCoverWithShadow> createState() => _BookCoverWithShadowState();
}

class _BookCoverWithShadowState extends State<BookCoverWithShadow> {
  Color? _dominantColor;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDominantColor();
  }

  Future<void> _loadDominantColor() async {
    try {
      final palette = await PaletteGenerator.fromImageProvider(
        NetworkImage(widget.imageUrl),
      );
      if (mounted) {
        setState(() {
          _dominantColor = palette.dominantColor?.color;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Shadow
        if (_dominantColor != null)
          Positioned(
            left: 8,
            right: 8,
            bottom: 0,
            child: Container(
              height: 8,
              decoration: BoxDecoration(
                color: _dominantColor!.withOpacity(0.3),
                borderRadius: BorderRadius.circular(4),
                boxShadow: [
                  BoxShadow(
                    color: _dominantColor!.withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
            ),
          ),
        // Book cover
        Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: _isLoading
                ? Container(
                    color: Colors.grey[200],
                    child: const Center(
                      child: CircularProgressIndicator(),
                    ),
                  )
                : Image.network(
                    widget.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey[200],
                        child: const Icon(
                          Icons.book,
                          size: 32,
                          color: Colors.grey,
                        ),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }
}
