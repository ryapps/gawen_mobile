import 'package:material_ui/material_ui.dart';

import 'gawen_image.dart';

class GawenEmployeeAvatar extends StatelessWidget {
  const GawenEmployeeAvatar({
    required this.employeeId,
    required this.name,
    required this.imageUrl,
    this.size = 40,
    super.key,
  });

  final String employeeId;
  final String name;
  final String? imageUrl;
  final double size;

  static const _colors = [
    (Color(0xFFE1ECD9), Color(0xFF536B47)),
    (Color(0xFFF3E0CE), Color(0xFF9D6842)),
    (Color(0xFFECE1F5), Color(0xFF785394)),
    (Color(0xFFDCEEF3), Color(0xFF467786)),
    (Color(0xFFF4E4C9), Color(0xFF927039)),
  ];

  @override
  Widget build(BuildContext context) {
    final color = _colors[_stableColorIndex(employeeId)];
    final initials = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part.characters.first.toUpperCase())
        .join();
    final image = imageUrl?.trim();

    return SizedBox.square(
      dimension: size,
      child: ClipOval(
        child: Stack(
          fit: StackFit.expand,
          children: [
            CircleAvatar(
              radius: size / 2,
              backgroundColor: color.$1,
              child: Text(
                initials.isEmpty ? '?' : initials,
                style: TextStyle(
                  color: color.$2,
                  fontSize: size * 0.28,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (image != null && image.isNotEmpty)
              GawenImage(
                source: image,
                width: size,
                height: size,
                fit: BoxFit.cover,
                assetFallback: null,
              ),
          ],
        ),
      ),
    );
  }

  static int _stableColorIndex(String employeeId) {
    var hash = 0;
    for (final codeUnit in employeeId.codeUnits) {
      hash = (hash * 31 + codeUnit) & 0x7FFFFFFF;
    }
    return hash % _colors.length;
  }
}
