import 'package:material_ui/material_ui.dart';

import '../../../config/api_config.dart';
import '../../../config/theme.dart';
import 'catalog_style.dart';

/// Small pink rule followed by a spaced-out label ("PLANT PROFILE").
class Eyebrow extends StatelessWidget {
  const Eyebrow(this.label, {this.color = GrowMatchColors.primaryBase, super.key});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 28, height: 2, color: GrowMatchColors.accentBase),
        const SizedBox(width: 10),
        Text(
          label.toUpperCase(),
          style: TextStyle(
            fontFamily: GrowMatchTheme.subheadingFont,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.6,
            color: color,
          ),
        ),
      ],
    );
  }
}

/// The pink call-to-action used across the catalog (rounded rectangle + glow).
class PinkButton extends StatelessWidget {
  const PinkButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.trailingIcon,
    this.busy = false,
    this.expanded = true,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final IconData? trailingIcon;
  final bool busy;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final content = busy
        ? const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 8)],
              Text(label),
              if (trailingIcon != null) ...[
                const SizedBox(width: 8),
                Icon(trailingIcon, size: 18),
              ],
            ],
          );

    final button = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: onPressed == null
            ? null
            : const [
                BoxShadow(
                  color: CatalogColors.pinkShadow,
                  blurRadius: 22,
                  offset: Offset(0, 8),
                ),
              ],
      ),
      child: FilledButton(
        onPressed: busy ? null : onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: GrowMatchColors.accentBase,
          foregroundColor: Colors.white,
          disabledBackgroundColor: GrowMatchColors.accentBase,
          disabledForegroundColor: Colors.white,
          minimumSize: const Size(0, 56),
          padding: const EdgeInsets.symmetric(horizontal: 22),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          textStyle: const TextStyle(
            fontFamily: GrowMatchTheme.bodyFont,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        child: content,
      ),
    );

    return expanded ? SizedBox(width: double.infinity, child: button) : button;
  }
}

/// Plant picture from the API, with the "Image coming soon" placeholder.
class PlantImage extends StatelessWidget {
  const PlantImage({required this.url, this.label = 'Image coming soon', super.key});

  final String url;
  final String label;

  @override
  Widget build(BuildContext context) {
    final address = url.trim();
    if (address.isEmpty) return _Placeholder(label: label);

    final uri = Uri.tryParse(address);
    final imageUrl = uri != null && uri.hasScheme ? address : ApiConfig.url(address);

    return Image.network(
      imageUrl,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (context, error, stackTrace) => _Placeholder(label: label),
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return const ColoredBox(color: CatalogColors.panel);
      },
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFDDE8D3), Color(0xFFEAF1E2)],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.eco_outlined, size: 30, color: GrowMatchColors.primaryBase),
            const SizedBox(height: 8),
            Text(
              label,
              style: CatalogText.body(12, color: GrowMatchColors.primaryBase),
            ),
          ],
        ),
      ),
    );
  }
}

/// Round badge with the plant's position in the list ("01").
class IndexBadge extends StatelessWidget {
  const IndexBadge(this.index, {super.key});

  /// Zero-based position; shown as a two-digit, one-based number.
  final int index;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: CatalogColors.card,
        shape: BoxShape.circle,
      ),
      child: Text(
        (index + 1).toString().padLeft(2, '0'),
        style: const TextStyle(
          fontFamily: GrowMatchTheme.bodyFont,
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: GrowMatchColors.primaryBase,
        ),
      ),
    );
  }
}

/// A tappable field that opens a bottom sheet with the options.
///
/// Used for the catalog filters and the plant form. [allowEmptyLabel] adds a
/// first row ("All light levels") that clears the selection.
class SelectField extends StatelessWidget {
  const SelectField({
    required this.value,
    required this.hint,
    required this.options,
    required this.onChanged,
    this.allowEmptyLabel,
    this.fillColor = CatalogColors.card,
    super.key,
  });

  final String value;
  final String hint;
  final List<String> options;
  final ValueChanged<String> onChanged;
  final String? allowEmptyLabel;
  final Color fillColor;

  Future<void> _open(BuildContext context) async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      backgroundColor: CatalogColors.card,
      builder: (sheetContext) {
        final emptyLabel = allowEmptyLabel;
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              if (emptyLabel != null)
                _OptionTile(
                  label: emptyLabel,
                  selected: value.isEmpty,
                  onTap: () => Navigator.pop(sheetContext, ''),
                ),
              for (final option in options)
                _OptionTile(
                  label: option,
                  selected: option.toLowerCase() == value.toLowerCase(),
                  onTap: () => Navigator.pop(sheetContext, option),
                ),
            ],
          ),
        );
      },
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final showing = value.isNotEmpty ? value : (allowEmptyLabel ?? hint);
    return Material(
      color: fillColor,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _open(context),
        child: Container(
          height: 56,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: CatalogColors.inputBorder),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  showing,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: CatalogText.body(
                    15,
                    color: GrowMatchColors.ink,
                    weight: FontWeight.w600,
                  ),
                ),
              ),
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: GrowMatchColors.primaryBase,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(
        label,
        style: CatalogText.body(
          16,
          color: GrowMatchColors.ink,
          weight: selected ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
      trailing: selected
          ? const Icon(Icons.check_rounded, color: GrowMatchColors.accentBase)
          : null,
      onTap: onTap,
    );
  }
}
