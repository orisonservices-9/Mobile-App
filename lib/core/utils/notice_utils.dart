import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

(Color, IconData) noticeCategoryStyle(String category) => switch (category) {
      'Academics' => (const Color(0xFF3157C8), Icons.school_rounded),
      'Fees' => (const Color(0xFFD14A45), Icons.account_balance_wallet_rounded),
      'Events' => (const Color(0xFF8A43C6), Icons.event_available_rounded),
      'Transport' => (
          const Color(0xFF07966C),
          Icons.directions_bus_filled_rounded
        ),
      _ => (const Color(0xFF64748B), Icons.campaign_rounded),
    };

String noticeTimeLabel(DateTime time) {
  final now = DateTime.now();
  final today = DateUtils.dateOnly(now);
  final date = DateUtils.dateOnly(time);
  final days = today.difference(date).inDays;
  if (days == 0) return 'Today · ${DateFormat('h:mm a').format(time)}';
  if (days == 1) return 'Yesterday · ${DateFormat('h:mm a').format(time)}';
  return DateFormat('dd MMM yyyy').format(time);
}

const _noticeCategoryStyle = noticeCategoryStyle;
const _noticeTimeLabel = noticeTimeLabel;

