import 'package:flutter/material.dart';

import '../l10n/strings.dart';
import '../services/offline_service.dart';

/// Shows a slim bar at the top of every screen while the phone is offline,
/// with the number of changes waiting to sync, and a short "synced" message
/// when the connection returns.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!OfflineService.isStarted) return child;
    final service = OfflineService.instance;
    return Stack(children: [
      child,
      Positioned(
        left: 12,
        right: 12,
        top: 0,
        child: SafeArea(
          child: ListenableBuilder(
            listenable: Listenable.merge(
                [service.online, service.pending, service.lastSynced, service.refused]),
            builder: (context, _) {
              final synced = service.lastSynced.value;
              final justSynced = synced != null &&
                  DateTime.now().difference(synced).inSeconds < 6;
              final offline = !service.online.value;
              if (!offline && service.refused.value > 0) {
                return _RefusedBar(count: service.refused.value);
              }
              if (!offline && !justSynced) {
                return const SizedBox.shrink();
              }
              final waiting = service.pending.value;
              return Material(
                color:
                    offline ? const Color(0xFF1F2937) : const Color(0xFF047857),
                borderRadius: BorderRadius.circular(14),
                elevation: 6,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  child: Row(children: [
                    Icon(
                        offline
                            ? Icons.cloud_off_rounded
                            : Icons.cloud_done_rounded,
                        color: Colors.white,
                        size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        offline
                            ? '${tr('You are offline')}${waiting > 0 ? ' · $waiting ⟳' : ''}\n${tr('Showing saved information. Changes will sync when you are back online.')}'
                            : tr('Back online · changes synced'),
                        style: const TextStyle(
                            color: Colors.white, fontSize: 13, height: 1.3),
                      ),
                    ),
                  ]),
                ),
              );
            },
          ),
        ),
      ),
    ]);
  }
}

/// Tells the teacher that saved attendance was not accepted. Closing it hides it until the app is opened again;
/// the attendance stays on the phone.
class _RefusedBar extends StatefulWidget {
  const _RefusedBar({required this.count});
  final int count;

  @override
  State<_RefusedBar> createState() => _RefusedBarState();
}

class _RefusedBarState extends State<_RefusedBar> {
  bool closed = false;

  @override
  Widget build(BuildContext context) => closed
      ? const SizedBox.shrink()
      : Material(
          color: const Color(0xFFB42318),
          borderRadius: BorderRadius.circular(14),
          elevation: 6,
          child: Padding(
            padding: const EdgeInsets.only(left: 14, top: 6, bottom: 6),
            child: Row(children: [
              const Icon(Icons.error_outline_rounded,
                  color: Colors.white, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '${widget.count} attendance ${widget.count == 1 ? 'register was' : 'registers were'} not accepted by the school. Open Attendance, choose that date and submit again.',
                  style: const TextStyle(
                      color: Colors.white, fontSize: 13, height: 1.3),
                ),
              ),
              IconButton(
                tooltip: 'Close',
                onPressed: () => setState(() => closed = true),
                icon: const Icon(Icons.close_rounded,
                    color: Colors.white, size: 18),
              ),
            ]),
          ),
        );
}
