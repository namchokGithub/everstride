import 'package:flutter/material.dart';

/// Decorative gold line with a star in the middle.
class CozyDivider extends StatelessWidget {
  const CozyDivider({super.key});

  static const _color = Color(0xFFD9A441);

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _line(Alignment.centerLeft, Alignment.centerRight),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 6),
          child: Icon(Icons.auto_awesome, size: 16, color: _color),
        ),
        _line(Alignment.centerRight, Alignment.centerLeft),
      ],
    ),
  );

  Widget _line(Alignment from, Alignment to) => Container(
    width: 64,
    height: 1.5,
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: from,
        end: to,
        colors: [_color.withValues(alpha: 0), _color],
      ),
    ),
  );
}
