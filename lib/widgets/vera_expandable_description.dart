import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/app_localizations.dart';
import '../core/text_direction_util.dart';
import '../theme/vera_tokens.dart';

/// Long-form text block (product, service, property, provider descriptions).
///
/// Shows the complete text by default. Only texts longer than [previewLength]
/// are shortened, and only behind an explicit Read More / Read Less action.
/// Expanded text never shows an ellipsis and never has a line limit.
class VeraExpandableDescription extends StatefulWidget {
  final String text;
  final int previewLength;
  final double fontSize;
  final bool startExpanded;

  const VeraExpandableDescription({
    super.key,
    required this.text,
    this.previewLength = 1200,
    this.fontSize = 14,
    this.startExpanded = false,
  });

  @override
  State<VeraExpandableDescription> createState() =>
      _VeraExpandableDescriptionState();
}

class _VeraExpandableDescriptionState extends State<VeraExpandableDescription> {
  late bool _expanded;

  @override
  void initState() {
    super.initState();
    _expanded = widget.startExpanded;
  }

  @override
  Widget build(BuildContext context) {
    final text = normalizeParagraphSpacing(widget.text);
    if (text.isEmpty) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context);
    final colors = context.veraColors;
    final ambient = Directionality.of(context);
    final detected = text.estimatedDirection ?? ambient;
    final collapsible = text.length > widget.previewLength;
    final collapsed = collapsible && !_expanded;
    final shown = collapsed
        ? '${text.substring(0, widget.previewLength).trimRight()}…'
        : text;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SelectableText(
          shown,
          textDirection: detected,
          textAlign: TextAlign.start,
          style: GoogleFonts.cairo(
            fontSize: widget.fontSize,
            height: 1.7,
            color: colors.textPrimary,
          ),
        ),
        if (collapsible) ...[
          const SizedBox(height: VeraSpace.xs),
          TextButton(
            onPressed: () => setState(() => _expanded = !_expanded),
            style: TextButton.styleFrom(
              minimumSize: const Size(VeraSize.minTouchTarget, VeraSize.minTouchTarget),
              padding: EdgeInsets.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              alignment: AlignmentDirectional.centerStart,
              foregroundColor: colors.brandStrong,
            ),
            child: Text(
              _expanded ? l10n.t('showLess') : l10n.t('readMore'),
              style: GoogleFonts.cairo(
                fontSize: widget.fontSize,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
