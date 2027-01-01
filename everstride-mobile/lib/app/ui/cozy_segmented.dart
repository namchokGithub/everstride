import 'package:flutter/material.dart';

import '../theme/cozy_colors.dart';
import '../theme/cozy_text.dart';
import 'cozy_panel.dart';

/// Pill-shaped control that selects exactly one of a few options.
class CozySegmented<T> extends StatelessWidget {
  const CozySegmented({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  final List<({T value, String label})> options;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = CozyColors.of(context);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 180);
    final radius = BorderRadius.circular(24);

    return DecoratedBox(
      decoration: CozyPanel.decoration(colors),
      child: Material(
        type: MaterialType.transparency,
        child: Row(
          children: [
            for (final option in options)
              Expanded(
                child: Semantics(
                  button: true,
                  inMutuallyExclusiveGroup: true,
                  selected: option.value == selected,
                  child: InkWell(
                    borderRadius: radius,
                    onTap: () => onChanged(option.value),
                    child: AnimatedContainer(
                      duration: duration,
                      constraints: const BoxConstraints(minHeight: 48),
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        borderRadius: radius,
                        gradient: option.value == selected
                            ? CozyColors.primaryGradient
                            : null,
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          option.label,
                          style: CozyText.body.copyWith(
                            color: option.value == selected
                                ? CozyColors.onPrimary
                                : colors.ink,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
