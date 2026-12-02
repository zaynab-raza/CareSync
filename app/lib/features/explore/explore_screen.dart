import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../app/theme/colors.dart';
import '../../app/widgets/care_sync_header.dart';
import '../../app/widgets/care_sync_nav_bar.dart';

/// Penpot has no dedicated Explore board; "Find care" on Home maps here.
/// Minimal placeholder so the bottom-nav "Explore" tab works.
class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key, this.navIndex = 3, this.onNavTap});

  final int navIndex;
  final ValueChanged<int>? onNavTap;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CareSyncHeader(title: 'Explore'),
      body: Padding(
        padding: const EdgeInsets.all(CareSyncSpacing.page),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text('Nearby clinics, hospitals & pharmacies', style: TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w700, fontSize: 15.5, color: CareSyncColors.ink)),
            SizedBox(height: 8),
            Text('Healthcare discovery is part of Member 1 scope. Not built yet — no maps/location provider selected.', style: TextStyle(fontFamily: 'InterTight', fontSize: 11, color: CareSyncColors.inkMuted)),
          ],
        ),
      ),
      bottomNavigationBar: CareSyncNavBar(currentIndex: navIndex, onTap: onNavTap),
    );
  }
}
