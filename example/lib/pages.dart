import 'package:flutter/material.dart';

/// The page a transition starts from.
class FromPage extends StatelessWidget {
  const FromPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const _MockPage(
      colors: [Color(0xFFF4F1FF), Color(0xFFDDE7FF)],
      ink: Color(0xFF1B1740),
      icon: Icons.home_rounded,
      title: 'Home',
      subtitle: 'Tap anywhere to move on',
    );
  }
}

/// The page a transition reveals.
class ToPage extends StatelessWidget {
  const ToPage({super.key, this.onBack});

  /// Shows a back button when set.
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return _MockPage(
      colors: const [Color(0xFF2A1B5E), Color(0xFF0D0B1F)],
      ink: Colors.white,
      icon: Icons.rocket_launch_rounded,
      title: 'You made it',
      subtitle: 'This is the next page',
      onBack: onBack,
    );
  }
}

class _MockPage extends StatelessWidget {
  const _MockPage({
    required this.colors,
    required this.ink,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onBack,
  });

  final List<Color> colors;
  final Color ink;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Material(
      child: Ink(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: colors,
          ),
        ),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: ink.withValues(alpha: 0.1),
                    child: Icon(icon, size: 36, color: ink),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    title,
                    style: TextStyle(
                      color: ink,
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(color: ink.withValues(alpha: 0.7)),
                  ),
                  if (onBack != null) ...[
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: onBack,
                      icon: const Icon(Icons.arrow_back),
                      label: const Text('Back'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
