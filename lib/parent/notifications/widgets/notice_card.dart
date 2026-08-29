import 'package:orison_parent_app/core/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:orison_parent_app/parent/core/models/parent_models.dart';
import 'package:orison_parent_app/core/utils/notice_utils.dart';

class LatestNoticeSpotlight extends StatelessWidget {
  const LatestNoticeSpotlight({
    super.key,
    required this.notice,
    required this.onTap,
  });

  final Notice notice;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (color, icon) = noticeCategoryStyle(notice.category);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(23),
        border: Border.all(
          color: notice.unread
              ? color.withValues(alpha: .3)
              : const Color(0xFFE3E5E8),
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: .07),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(23),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(17),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 43,
                    height: 43,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: .1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(icon, color: color, size: 22),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              notice.category.toUpperCase(),
                              style: TextStyleHelper.instance.body9_5BoldPlusJakartaSans.copyWith(color: color, letterSpacing: .7),
                            ),
                            if (notice.priority == 'Urgent') ...[
                              const SizedBox(width: 7),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFECEC),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  'URGENT',
                                  style: TextStyleHelper.instance.body9RegularPlusJakartaSans.copyWith(color: Color(0xFFD14A45)),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          noticeTimeLabel(notice.time),
                          style: TextStyleHelper.instance.body9RegularPlusJakartaSans.copyWith(color: Color(0xFF94A3B8)),
                        ),
                      ],
                    ),
                  ),
                  if (notice.unread)
                    Container(
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: color.withValues(alpha: .35),
                            blurRadius: 6,
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 13),
              Text(
                notice.title,
                style: TextStyleHelper.instance.body13BoldPlusJakartaSans.copyWith(color: Color(0xFF20242C), height: 1.25),
              ),
              const SizedBox(height: 7),
              Text(
                notice.body,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyleHelper.instance.body10_5RegularPlusJakartaSans.copyWith(color: Color(0xFF64748B), height: 1.45),
              ),
              const SizedBox(height: 13),
              Row(
                children: [
                  const Icon(
                    Icons.account_balance_outlined,
                    color: Color(0xFF94A3B8),
                    size: 14,
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      notice.issuer,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: Color(0xFF64748B)),
                    ),
                  ),
                  if (notice.attachmentName != null) ...[
                    const Icon(
                      Icons.attach_file_rounded,
                      color: Color(0xFF64748B),
                      size: 14,
                    ),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    'Read notice',
                    style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: color),
                  ),
                  const SizedBox(width: 3),
                  Icon(Icons.arrow_forward_rounded, color: color, size: 15),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
