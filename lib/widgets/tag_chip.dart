// lib/widgets/tag_chip.dart

import 'package:flutter/material.dart';

/// Chip widget untuk menampilkan tag di card transaksi.
/// Warna berbeda berdasarkan nama tag (deterministic hash).
class TagChip extends StatelessWidget {
  final String tagName;
  final VoidCallback? onTap;
  final VoidCallback? onDeleted;
  final bool isSelected;
  final bool compact;

  const TagChip({
    super.key,
    required this.tagName,
    this.onTap,
    this.onDeleted,
    this.isSelected = false,
    this.compact = false,
  });

  /// Generate warna deterministik dari nama tag.
  static Color colorFromName(String name) {
    final hash = name.codeUnits.fold<int>(0, (prev, c) => prev * 31 + c);
    final hue = (hash % 360).toDouble();
    return HSLColor.fromAHSL(1.0, hue, 0.5, 0.85).toColor();
  }

  /// Generate warna teks yang kontras.
  static Color textColorFromName(String name) {
    final hash = name.codeUnits.fold<int>(0, (prev, c) => prev * 31 + c);
    final hue = (hash % 360).toDouble();
    return HSLColor.fromAHSL(1.0, hue, 0.6, 0.3).toColor();
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = isSelected
        ? Theme.of(context).primaryColor.withAlpha(50)
        : colorFromName(tagName);
    final fgColor = isSelected
        ? Theme.of(context).primaryColor
        : textColorFromName(tagName);

    if (compact) {
      return GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '#$tagName',
            style: TextStyle(
              fontSize: 10,
              color: fgColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: onTap,
      child: Chip(
        label: Text(
          '#$tagName',
          style: TextStyle(
            fontSize: 12,
            color: fgColor,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: bgColor,
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: VisualDensity.compact,
        deleteIcon: onDeleted != null
            ? Icon(Icons.close, size: 14, color: fgColor)
            : null,
        onDeleted: onDeleted,
      ),
    );
  }
}

/// Wrap tags dalam chip list.
class TagChipList extends StatelessWidget {
  final List<String> tags;
  final void Function(String)? onTagTap;
  final void Function(String)? onTagDeleted;
  final String? selectedTag;
  final bool compact;

  const TagChipList({
    super.key,
    required this.tags,
    this.onTagTap,
    this.onTagDeleted,
    this.selectedTag,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    if (tags.isEmpty) return const SizedBox.shrink();

    return Wrap(
      spacing: 4,
      runSpacing: 2,
      children: tags.map((tag) {
        return TagChip(
          tagName: tag,
          onTap: onTagTap != null ? () => onTagTap!(tag) : null,
          onDeleted: onTagDeleted != null ? () => onTagDeleted!(tag) : null,
          isSelected: tag == selectedTag,
          compact: compact,
        );
      }).toList(),
    );
  }
}
