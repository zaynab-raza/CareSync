import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/theme/app_theme.dart';
import '../../app/theme/colors.dart';
import '../../app/widgets/care_sync_card.dart';
import '../../app/widgets/care_sync_nav_bar.dart';
import '../../models/vault_document.dart';
import '../../models/visit_summary.dart';

/// Penpot "Home" (390x950). Real copy from the design file.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.navIndex = 0, this.onNavTap});

  final int navIndex;
  final ValueChanged<int>? onNavTap;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: CareSyncSpacing.section),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _HomeHeader(
                    searchController: _searchController,
                    onSearchSubmitted: _submitHomeSearch,
                  ),
                  const SizedBox(height: CareSyncSpacing.section),
                  _DoseHero(),
                  const SizedBox(height: 29),
                  _QuickActions(
                    onUploadRecord: () => _navigateToVaultAndUpload(context),
                    onFindCare: () => Navigator.pushNamed(context, '/explore'),
                    onVisitSummary: () => Navigator.pushNamed(context, '/visit-summary'),
                  ),
                  const SizedBox(height: CareSyncSpacing.section),
                  _AppointmentRow(),
                  const SizedBox(height: CareSyncSpacing.section),
                  _Vault(onNavTap: widget.onNavTap),
                  const SizedBox(height: CareSyncSpacing.section),
                  _WeekCard(),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: CareSyncNavBar(currentIndex: widget.navIndex, onTap: widget.onNavTap),
    );
  }

  /// Opens Healthcare Finder, passing the trimmed query when
  /// non-empty. No location/API request is triggered from Home.
  void _submitHomeSearch(String value) {
    final query = value.trim();
    Navigator.pushNamed(context, '/explore', arguments: query.isEmpty ? null : query);
  }

  void _navigateToVaultAndUpload(BuildContext context) {
    // Navigate to vault screen and trigger upload after a brief delay
    Navigator.pushNamed(context, '/vault').then((_) {
      // The vault screen will handle the upload via its own UI
    });
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({this.searchController, this.onSearchSubmitted});

  final TextEditingController? searchController;
  final ValueChanged<String>? onSearchSubmitted;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            CareSyncColors.headerDarkStart,
            CareSyncColors.headerDarkMid,
            CareSyncColors.headerDarkEnd,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 40, 20, 64),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.menu, size: 22, color: Colors.white),
              const SizedBox(width: 11),
              Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: const BoxDecoration(color: CareSyncColors.pale, shape: BoxShape.circle),
                child: const Icon(Icons.add, size: 16, color: CareSyncColors.ink),
              ),
              const SizedBox(width: 11),
              const Text('CareSync', style: TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w800, fontSize: 19, color: Colors.white)),
              const Spacer(),
              _Chip(label: 'Health Card', light: true),
            ],
          ),
          const SizedBox(height: 18),
          const Text('WEDNESDAY, 2 DECEMBER', style: TextStyle(fontFamily: 'InterTight', fontWeight: FontWeight.w700, fontSize: 8.5, letterSpacing: 1.2, color: CareSyncColors.accent)),
          const SizedBox(height: 7),
          const Text('Good morning, User', style: TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w800, fontSize: 28, color: Colors.white)),
          const SizedBox(height: 10),
          Container(
            height: 46,
            padding: const EdgeInsets.symmetric(horizontal: 17),
            decoration: BoxDecoration(color: CareSyncColors.surface, borderRadius: BorderRadius.circular(999)),
            child: Row(children: [
              const Icon(Icons.search, size: 16, color: CareSyncColors.inkFaint),
              const SizedBox(width: 11),
              Expanded(
                child: TextField(
                  controller: searchController,
                  onSubmitted: onSearchSubmitted,
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    hintText: 'Find nearby doctor',
                    hintStyle: TextStyle(fontFamily: 'InterTight', fontSize: 12.5, color: CareSyncColors.inkFaint),
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                  style: const TextStyle(fontFamily: 'InterTight', fontSize: 12.5, color: CareSyncColors.ink),
                ),
              ),
              const SizedBox(width: 6),
              SizedBox(
                width: 28,
                height: 28,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: CareSyncColors.pale, shape: BoxShape.circle),
                  child: Icon(Icons.my_location, size: 14, color: CareSyncColors.ink),
                ),
              ),
            ]),
          ),
        ],
      ),
    );
  }
}

class _DoseHero extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: CareSyncCard.hero(
        // Penpot: hero starts at y234 while the 260px header ends at y260.
        margin: const EdgeInsets.only(top: -26),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: const [
              _SectionLabel('NEXT DOSE'),
              Spacer(),
              _TimePill(label: '9:00 AM'),
            ]),
            const SizedBox(height: 20),
            Row(
              children: [
                const _MedIcon(),
                const SizedBox(width: 13),
                const Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Vitamin D3', style: TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w800, fontSize: 22, color: CareSyncColors.ink)),
                    SizedBox(height: 4),
                    Text('1 capsule · After breakfast', style: TextStyle(fontFamily: 'InterTight', fontSize: 10.5, color: CareSyncColors.inkMuted)),
                  ]),
                ),
                const _DoseBadge(label: '2/3'),
              ],
            ),
            const SizedBox(height: 20),
            const _GradientPill(label: 'Mark as taken'),
            const SizedBox(height: 20),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: const [
              Text('Snooze 15 min', style: TextStyle(fontFamily: 'InterTight', fontWeight: FontWeight.w600, fontSize: 10.5, color: CareSyncColors.inkMuted)),
              SizedBox(width: 30),
              Text('Skip dose', style: TextStyle(fontFamily: 'InterTight', fontWeight: FontWeight.w600, fontSize: 10.5, color: CareSyncColors.inkMuted)),
            ]),
          ],
        ),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({required this.onUploadRecord, required this.onFindCare, required this.onVisitSummary});

  final VoidCallback onUploadRecord;
  final VoidCallback onFindCare;
  final VoidCallback onVisitSummary;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          Row(
            children: [
              const Expanded(child: _QuickPill(icon: Icons.add, label: 'Add medicine')),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickPill(icon: Icons.upload_file_outlined, label: 'Upload record', onTap: onUploadRecord),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _QuickPill(icon: Icons.search, label: 'Find care', onTap: onFindCare)),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickPill(
                  icon: Icons.event_note_outlined,
                  label: 'Doctor Visit Summary',
                  onTap: onVisitSummary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickPill extends StatelessWidget {
  const _QuickPill({required this.icon, required this.label, this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: CareSyncColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: CareSyncColors.accentPale),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 15, color: CareSyncColors.ink),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Manrope',
                  fontWeight: FontWeight.w600,
                  fontSize: 10.5,
                  color: CareSyncColors.ink,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Appointment reminder card: shows the saved upcoming appointment
/// (today or later) from [VisitSummaryStore], or an empty state when
/// there is none. Tapping opens Doctor Visit Summary to view/edit it.
class _AppointmentRow extends StatelessWidget {
  static const List<String> _monthAbbr = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  /// The saved appointment if it counts as upcoming: it must have
  /// a date, and that date must be today or in the future.
  /// Past-dated or undated appointments are not upcoming.
  static VisitSummary? _upcomingAppointment(VisitSummary summary) {
    final date = summary.appointmentDate;
    if (!summary.hasAppointment || date == null) return null;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(date.year, date.month, date.day);
    if (day.isBefore(today)) return null;
    return summary;
  }

  /// 'HH:mm' (24-hour) to e.g. '10:30 AM'; '' when unparseable.
  static String _formatTime12h(String hhmm) {
    final parts = hhmm.split(':');
    if (parts.length != 2) return '';
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return '';
    final suffix = hour >= 12 ? 'PM' : 'AM';
    var hour12 = hour % 12;
    if (hour12 == 0) hour12 = 12;
    return '$hour12:${minute.toString().padLeft(2, '0')} $suffix';
  }

  /// e.g. 'Dr. Chen · Dec 3, 10:30 AM · City Clinic'
  static String _subtitle(VisitSummary appointment) {
    final parts = <String>[];
    if (appointment.doctorName.trim().isNotEmpty) parts.add(appointment.doctorName.trim());
    final date = appointment.appointmentDate;
    if (date != null) {
      var dateText = '${_monthAbbr[date.month - 1]} ${date.day}';
      final timeText = _formatTime12h(appointment.appointmentTime);
      if (timeText.isNotEmpty) dateText = '$dateText, $timeText';
      parts.add(dateText);
    }
    if (appointment.clinic.trim().isNotEmpty) parts.add(appointment.clinic.trim());
    return parts.join(' · ');
  }

  static Widget _badge(VisitSummary? appointment) {
    return Container(
      width: 34,
      height: 38,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: CareSyncColors.pale, borderRadius: BorderRadius.circular(10)),
      child: appointment != null && appointment.appointmentDate != null
          ? Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _monthAbbr[appointment.appointmentDate!.month - 1].toUpperCase(),
                  style: const TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w700, fontSize: 7, color: CareSyncColors.ink),
                ),
                Text(
                  '${appointment.appointmentDate!.day}',
                  style: const TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w800, fontSize: 14, color: CareSyncColors.ink),
                ),
              ],
            )
          : const Icon(Icons.event_outlined, size: 16, color: CareSyncColors.inkMuted),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Consumer<VisitSummaryStore>(
        builder: (context, store, _) {
          final appointment = _upcomingAppointment(store.summary);
          return CareSyncCard(
            radius: CareSyncRadius.lg,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            onTap: () => Navigator.pushNamed(context, '/visit-summary'),
            child: Row(
              children: [
                _badge(appointment),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        appointment != null ? 'Appointment reminder' : 'No upcoming appointment',
                        style: const TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w700, fontSize: 11.5, color: CareSyncColors.ink),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        appointment != null ? _subtitle(appointment) : 'Tap to add your next visit',
                        style: const TextStyle(fontFamily: 'InterTight', fontSize: 9.5, color: CareSyncColors.inkMuted),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, size: 14, color: CareSyncColors.inkMuted),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Vault extends StatelessWidget {
  const _Vault({this.onNavTap});
  final ValueChanged<int>? onNavTap;

  @override
  Widget build(BuildContext context) {
    return Consumer<DocumentStore>(
      builder: (context, store, _) {
        final docCount = store.documentCount;
        final prescriptionCount = store.prescriptionCount;
        final medicalReportCount = store.medicalReportCount;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: CareSyncCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(
                children: [
                  const Text(
                    'Medical vault',
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: CareSyncColors.ink,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => Navigator.pushNamed(context, '/vault'),
                    child: const Text(
                      'View all',
                      style: TextStyle(
                        fontFamily: 'InterTight',
                        fontSize: 10,
                        color: CareSyncColors.inkMuted,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: Column(children: [
                  Text(docCount.toString(), style: const TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w800, fontSize: 18, color: CareSyncColors.ink)),
                  const SizedBox(height: 2),
                  Text('Documents', style: const TextStyle(fontFamily: 'InterTight', fontSize: 9.5, color: CareSyncColors.inkMuted)),
                ])),
                Expanded(child: Column(children: [
                  Text(prescriptionCount.toString(), style: const TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w800, fontSize: 18, color: CareSyncColors.ink)),
                  const SizedBox(height: 2),
                  Text('Prescriptions', style: const TextStyle(fontFamily: 'InterTight', fontSize: 9.5, color: CareSyncColors.inkMuted)),
                ])),
                Expanded(child: Column(children: [
                  Text(medicalReportCount.toString(), style: const TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w800, fontSize: 18, color: CareSyncColors.ink)),
                  const SizedBox(height: 2),
                  Text('Reports', style: const TextStyle(fontFamily: 'InterTight', fontSize: 9.5, color: CareSyncColors.inkMuted)),
                ])),
              ]),
            ]),
          ),
        );
      },
    );
  }
}

class _WeekCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: CareSyncCard(
        child: Row(children: [
          const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('This week', style: TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w700, fontSize: 12.5, color: CareSyncColors.ink)),
            SizedBox(height: 2),
            Text('6 of 7 doses taken', style: TextStyle(fontFamily: 'InterTight', fontSize: 10, color: CareSyncColors.inkMuted)),
          ]),
          const Spacer(),
          for (final d in days)
            Padding(padding: const EdgeInsets.symmetric(horizontal: 3), child: Column(children: [
              Text(d, style: const TextStyle(fontFamily: 'InterTight', fontSize: 8.5, color: CareSyncColors.inkMuted)),
              const SizedBox(height: 4),
              Container(width: 18, height: 18, decoration: BoxDecoration(shape: BoxShape.circle, color: CareSyncColors.pale)),
            ])),
        ]),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, this.light = false});
  final String label;
  final bool light;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
      decoration: BoxDecoration(color: CareSyncColors.surface, borderRadius: BorderRadius.circular(999)),
      child: Text(label, style: const TextStyle(fontFamily: 'InterTight', fontWeight: FontWeight.w600, fontSize: 9.5, color: CareSyncColors.ink)),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Text(text, style: const TextStyle(fontFamily: 'InterTight', fontWeight: FontWeight.w700, fontSize: 8.5, letterSpacing: 1, color: CareSyncColors.inkMuted));
}

class _TimePill extends StatelessWidget {
  const _TimePill({required this.label});
  final String label;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(color: CareSyncColors.pale, borderRadius: BorderRadius.circular(999)),
        child: Text(label, style: const TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w700, fontSize: 10, color: CareSyncColors.ink)),
      );
}

class _MedIcon extends StatelessWidget {
  const _MedIcon();
  @override
  Widget build(BuildContext context) => Container(
        width: 40, height: 40, alignment: Alignment.center,
        decoration: BoxDecoration(color: CareSyncColors.pale, borderRadius: BorderRadius.circular(12)),
        child: const Icon(Icons.medication_outlined, size: 20, color: CareSyncColors.ink),
      );
}

class _DoseBadge extends StatelessWidget {
  const _DoseBadge({required this.label});
  final String label;
  @override
  Widget build(BuildContext context) => Container(
        width: 56,
        height: 56,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            colors: [CareSyncColors.badgeStart, CareSyncColors.badgeEnd],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(color: CareSyncColors.pale),
        ),
        child: Text(label, style: const TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w800, fontSize: 14, color: Colors.white)),
      );
}

class _GradientPill extends StatelessWidget {
  const _GradientPill({required this.label});
  final String label;
  @override
  Widget build(BuildContext context) => Container(
        height: 46,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          gradient: const LinearGradient(
            colors: [CareSyncColors.actionStart, CareSyncColors.actionEnd],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Text(label, style: const TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w700, fontSize: 12.5, color: Colors.white)),
      );
}
