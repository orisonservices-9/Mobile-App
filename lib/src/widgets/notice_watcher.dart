import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../services/notification_service.dart';
import '../state/parent_bloc.dart';

/// Turns new school notices into phone notifications for parents.
///
/// While the app is open it checks for new notices every minute (silent
/// refresh). Notices already on screen when the app opens are not re-announced.
/// Server push (Firebase Cloud Messaging) can call NotificationService.show
/// directly for alerts while the app is closed.
class NoticeWatcher extends StatefulWidget {
  const NoticeWatcher({required this.child, super.key});
  final Widget child;

  @override
  State<NoticeWatcher> createState() => _NoticeWatcherState();
}

class _NoticeWatcherState extends State<NoticeWatcher>
    with WidgetsBindingObserver {
  final Set<String> seen = {};
  bool primed = false;
  Timer? timer;
  bool foreground = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    timer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (foreground && mounted) {
        context.read<ParentBloc>().add(ParentRefreshed());
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    foreground = state == AppLifecycleState.resumed;
    if (foreground && mounted) {
      context.read<ParentBloc>().add(ParentRefreshed());
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _onState(BuildContext context, ParentState state) {
    if (state is! ParentReady) return;
    final notices = state.data.notices;
    if (!primed) {
      seen.addAll(notices.map((n) => n.id));
      primed = true;
      return;
    }
    for (final notice
        in notices.where((n) => n.unread && !seen.contains(n.id))) {
      seen.add(notice.id);
      NotificationService.show(notice.title, notice.body,
          urgent: notice.priority == 'Urgent');
    }
  }

  @override
  Widget build(BuildContext context) => BlocListener<ParentBloc, ParentState>(
        listener: _onState,
        child: widget.child,
      );
}
