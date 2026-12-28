import 'package:core_financiero_app/src/config/theme/redesign_colors.dart';
import 'package:flutter/material.dart';

/// Selector del tipo de solicitud (‹ título ›) de las listas de solicitudes
/// pendientes. Las flechas mueven el [PageView] de [controller].
class SlidePageviewView extends StatelessWidget {
  const SlidePageviewView({
    super.key,
    required this.controller,
    required this.title,
  });
  final String title;
  final PageController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        height: 58,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          color: RedesignColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: RedesignColors.border),
        ),
        child: Row(
          children: [
            _FlechaButton(
              tooltip: 'Tipo anterior',
              icon: Icons.chevron_left_rounded,
              onPressed: () => controller.previousPage(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeIn,
              ),
            ),
            Expanded(
              child: Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: RedesignColors.ink,
                ),
              ),
            ),
            _FlechaButton(
              tooltip: 'Tipo siguiente',
              icon: Icons.chevron_right_rounded,
              onPressed: () => controller.nextPage(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeIn,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FlechaButton extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;
  const _FlechaButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: RedesignColors.tagBackground,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(12),
          child: SizedBox.square(
            dimension: 44,
            child: Icon(icon, size: 26, color: RedesignColors.ink),
          ),
        ),
      ),
    );
  }
}
