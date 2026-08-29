import 'package:flutter/material.dart';
import 'package:orison_parent_app/core/theme/theme.dart';
import 'package:orison_parent_app/core/utils/notice_utils.dart';
import 'package:orison_parent_app/parent/core/models/parent_models.dart';

class ParentModulePage extends StatelessWidget {
  const ParentModulePage({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: child,
      );
}

class LeaveAttachmentField extends StatelessWidget {
  const LeaveAttachmentField({
    required this.fileName,
    required this.onAttach,
    required this.onRemove,
  });
  final String? fileName;
  final VoidCallback onAttach;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: fileName == null
              ? const Color(0xFFF8F9FB)
              : const Color(0xFFEAF8F2),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: fileName == null
                  ? const Color(0xFFDCDDE3)
                  : const Color(0xFF8BCDB8)),
        ),
        child: Row(children: [
          Icon(
              fileName == null
                  ? Icons.attach_file_rounded
                  : Icons.check_circle_rounded,
              color: fileName == null
                  ? const Color(0xFF64748B)
                  : const Color(0xFF07966C)),
          const SizedBox(width: 8),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(fileName ?? 'Add attachment (optional)',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyleHelper.instance.body11ExtraBoldPlusJakartaSans),
              Text(
                  fileName == null
                      ? 'PDF, JPG or PNG · Medical proof if needed'
                      : 'Ready to submit',
                  style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: Color(0xFF64748B))),
            ]),
          ),
          if (fileName != null)
            IconButton(
                onPressed: onRemove,
                icon: const Icon(Icons.close_rounded,
                    size: 18, color: Color(0xFFD14A45)))
          else
            TextButton(onPressed: onAttach, child: const Text('Choose')),
        ]),
      );
}

class NoticeDetailPage extends StatelessWidget {
  const NoticeDetailPage({required this.notice});
  final Notice notice;

  @override
  Widget build(BuildContext context) {
    final (color, icon) = noticeCategoryStyle(notice.category);
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F9),
      appBar: AppBar(title: const Text('Notice details')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(21),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  color.withValues(alpha: .95),
                  color.withValues(alpha: .7)
                ],
              ),
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: .2),
                  blurRadius: 20,
                  offset: const Offset(0, 9),
                ),
              ],
            ),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: Colors.white12,
                  child: Icon(icon, color: Colors.white, size: 25),
                ),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .14),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(notice.priority.toUpperCase(),
                      style: TextStyleHelper.instance.body8BlackPlusJakartaSans.copyWith(color: Colors.white)),
                ),
              ]),
              const SizedBox(height: 17),
              Text(notice.category.toUpperCase(),
                  style: TextStyleHelper.instance.body9BlackPlusJakartaSans.copyWith(color: Colors.white60, letterSpacing: .9)),
              const SizedBox(height: 5),
              Text(notice.title,
                  style: TextStyleHelper.instance.title21BlackPlusJakartaSans.copyWith(color: Colors.white, height: 1.25)),
            ]),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(19),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFE4E5E9)),
            ),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const CircleAvatar(
                  radius: 18,
                  backgroundColor: Color(0xFFF0F1F4),
                  child: Icon(Icons.account_balance_rounded,
                      color: Color(0xFF64748B), size: 18),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(notice.issuer,
                            style: TextStyleHelper.instance.body12BlackPlusJakartaSans),
                        Text(noticeTimeLabel(notice.time),
                            style: TextStyleHelper.instance.body9RegularPlusJakartaSans.copyWith(color: Color(0xFF64748B))),
                      ]),
                ),
                Row(children: [
                  const Icon(Icons.done_all_rounded,
                      color: Color(0xFF07966C), size: 16),
                  const SizedBox(width: 4),
                  Text('Read',
                      style: TextStyleHelper.instance.body9ExtraBoldPlusJakartaSans.copyWith(color: Color(0xFF07966C))),
                ]),
              ]),
              const SizedBox(height: 17),
              const Divider(height: 1),
              const SizedBox(height: 17),
              Text(notice.body,
                  style: TextStyleHelper.instance.body13RegularPlusJakartaSans.copyWith(color: Color(0xFF334155), height: 1.65)),
              if (notice.attachmentName != null) ...[
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: .06),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: color.withValues(alpha: .16)),
                  ),
                  child: Row(children: [
                    Icon(Icons.attach_file_rounded, color: color),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(notice.attachmentName!,
                          style: TextStyleHelper.instance.body11ExtraBoldPlusJakartaSans.copyWith(color: color)),
                    ),
                  ]),
                ),
              ],
            ]),
          ),
        ],
      ),
    );
  }
}
