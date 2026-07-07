import 'package:flutter/material.dart';

/// Shown at the top of the screen when the app is running in offline mode.
/// Exercise 3: "show a message (e.g., 'Offline mode')"
class OfflineBanner extends StatelessWidget {
  final DateTime? lastFetchTime;

  const OfflineBanner({super.key, this.lastFetchTime});

  String get _lastFetchLabel {
    if (lastFetchTime == null) return '';
    final now = DateTime.now();
    final diff = now.difference(lastFetchTime!);
    if (diff.inMinutes < 60) return 'cached ${diff.inMinutes}m ago';
    if (diff.inHours < 24) return 'cached ${diff.inHours}h ago';
    return 'cached ${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: const Color(0xFF4A2000),
      child: Row(
        children: [
          const Icon(Icons.wifi_off, color: Color(0xFFF4A261), size: 16),
          const SizedBox(width: 8),
          const Text(
            'Offline mode',
            style: TextStyle(
              color: Color(0xFFF4A261),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (lastFetchTime != null) ...[
            const SizedBox(width: 6),
            Text(
              '· $_lastFetchLabel',
              style: const TextStyle(color: Colors.white54, fontSize: 12),
            ),
          ],
          const Spacer(),
          const Text(
            'Showing saved data',
            style: TextStyle(color: Colors.white38, fontSize: 11),
          ),
        ],
      ),
    );
  }
}
