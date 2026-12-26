import 'package:material_ui/material_ui.dart';

import '../motion/pressable.dart';
import '../theme/tokens.dart';

String readableSize(String? raw) {
  final bytes = int.tryParse(raw ?? '') ?? 0;
  if (bytes <= 0) return '';
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)} KB';
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}

({IconData icon, Color color}) fileLook(String? ext, AppTokens t) {
  switch ((ext ?? '').toLowerCase()) {
    case 'pdf':
      return (icon: Icons.picture_as_pdf_rounded, color: const Color(0xFFDC4F5C));
    case 'doc':
    case 'docx':
      return (icon: Icons.description_rounded, color: const Color(0xFF3E7BD6));
    case 'xls':
    case 'xlsx':
    case 'csv':
      return (icon: Icons.table_chart_rounded, color: const Color(0xFF2E9E78));
    case 'zip':
    case 'rar':
      return (icon: Icons.folder_zip_rounded, color: const Color(0xFFB0804E));
    case 'mp3':
    case 'wav':
    case 'm4a':
      return (icon: Icons.graphic_eq_rounded, color: t.accent2);
    case 'mp4':
    case 'mov':
      return (icon: Icons.movie_rounded, color: t.accent);
    default:
      return (icon: Icons.insert_drive_file_rounded, color: t.inkSoft);
  }
}

/// An attachment row: coloured file badge, name and size.
class FileTile extends StatelessWidget {
  const FileTile({super.key, required this.name, this.ext, this.size, this.onTap, this.dense = false});
  final String name;
  final String? ext;
  final String? size;
  final VoidCallback? onTap;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final look = fileLook(ext, t);
    final s = readableSize(size);
    return Pressable(
      onTap: onTap,
      pressedScale: 0.98,
      child: Container(
        padding: EdgeInsets.all(dense ? 8 : 10),
        decoration: BoxDecoration(
          color: t.surfaceAlt,
          border: Border.all(color: t.line),
          borderRadius: BorderRadius.circular(Gap.radiusM),
        ),
        child: Row(
          children: [
            Container(
              width: dense ? 36 : 42,
              height: dense ? 36 : 42,
              decoration: BoxDecoration(
                color: look.color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(look.icon, color: look.color, size: dense ? 19 : 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleSmall),
                  Text(
                    [(ext ?? '').toUpperCase(), s].where((e) => e.isNotEmpty).join(' · '),
                    style: context.text.bodySmall,
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_downward_rounded, size: 18, color: t.inkFaint),
          ],
        ),
      ),
    );
  }
}
