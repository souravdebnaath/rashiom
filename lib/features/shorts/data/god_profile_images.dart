import 'package:flutter/material.dart';

/// God profile avatars for Bhakti feed/shorts.
class GodProfileImages {
  GodProfileImages._();

  /// Public profile images used by Namami wallpapers + deity fallbacks.
  static String urlFor(String deity) {
    final key = deity.trim().toLowerCase();
    if (key.contains('mahadev') || key.contains('shiv')) {
      return 'https://images.unsplash.com/photo-1564507592333-c60657eea523?w=256&h=256&fit=crop&auto=format';
    }
    if (key.contains('krishna') || key.contains('radha')) {
      return 'https://images.unsplash.com/photo-1609137144817-9d0f77404db6?w=256&h=256&fit=crop&auto=format';
    }
    if (key.contains('ganesh')) {
      return 'https://images.unsplash.com/photo-1570168007204-dfb528c6958f?w=256&h=256&fit=crop&auto=format';
    }
    if (key.contains('hanuman')) {
      return 'https://images.unsplash.com/photo-1582510003544-4d00b7f39c5a?w=256&h=256&fit=crop&auto=format';
    }
    if (key.contains('durga') || key.contains('maa')) {
      return 'https://images.unsplash.com/photo-1604608677516-871c7b0f0b8b?w=256&h=256&fit=crop&auto=format';
    }
    if (key.contains('ram')) {
      return 'https://images.unsplash.com/photo-1609137144817-9d0f77404db6?w=256&h=256&fit=crop&auto=format';
    }
    return 'https://images.unsplash.com/photo-1564507592333-c60657eea523?w=256&h=256&fit=crop&auto=format';
  }

  static Color accentFor(String deity) {
    final key = deity.trim().toLowerCase();
    if (key.contains('mahadev') || key.contains('shiv')) {
      return const Color(0xFF1E3A8A);
    }
    if (key.contains('krishna') || key.contains('radha')) {
      return const Color(0xFF0F766E);
    }
    if (key.contains('ganesh')) {
      return const Color(0xFFB45309);
    }
    if (key.contains('hanuman')) {
      return const Color(0xFFC2410C);
    }
    if (key.contains('durga') || key.contains('maa')) {
      return const Color(0xFFBE185D);
    }
    if (key.contains('ram')) {
      return const Color(0xFF7C3AED);
    }
    return const Color(0xFF7A2EE6);
  }

  static String symbolFor(String deity) {
    final key = deity.trim().toLowerCase();
    if (key.contains('mahadev') || key.contains('shiv')) return 'ॐ';
    if (key.contains('krishna') || key.contains('radha')) return '🦚';
    if (key.contains('ganesh')) return '🙏';
    if (key.contains('hanuman')) return '💪';
    if (key.contains('durga') || key.contains('maa')) return '🌺';
    if (key.contains('ram')) return '🏹';
    return 'ॐ';
  }
}

class GodProfileAvatar extends StatelessWidget {
  final String deity;
  final double size;

  const GodProfileAvatar({super.key, required this.deity, this.size = 44});

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: SizedBox(
        width: size,
        height: size,
        child: Image.network(
          GodProfileImages.urlFor(deity),
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _GodProfileFallback(deity: deity),
        ),
      ),
    );
  }
}

class _GodProfileFallback extends StatelessWidget {
  final String deity;

  const _GodProfileFallback({required this.deity});

  @override
  Widget build(BuildContext context) {
    final color = GodProfileImages.accentFor(deity);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color.withValues(alpha: .95), color.withValues(alpha: .65)],
        ),
      ),
      child: Center(
        child: Text(
          GodProfileImages.symbolFor(deity),
          style: const TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}
