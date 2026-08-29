import 'package:orison_parent_app/parent/academics/widgets/academics_shimmer.dart';
import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'package:orison_parent_app/core/theme/theme.dart';
import 'package:orison_parent_app/core/utils/notice_utils.dart';
import 'package:orison_parent_app/shared/auth/bloc/auth_bloc.dart';
import 'package:orison_parent_app/parent/core/bloc/parent_bloc.dart';
import 'package:orison_parent_app/parent/core/models/parent_models.dart';
import 'package:orison_parent_app/parent/parent_all_pages.dart';
import 'package:orison_parent_app/shared/widgets/parent_module_page.dart';

const orisonRed = AppColors.primary;
const ink = AppColors.ink;
const canvas = AppColors.canvas;
const _muted = AppColors.muted;

final money =
    NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);
final shortDate = DateFormat('dd MMM yyyy');

typedef AcademicsScreen = AcademicsPage;
class AcademicsPage extends StatelessWidget {
  const AcademicsPage({super.key});
  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ParentBloc, ParentState>(builder: (context, state) {
        if (state is! ParentReady) {
          return const AcademicsShimmer();
        }
        final s = state;
        const previousScores = <String, int>{
          'Mathematics': 88,
          'Science': 90,
          'English': 91,
          'Hindi': 82,
          'Social Studies': 86,
          'Computer Science': 94,
        };
        return ListView(padding: const EdgeInsets.all(16), children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Academic performance',
                        style: TextStyleHelper.instance.title22ExtraBoldPlusJakartaSans),
                    SizedBox(height: 3),
                    Text('Progress since the previous examination',
                        style: TextStyleHelper.instance.body12RegularPlusJakartaSans.copyWith(color: Colors.black54)),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8EEFF),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text('TERM I',
                    style: TextStyleHelper.instance.body10BlackPlusJakartaSans.copyWith(color: Color(0xFF3158B8), letterSpacing: .8)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _AcademicHero(student: s.student),
          const SizedBox(height: 22),
          Text('Performance highlights',
              style: TextStyleHelper.instance.title18ExtraBoldPlusJakartaSans),
          const SizedBox(height: 10),
          const _AcademicInsightCard(
            icon: Icons.trending_up_rounded,
            title: 'Strong improvement',
            message:
                'Mathematics improved by 8 points since the last examination. Problem-solving accuracy is now excellent.',
            tag: '+8 points',
            color: Color(0xFF059669),
          ),
          const SizedBox(height: 10),
          const _AcademicInsightCard(
            icon: Icons.lightbulb_outline_rounded,
            title: 'Needs your support',
            message:
                'English is 4 points lower than the previous exam. Reading comprehension and written summaries need attention.',
            tag: 'Focus area',
            color: Color(0xFFEA580C),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: Text('Subject progress',
                    style:
                        TextStyleHelper.instance.title18ExtraBoldPlusJakartaSans),
              ),
              Text('vs Unit Test II',
                  style: TextStyleHelper.instance.body11SemiBoldPlusJakartaSans.copyWith(color: Colors.grey.shade600)),
            ],
          ),
          const SizedBox(height: 10),
          ...s.data.grades.map(
            (grade) => _SubjectProgressCard(
              grade: grade,
              previous: previousScores[grade.subject] ?? grade.total,
            ),
          ),
          const SizedBox(height: 12),
          const _ClassParticipationCard(),
          const SizedBox(height: 18),
          const _TeacherObservationCard(),
          const SizedBox(height: 18),
          const _ParentSupportPlan(),
        ]);
      });
}

class _AcademicHero extends StatelessWidget {
  const _AcademicHero({required this.student});
  final Student student;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(19),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF172554), Color(0xFF3730A3), Color(0xFF6D28D9)],
          ),
          boxShadow: const [
            BoxShadow(
                color: Color(0x292F2A84),
                blurRadius: 22,
                offset: Offset(0, 11)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .14),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(student.name.characters.first,
                      style: TextStyleHelper.instance.title17BlackPlusJakartaSans.copyWith(color: Colors.white)),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(student.name,
                          style: TextStyleHelper.instance.body16ExtraBoldPlusJakartaSans.copyWith(color: Colors.white)),
                      Text(student.className,
                          style: TextStyleHelper.instance.body11RegularPlusJakartaSans.copyWith(color: Colors.white60)),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xFF34D399).withValues(alpha: .18),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text('EXCELLENT',
                      style: TextStyleHelper.instance.body8BlackPlusJakartaSans.copyWith(color: Color(0xFF9BF0C9), letterSpacing: .7)),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Text('CURRENT ACADEMIC STANDING',
                style: TextStyleHelper.instance.body9ExtraBoldPlusJakartaSans.copyWith(color: Colors.white54, letterSpacing: 1.1)),
            const SizedBox(height: 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('9.42',
                    style: TextStyleHelper.instance.display36BlackPlusJakartaSans.copyWith(color: Colors.white, height: 1)),
                SizedBox(width: 7),
                Padding(
                  padding: EdgeInsets.only(bottom: 3),
                  child: Text('CGPA  ·  A+ grade',
                      style: TextStyleHelper.instance.body11RegularPlusJakartaSans.copyWith(color: Colors.white60)),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(child: _AcademicHeroMetric('Class rank', '03 / 45')),
                _AcademicHeroDivider(),
                Expanded(child: _AcademicHeroMetric('Class average', '81%')),
                _AcademicHeroDivider(),
                Expanded(child: _AcademicHeroMetric('Homework', '94%')),
              ],
            ),
          ],
        ),
      );
}

class _AcademicHeroMetric extends StatelessWidget {
  const _AcademicHeroMetric(this.label, this.value);
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Column(
        children: [
          Text(value,
              style: TextStyleHelper.instance.body15BlackPlusJakartaSans.copyWith(color: Colors.white)),
          const SizedBox(height: 3),
          Text(label,
              style: TextStyleHelper.instance.body9RegularPlusJakartaSans.copyWith(color: Colors.white54)),
        ],
      );
}

class _AcademicHeroDivider extends StatelessWidget {
  const _AcademicHeroDivider();
  @override
  Widget build(BuildContext context) => Container(
      width: 1, height: 28, color: Colors.white.withValues(alpha: .14));
}

class _AcademicInsightCard extends StatelessWidget {
  const _AcademicInsightCard({
    required this.icon,
    required this.title,
    required this.message,
    required this.tag,
    required this.color,
  });
  final IconData icon;
  final String title;
  final String message;
  final String tag;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: color.withValues(alpha: .075),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: color.withValues(alpha: .18)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: color.withValues(alpha: .13),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(title,
                            style: TextStyleHelper.instance.body14ExtraBoldPlusJakartaSans),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: .12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(tag,
                            style: TextStyleHelper.instance.body9ExtraBoldPlusJakartaSans.copyWith(color: color)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(message,
                      style: TextStyleHelper.instance.body11RegularPlusJakartaSans.copyWith(color: Colors.black54, height: 1.45)),
                ],
              ),
            ),
          ],
        ),
      );
}

class _SubjectProgressCard extends StatelessWidget {
  const _SubjectProgressCard({required this.grade, required this.previous});
  final Grade grade;
  final int previous;
  @override
  Widget build(BuildContext context) {
    final change = grade.total - previous;
    final positive = change >= 0;
    final color = positive ? const Color(0xFF059669) : const Color(0xFFEA580C);
    return Card(
      margin: const EdgeInsets.only(bottom: 9),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(grade.subject,
                      style: TextStyleHelper.instance.body13ExtraBoldPlusJakartaSans),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: .1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Icon(
                          positive
                              ? Icons.arrow_upward_rounded
                              : Icons.arrow_downward_rounded,
                          size: 12,
                          color: color),
                      Text('${change.abs()} pts',
                          style: TextStyleHelper.instance.body9ExtraBoldPlusJakartaSans.copyWith(color: color)),
                    ],
                  ),
                ),
                const SizedBox(width: 9),
                Text('${grade.total}',
                    style: TextStyleHelper.instance.title19BlackPlusJakartaSans),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: grade.total / 100,
                minHeight: 7,
                backgroundColor: const Color(0xFFEEF0F4),
                color: color,
              ),
            ),
            const SizedBox(height: 7),
            Row(
              children: [
                Text('Previous $previous',
                    style:
                        TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: Colors.black45)),
                const Spacer(),
                Text('Current grade ${grade.grade}',
                    style: TextStyleHelper.instance.body10BoldPlusJakartaSans.copyWith(color: Colors.black54)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ClassParticipationCard extends StatelessWidget {
  const _ClassParticipationCard();
  @override
  Widget build(BuildContext context) => Card(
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
                      color: const Color(0xFFE8F5F1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.groups_2_outlined,
                        color: Color(0xFF08785C)),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Class participation',
                            style: TextStyleHelper.instance.body16ExtraBoldPlusJakartaSans),
                        Text('Engagement during the current term',
                            style:
                                TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: Colors.black45)),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('86 / 100',
                          style: TextStyleHelper.instance.title17BlackPlusJakartaSans.copyWith(color: Color(0xFF08785C))),
                      Text('VERY GOOD',
                          style: TextStyleHelper.instance.body8ExtraBoldPlusJakartaSans.copyWith(color: Color(0xFF08785C), letterSpacing: .7)),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 17),
              const _ParticipationMetric('Class discussions', 82),
              const SizedBox(height: 12),
              const _ParticipationMetric('Homework completion', 94),
              const SizedBox(height: 12),
              const _ParticipationMetric('Activities & teamwork', 78),
            ],
          ),
        ),
      );
}

class _ParticipationMetric extends StatelessWidget {
  const _ParticipationMetric(this.label, this.value);
  final String label;
  final int value;
  @override
  Widget build(BuildContext context) => Row(
        children: [
          SizedBox(
              width: 132,
              child: Text(label,
                  style: TextStyleHelper.instance.body10SemiBoldPlusJakartaSans.copyWith(color: Colors.black54))),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: value / 100,
                minHeight: 7,
                color: const Color(0xFF0D9488),
                backgroundColor: const Color(0xFFE7F1EF),
              ),
            ),
          ),
          const SizedBox(width: 9),
          SizedBox(
              width: 25,
              child: Text('$value',
                  textAlign: TextAlign.end,
                  style: TextStyleHelper.instance.body10ExtraBoldPlusJakartaSans)),
        ],
      );
}

class _TeacherObservationCard extends StatelessWidget {
  const _TeacherObservationCard();
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF8E8),
          borderRadius: BorderRadius.circular(19),
          border: Border.all(color: const Color(0xFFF7DFA5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.record_voice_over_outlined,
                    color: Color(0xFF9A6700), size: 20),
                SizedBox(width: 8),
                Text('Class teacher observation',
                    style:
                        TextStyleHelper.instance.body14ExtraBoldPlusJakartaSans),
                Spacer(),
                Text('12 Aug',
                    style: TextStyleHelper.instance.body9RegularPlusJakartaSans.copyWith(color: Colors.black45)),
              ],
            ),
            SizedBox(height: 10),
            Text(
              '“Marcus is contributing more confidently during Mathematics and Science discussions. Encouraging him to explain English passages in his own words will improve comprehension.”',
              style:
                  TextStyleHelper.instance.body11RegularPlusJakartaSans.copyWith(color: Colors.black54, height: 1.5),
            ),
            SizedBox(height: 9),
            Text('— Ms. Priya Rao, Class Teacher',
                style: TextStyleHelper.instance.body10BoldPlusJakartaSans.copyWith(color: Color(0xFF765000))),
          ],
        ),
      );
}

class _ParentSupportPlan extends StatelessWidget {
  const _ParentSupportPlan();
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF1EC),
          borderRadius: BorderRadius.circular(19),
          border: Border.all(color: const Color(0xFFFFD2C3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.favorite_outline_rounded, color: Color(0xFFD34B22)),
                SizedBox(width: 8),
                Text('How you can support this week',
                    style:
                        TextStyleHelper.instance.body15ExtraBoldPlusJakartaSans),
              ],
            ),
            SizedBox(height: 13),
            _SupportStep('1', 'Read together for 20 minutes on four evenings.'),
            _SupportStep('2',
                'Ask Marcus to summarize each passage in three sentences.'),
            _SupportStep('3',
                'Review the teacher’s vocabulary worksheet before Friday.'),
          ],
        ),
      );
}

class _SupportStep extends StatelessWidget {
  const _SupportStep(this.number, this.text);
  final String number;
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 11,
              backgroundColor: const Color(0xFFD34B22),
              child: Text(number,
                  style: TextStyleHelper.instance.body9ExtraBoldPlusJakartaSans.copyWith(color: Colors.white)),
            ),
            const SizedBox(width: 9),
            Expanded(
                child: Text(text,
                    style: TextStyleHelper.instance.body11RegularPlusJakartaSans.copyWith(color: Colors.black54, height: 1.4))),
          ],
        ),
      );
}

