import 'package:orison_parent_app/parent/transport/widgets/transport_shimmer.dart';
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

class TransportPage extends StatefulWidget {
  const TransportPage({super.key});

  @override
  State<TransportPage> createState() => _TransportPageState();
}

class _TransportPageState extends State<TransportPage> {
  bool _morning = true;

  static const _morningStops = [
    _BusStop('School bus depot', '6:50 AM', _BusStopState.completed),
    _BusStop('Jubilee Hills Check Post', '7:02 AM', _BusStopState.completed),
    _BusStop('Lake View Junction', '7:12 AM', _BusStopState.current),
    _BusStop('Central Park Stop · Your stop', '7:18 AM', _BusStopState.upcoming,
        isStudentStop: true),
    _BusStop('Green Valley Circle', '7:31 AM', _BusStopState.upcoming),
    _BusStop('Orison School Campus', '8:05 AM', _BusStopState.upcoming),
  ];

  static const _eveningStops = [
    _BusStop('Orison School Campus', '2:45 PM', _BusStopState.current),
    _BusStop('Green Valley Circle', '3:02 PM', _BusStopState.upcoming),
    _BusStop('Central Park Stop · Your stop', '3:18 PM', _BusStopState.upcoming,
        isStudentStop: true),
    _BusStop('Lake View Junction', '3:25 PM', _BusStopState.upcoming),
    _BusStop('Jubilee Hills Check Post', '3:34 PM', _BusStopState.upcoming),
    _BusStop('School bus depot', '3:48 PM', _BusStopState.upcoming),
  ];

  @override
  Widget build(BuildContext context) {
    final stops = _morning ? _morningStops : _eveningStops;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F8),
      appBar: AppBar(title: Text('School transport')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          const _TransportHeader(),
          const SizedBox(height: 16),
          _JourneyTypeToggle(
            morning: _morning,
            onChanged: (value) => setState(() => _morning = value),
          ),
          const SizedBox(height: 14),
          _JourneyStatusCard(morning: _morning),
          const SizedBox(height: 14),
          _LiveTrackingPreview(
            morning: _morning,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => _LiveBusTrackingPage(
                  morning: _morning,
                  stops: stops,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          _StudentStopCard(morning: _morning),
          const SizedBox(height: 23),
          Row(children: [
            Expanded(
              child: Text('Route progress',
                  style: TextStyleHelper.instance.title18BlackPlusJakartaSans),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFE5F7F1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(children: [
                Icon(Icons.gps_fixed_rounded,
                    color: Color(0xFF07966C), size: 13),
                SizedBox(width: 4),
                Text('GPS active',
                    style: TextStyleHelper.instance.body9ExtraBoldPlusJakartaSans.copyWith(color: Color(0xFF07966C))),
              ]),
            ),
          ]),
          const SizedBox(height: 11),
          _BusRouteTimeline(stops: stops),
          const SizedBox(height: 23),
          Text('Bus & route details',
              style: TextStyleHelper.instance.title18BlackPlusJakartaSans),
          const SizedBox(height: 11),
          const _BusDetailsCard(),
          const SizedBox(height: 14),
          Text('Transport crew',
              style: TextStyleHelper.instance.title18BlackPlusJakartaSans),
          const SizedBox(height: 11),
          const _TransportCrewCard(),
        ],
      ),
    );
  }
}

enum _BusStopState { completed, current, upcoming }

class _BusStop {
  const _BusStop(this.name, this.time, this.state,
      {this.isStudentStop = false});
  final String name;
  final String time;
  final _BusStopState state;
  final bool isStudentStop;
}

class _TransportHeader extends StatelessWidget {
  const _TransportHeader();

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(21),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(27),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF112E38), Color(0xFF087D68), Color(0xFF20AA84)],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF087D68).withValues(alpha: .24),
              blurRadius: 24,
              offset: const Offset(0, 11),
            ),
          ],
        ),
        child: Row(children: [
          CircleAvatar(
            radius: 29,
            backgroundColor: Colors.white12,
            child: Icon(Icons.directions_bus_filled_rounded,
                color: Colors.white, size: 31),
          ),
          SizedBox(width: 13),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('MARCUS’S SCHOOL BUS',
                  style: TextStyleHelper.instance.body10ExtraBoldPlusJakartaSans.copyWith(color: Colors.white60, letterSpacing: 1)),
              SizedBox(height: 4),
              Text('Route 12 · Bus 24',
                  style: TextStyleHelper.instance.title20BlackPlusJakartaSans.copyWith(color: Colors.white)),
              Text('TS 09 AB 2412 · GPS connected',
                  style: TextStyleHelper.instance.body11RegularPlusJakartaSans.copyWith(color: Colors.white70)),
            ]),
          ),
          Icon(Icons.verified_rounded, color: Color(0xFF87E7CA), size: 23),
        ]),
      );
}

class _JourneyTypeToggle extends StatelessWidget {
  const _JourneyTypeToggle({required this.morning, required this.onChanged});
  final bool morning;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: const Color(0xFFE6EAEC),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(children: [
          _JourneyChoice(
            selected: morning,
            icon: Icons.wb_sunny_outlined,
            label: 'Morning pickup',
            onTap: () => onChanged(true),
          ),
          _JourneyChoice(
            selected: !morning,
            icon: Icons.wb_twilight_outlined,
            label: 'Evening drop',
            onTap: () => onChanged(false),
          ),
        ]),
      );
}

class _JourneyChoice extends StatelessWidget {
  const _JourneyChoice({
    required this.selected,
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final bool selected;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Expanded(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: selected ? Colors.white : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: .06),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ]
                  : null,
            ),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(icon,
                  color: selected
                      ? const Color(0xFF087D68)
                      : const Color(0xFF64748B),
                  size: 17),
              const SizedBox(width: 6),
              Text(label,
                  style: TextStyleHelper.instance.body11ExtraBoldPlusJakartaSans.copyWith(color: selected
                          ? const Color(0xFF183F3B)
                          : const Color(0xFF64748B))),
            ]),
          ),
        ),
      );
}

class _JourneyStatusCard extends StatelessWidget {
  const _JourneyStatusCard({required this.morning});
  final bool morning;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xFFDDE4E3)),
        ),
        child: Column(children: [
          Row(children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: const Color(0xFFE5F7F1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                  morning ? Icons.route_rounded : Icons.schedule_rounded,
                  color: const Color(0xFF07966C),
                  size: 21),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                        morning
                            ? 'Bus journey in progress'
                            : 'Evening trip scheduled',
                        style: TextStyleHelper.instance.body15BlackPlusJakartaSans),
                    const SizedBox(height: 2),
                    Text(
                        morning
                            ? 'Started from depot at 6:50 AM'
                            : 'Starts from school at 2:45 PM',
                        style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: Color(0xFF64748B))),
                  ]),
            ),
            Container(
              width: 9,
              height: 9,
              decoration: const BoxDecoration(
                  color: Color(0xFF16B983), shape: BoxShape.circle),
            ),
            const SizedBox(width: 5),
            Text(morning ? 'LIVE' : 'READY',
                style: TextStyleHelper.instance.body9BlackPlusJakartaSans.copyWith(color: Color(0xFF07966C))),
          ]),
          const SizedBox(height: 15),
          const Divider(height: 1),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(
              child: _JourneyMetric(
                label: 'CURRENT LOCATION',
                value: morning ? 'Lake View Junction' : 'School Campus',
                icon: Icons.location_on_rounded,
                color: const Color(0xFF3157C8),
              ),
            ),
            Container(width: 1, height: 38, color: const Color(0xFFE4E7EA)),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(left: 14),
                child: _JourneyMetric(
                  label: 'YOUR STOP ETA',
                  value: morning ? '7:18 AM · 6 min' : '3:18 PM',
                  icon: Icons.timer_outlined,
                  color: const Color(0xFFD57912),
                ),
              ),
            ),
          ]),
        ]),
      );
}

class _JourneyMetric extends StatelessWidget {
  const _JourneyMetric({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: TextStyleHelper.instance.body8BlackPlusJakartaSans.copyWith(color: Color(0xFF94A3B8))),
          const SizedBox(height: 5),
          Row(children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(width: 5),
            Expanded(
              child: Text(value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyleHelper.instance.body11BlackPlusJakartaSans),
            ),
          ]),
        ],
      );
}

class _LiveTrackingPreview extends StatelessWidget {
  const _LiveTrackingPreview({required this.morning, required this.onTap});
  final bool morning;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          color: const Color(0xFFDDECE8),
          border: Border.all(color: const Color(0xFFBBD6CF)),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: Stack(children: [
            SizedBox(
              width: double.infinity,
              height: 150,
              child: CustomPaint(
                  painter: _TransportMapPainter(progress: morning ? .47 : .08)),
            ),
            Positioned(
              left: 15,
              top: 14,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .92),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(children: [
                  Icon(Icons.satellite_alt_rounded,
                      color: Color(0xFF087D68), size: 14),
                  SizedBox(width: 5),
                  Text('Live GPS map',
                      style:
                          TextStyleHelper.instance.body9BlackPlusJakartaSans),
                ]),
              ),
            ),
            Positioned(
              left: 14,
              right: 14,
              bottom: 12,
              child: FilledButton.icon(
                onPressed: onTap,
                style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF142E36)),
                icon: const Icon(Icons.near_me_rounded, size: 17),
                label: Text('Open live bus tracking'),
              ),
            ),
          ]),
        ),
      );
}

class _StudentStopCard extends StatelessWidget {
  const _StudentStopCard({required this.morning});
  final bool morning;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFFF5DE), Color(0xFFFFFAF0)],
          ),
          borderRadius: BorderRadius.circular(21),
          border: Border.all(color: const Color(0xFFF0D494)),
        ),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(11),
            decoration: const BoxDecoration(
                color: Color(0xFFFFE7AD), shape: BoxShape.circle),
            child: const Icon(Icons.person_pin_circle_rounded,
                color: Color(0xFFB66B08), size: 25),
          ),
          const SizedBox(width: 11),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('YOUR ASSIGNED STOP',
                  style: TextStyleHelper.instance.body8BlackPlusJakartaSans.copyWith(color: Color(0xFFB66B08), letterSpacing: .7)),
              const SizedBox(height: 3),
              Text('Central Park Stop',
                  style: TextStyleHelper.instance.body15BlackPlusJakartaSans),
              Text(
                  morning
                      ? 'Bus arrives in approximately 6 minutes'
                      : 'Expected drop at 3:18 PM',
                  style:
                      TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: Color(0xFF745D38))),
            ]),
          ),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(morning ? '7:18' : '3:18',
                style: TextStyleHelper.instance.title19BlackPlusJakartaSans.copyWith(color: Color(0xFF9A5C08))),
            Text(morning ? 'AM' : 'PM',
                style: TextStyleHelper.instance.body9ExtraBoldPlusJakartaSans.copyWith(color: Color(0xFFB66B08))),
          ]),
        ]),
      );
}

class _BusRouteTimeline extends StatelessWidget {
  const _BusRouteTimeline({required this.stops});
  final List<_BusStop> stops;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xFFE1E5E6)),
        ),
        child: Column(
          children: stops.asMap().entries.map((entry) {
            final stop = entry.value;
            final completed = stop.state == _BusStopState.completed;
            final current = stop.state == _BusStopState.current;
            final color = current
                ? const Color(0xFF3157C8)
                : completed
                    ? const Color(0xFF07966C)
                    : const Color(0xFFBCC4CC);
            return IntrinsicHeight(
              child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: 24,
                      child: Column(children: [
                        Container(
                          width: current ? 18 : 14,
                          height: current ? 18 : 14,
                          decoration: BoxDecoration(
                            color: current ? Colors.white : color,
                            shape: BoxShape.circle,
                            border: current
                                ? Border.all(color: color, width: 4)
                                : null,
                          ),
                        ),
                        if (entry.key != stops.length - 1)
                          Expanded(
                            child: Container(
                              width: 2,
                              color: completed || current
                                  ? const Color(0xFF90CDBB)
                                  : const Color(0xFFDDE2E6),
                            ),
                          ),
                      ]),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Row(children: [
                          Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(children: [
                                    Flexible(
                                      child: Text(stop.name,
                                          style: TextStyleHelper.instance.body11RegularPlusJakartaSans.copyWith(color: current
                                                  ? const Color(0xFF1E3A65)
                                                  : const Color(0xFF334155), fontWeight:
                                                  current || stop.isStudentStop
                                                      ? FontWeight.w900
                                                      : FontWeight.w700)),
                                    ),
                                    if (current) ...[
                                      const SizedBox(width: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFE8EEFF),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Text('BUS HERE',
                                            style: TextStyleHelper.instance.body7BlackPlusJakartaSans.copyWith(color: Color(0xFF3157C8))),
                                      ),
                                    ],
                                  ]),
                                  if (stop.isStudentStop)
                                    Text('Marcus’s pickup / drop point',
                                        style: TextStyleHelper.instance.body8RegularPlusJakartaSans.copyWith(color: Color(0xFFB66B08))),
                                ]),
                          ),
                          Text(stop.time,
                              style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color:
                                      current ? color : const Color(0xFF64748B), fontWeight: current
                                      ? FontWeight.w900
                                      : FontWeight.w700)),
                        ]),
                      ),
                    ),
                  ]),
            );
          }).toList(),
        ),
      );
}

class _BusDetailsCard extends StatelessWidget {
  const _BusDetailsCard();

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: const Color(0xFF17262D),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(children: [
          Row(children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: Colors.white10,
              child:
                  Icon(Icons.airport_shuttle_rounded, color: Color(0xFF82DFC4)),
            ),
            SizedBox(width: 11),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Bus 24 · Route 12',
                        style: TextStyleHelper.instance.body15BlackPlusJakartaSans.copyWith(color: Colors.white)),
                    Text('Registration TS 09 AB 2412',
                        style: TextStyleHelper.instance.body10RegularPlusJakartaSans.copyWith(color: Colors.white54)),
                  ]),
            ),
            Icon(Icons.gps_fixed_rounded, color: Color(0xFF82DFC4), size: 20),
          ]),
          SizedBox(height: 15),
          Divider(color: Colors.white12, height: 1),
          SizedBox(height: 14),
          Row(children: [
            Expanded(
                child: _DarkBusMetric(label: 'VEHICLE', value: 'Tata Starbus')),
            Expanded(
                child: _DarkBusMetric(label: 'CAPACITY', value: '42 seats')),
            Expanded(
                child:
                    _DarkBusMetric(label: 'EMERGENCY', value: '040 4455 2200')),
          ]),
        ]),
      );
}

class _DarkBusMetric extends StatelessWidget {
  const _DarkBusMetric({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: TextStyleHelper.instance.body7BlackPlusJakartaSans.copyWith(color: Colors.white38)),
          const SizedBox(height: 4),
          Text(value,
              style: TextStyleHelper.instance.body9BoldPlusJakartaSans.copyWith(color: Colors.white)),
        ],
      );
}

class _TransportCrewCard extends StatelessWidget {
  const _TransportCrewCard();

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xFFE1E5E6)),
        ),
        child: Column(children: [
          _CrewMember(
            initials: 'RK',
            name: 'Ramesh Kumar',
            role: 'Driver · Employee TR-1042',
            phone: '+91 90000 12345',
            color: Color(0xFF3157C8),
          ),
          Divider(height: 1, indent: 16, endIndent: 16),
          _CrewMember(
            initials: 'SL',
            name: 'Sunita Lakshmi',
            role: 'Bus attendant · Employee TR-1088',
            phone: '+91 90000 67890',
            color: Color(0xFF8A43C6),
          ),
        ]),
      );
}

class _CrewMember extends StatelessWidget {
  const _CrewMember({
    required this.initials,
    required this.name,
    required this.role,
    required this.phone,
    required this.color,
  });
  final String initials;
  final String name;
  final String role;
  final String phone;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(15),
        child: Row(children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: color.withValues(alpha: .1),
            child: Text(initials,
                style: TextStyle(color: color, fontWeight: FontWeight.w900)),
          ),
          const SizedBox(width: 11),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(name,
                  style: TextStyleHelper.instance.body13BlackPlusJakartaSans),
              Text(role,
                  style:
                      TextStyleHelper.instance.body9RegularPlusJakartaSans.copyWith(color: Color(0xFF64748B))),
              const SizedBox(height: 3),
              Text(phone,
                  style: TextStyleHelper.instance.body10ExtraBoldPlusJakartaSans.copyWith(color: color)),
            ]),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: .08),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.phone_outlined, color: color, size: 18),
          ),
        ]),
      );
}

class _LiveBusTrackingPage extends StatefulWidget {
  const _LiveBusTrackingPage({
    required this.morning,
    required this.stops,
  });
  final bool morning;
  final List<_BusStop> stops;

  @override
  State<_LiveBusTrackingPage> createState() => _LiveBusTrackingPageState();
}

class _LiveBusTrackingPageState extends State<_LiveBusTrackingPage> {
  late Timer _refreshTimer;
  late DateTime _lastUpdated;

  @override
  void initState() {
    super.initState();
    _lastUpdated = DateTime.now();
    _refreshTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      if (mounted) setState(() => _lastUpdated = DateTime.now());
    });
  }

  @override
  void dispose() {
    _refreshTimer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFFF4F7F6),
        appBar: AppBar(title: Text('Live bus tracking')),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 30),
          children: [
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFDDECE8),
                borderRadius: BorderRadius.circular(25),
                border: Border.all(color: const Color(0xFFBDD4CE)),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(25),
                child: Stack(children: [
                  SizedBox(
                    width: double.infinity,
                    height: 310,
                    child: CustomPaint(
                      painter: _TransportMapPainter(
                          progress: widget.morning ? .47 : .08),
                    ),
                  ),
                  Positioned(
                    left: 14,
                    top: 14,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 7),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .94),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Row(children: [
                        Icon(Icons.gps_fixed_rounded,
                            color: Color(0xFF07966C), size: 15),
                        SizedBox(width: 5),
                        Text('GPS LIVE',
                            style: TextStyleHelper.instance.body9BlackPlusJakartaSans.copyWith(color: Color(0xFF07966C))),
                      ]),
                    ),
                  ),
                  Positioned(
                    right: 14,
                    top: 14,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 9, vertical: 7),
                      decoration: BoxDecoration(
                        color: const Color(0xFF17262D),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Text(DateFormat('hh:mm:ss a').format(_lastUpdated),
                          style: TextStyleHelper.instance.body9ExtraBoldPlusJakartaSans.copyWith(color: Colors.white)),
                    ),
                  ),
                  Positioned(
                    left: 14,
                    right: 14,
                    bottom: 14,
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .95),
                        borderRadius: BorderRadius.circular(17),
                      ),
                      child: Row(children: [
                        const CircleAvatar(
                          radius: 20,
                          backgroundColor: Color(0xFFE5F7F1),
                          child: Icon(Icons.directions_bus_filled_rounded,
                              color: Color(0xFF087D68)),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                    widget.morning
                                        ? 'Approaching Central Park Stop'
                                        : 'Waiting at Orison School Campus',
                                    style: TextStyleHelper.instance.body12BlackPlusJakartaSans),
                                Text(
                                    widget.morning
                                        ? '1.8 km away · Normal traffic'
                                        : 'Evening trip starts at 2:45 PM',
                                    style: TextStyleHelper.instance.body9RegularPlusJakartaSans.copyWith(color: Color(0xFF64748B))),
                              ]),
                        ),
                        Column(children: [
                          Text(widget.morning ? '6' : '—',
                              style: TextStyleHelper.instance.title21BlackPlusJakartaSans.copyWith(color: Color(0xFFD57912), height: 1)),
                          Text(widget.morning ? 'MIN' : 'MIN',
                              style: TextStyleHelper.instance.body8BlackPlusJakartaSans.copyWith(color: Color(0xFFD57912))),
                        ]),
                      ]),
                    ),
                  ),
                ]),
              ),
            ),
            const SizedBox(height: 15),
            _StudentStopCard(morning: widget.morning),
            const SizedBox(height: 20),
            Text('Complete route',
                style: TextStyleHelper.instance.title18BlackPlusJakartaSans),
            const SizedBox(height: 11),
            _BusRouteTimeline(stops: widget.stops),
          ],
        ),
      );
}

class _TransportMapPainter extends CustomPainter {
  const _TransportMapPainter({required this.progress});
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final roadPaint = Paint()
      ..color = const Color(0xFFCADBD6)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    for (var i = 0; i < 6; i++) {
      final y = size.height * (.12 + i * .16);
      canvas.drawLine(Offset(0, y), Offset(size.width, y + 24), roadPaint);
    }
    for (var i = 0; i < 5; i++) {
      final x = size.width * (.08 + i * .23);
      canvas.drawLine(Offset(x, 0), Offset(x + 45, size.height), roadPaint);
    }

    final route = Path()
      ..moveTo(size.width * .08, size.height * .78)
      ..cubicTo(size.width * .25, size.height * .72, size.width * .24,
          size.height * .38, size.width * .46, size.height * .44)
      ..cubicTo(size.width * .67, size.height * .5, size.width * .68,
          size.height * .18, size.width * .92, size.height * .22);
    final routePaint = Paint()
      ..color = const Color(0xFF159574)
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawPath(route, routePaint);

    final metrics = route.computeMetrics().first;
    final busPosition =
        metrics.getTangentForOffset(metrics.length * progress)!.position;
    canvas.drawCircle(
        busPosition, 16, Paint()..color = Colors.white.withValues(alpha: .95));
    canvas.drawCircle(
        busPosition, 11, Paint()..color = const Color(0xFFC91425));
    canvas.drawCircle(Offset(size.width * .80, size.height * .29), 10,
        Paint()..color = Colors.white);
    canvas.drawCircle(Offset(size.width * .80, size.height * .29), 6,
        Paint()..color = const Color(0xFFD57912));
  }

  @override
  bool shouldRepaint(covariant _TransportMapPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

