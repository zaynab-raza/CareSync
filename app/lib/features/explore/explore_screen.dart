import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/theme/app_theme.dart';
import '../../app/theme/colors.dart';
import '../../app/widgets/care_sync_button.dart';
import '../../app/widgets/care_sync_card.dart';
import '../../app/widgets/care_sync_chip.dart';
import '../../app/widgets/care_sync_header.dart';
import '../../app/widgets/care_sync_nav_bar.dart';
import '../../models/healthcare_facility.dart';
import '../../services/healthcare_places_service.dart';
import '../../services/location_service.dart';

/// "Find care" on Home and the bottom-nav "Explore" tab map here.
///
/// Healthcare Finder: tap "Use my location" to load real nearby
/// facilities from the OpenStreetMap Overpass API. Search and
/// category filters run locally on the loaded results. List View
/// and an interactive OpenStreetMap (flutter_map) share the same
/// filtered facility list.
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key, this.navIndex = 3, this.onNavTap, this.initialQuery});

  final int navIndex;
  final ValueChanged<int>? onNavTap;

  /// Optional query seeded from Home search submission. Empty/null
  /// values are treated as no initial query.
  final String? initialQuery;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

enum _LoadState { initial, loading, success, error }

class _ExploreScreenState extends State<ExploreScreen> {
  final LocationService _locationService = const LocationService();
  final HealthcarePlacesService _placesService = HealthcarePlacesService();
  final MapController _mapController = MapController();

  List<HealthcareFacility> _facilities = const [];
  LatLng? _userLatLng;
  HealthcareFacility? _selectedFacility;
  _LoadState _state = _LoadState.initial;
  String? _errorMessage;
  bool _permissionPermanentlyDenied = false;

  FacilityCategory? _selectedCategory;
  String _searchQuery = '';
  bool _isMapView = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final query = widget.initialQuery?.trim();
    if (query != null && query.isNotEmpty) {
      _searchQuery = query;
      _searchController.text = query;
    }
    // Seeding the search text only — no location/facility loading here.
  }

  @override
  void dispose() {
    _searchController.dispose();
    _placesService.dispose();
    _mapController.dispose();
    super.dispose();
  }

  /// Facilities after local category + search filtering.
  /// Filtering never triggers a new API call.
  List<HealthcareFacility> get _filteredFacilities {
    var result = _facilities;

    if (_selectedCategory != null) {
      result = result.where((f) => f.category == _selectedCategory).toList();
    }

    final query = _searchQuery.trim().toLowerCase();
    if (query.isNotEmpty) {
      result = result.where((f) {
        final name = (f.name ?? '').toLowerCase();
        final category = f.category.label.toLowerCase();
        final address = (f.address ?? '').toLowerCase();
        return name.contains(query) || category.contains(query) || address.contains(query);
      }).toList();
    }

    return result;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CareSyncHeader(title: 'Explore'),
      body: ListView(
        padding: const EdgeInsets.all(CareSyncSpacing.page),
        children: [
          _Header(),
          const SizedBox(height: CareSyncSpacing.md),
          CareSyncButton(
            label: _state == _LoadState.loading ? 'Finding facilities…' : 'Use my location',
            icon: const Icon(Icons.my_location, size: 17),
            expanded: true,
            onPressed: _state == _LoadState.loading ? null : _loadFacilities,
          ),
          const SizedBox(height: CareSyncSpacing.md),
          _SearchField(
            controller: _searchController,
            hintText: 'Search hospitals, clinics, pharmacies',
            onChanged: _onSearchChanged,
          ),
          const SizedBox(height: CareSyncSpacing.md),
          _CategoryFilters(
            selectedCategory: _selectedCategory,
            onCategoryChanged: _onCategoryChanged,
          ),
          const SizedBox(height: CareSyncSpacing.md),
          _ViewToggle(
            isMapView: _isMapView,
            onViewChanged: _onViewChanged,
          ),
          const SizedBox(height: CareSyncSpacing.section),
          _buildContent(),
        ],
      ),
      bottomNavigationBar: CareSyncNavBar(currentIndex: widget.navIndex, onTap: widget.onNavTap),
    );
  }

  Widget _buildContent() {
    if (_isMapView) return _buildMapContent();

    switch (_state) {
      case _LoadState.initial:
        return const _StatusCard(
          icon: Icons.healing_outlined,
          title: 'No facilities to show yet',
          message: 'Tap "Use my location" and nearby hospitals, clinics, and pharmacies will appear here.',
        );
      case _LoadState.loading:
        return const _LoadingCard();
      case _LoadState.error:
        return _ErrorCard(
          message: _errorMessage ?? 'Something went wrong. Please try again.',
          permanentlyDenied: _permissionPermanentlyDenied,
          onRetry: _loadFacilities,
        );
      case _LoadState.success:
        if (_facilities.isEmpty) {
          return const _StatusCard(
            icon: Icons.search_off_outlined,
            title: 'No nearby facilities found',
            message: 'No hospitals, clinics, or pharmacies were found within 5 km of your location.',
          );
        }
        final filtered = _filteredFacilities;
        if (filtered.isEmpty) {
          return const _StatusCard(
            icon: Icons.search_off_outlined,
            title: 'No matching facilities',
            message: 'Try a different search term or category.',
          );
        }
        return _FacilityList(facilities: filtered);
    }
  }

  /// Map View content. Mirrors the List View load states so the user
  /// always sees consistent feedback. The interactive map is built
  /// only from already-loaded state — switching views never triggers
  /// a new location or Overpass request.
  Widget _buildMapContent() {
    switch (_state) {
      case _LoadState.initial:
        return const _StatusCard(
          icon: Icons.map_outlined,
          title: 'Map unavailable yet',
          message: 'Tap "Use my location" above and nearby facilities will appear on the map.',
        );
      case _LoadState.loading:
        return const _LoadingCard();
      case _LoadState.error:
        return _ErrorCard(
          message: _errorMessage ?? 'Something went wrong. Please try again.',
          permanentlyDenied: _permissionPermanentlyDenied,
          onRetry: _loadFacilities,
        );
      case _LoadState.success:
        if (_facilities.isEmpty) {
          return const _StatusCard(
            icon: Icons.search_off_outlined,
            title: 'No nearby facilities found',
            message: 'No hospitals, clinics, or pharmacies were found within 5 km of your location.',
          );
        }
        final filtered = _filteredFacilities;
        if (filtered.isEmpty) {
          return const _StatusCard(
            icon: Icons.search_off_outlined,
            title: 'No matching facilities',
            message: 'Try a different search term or category.',
          );
        }
        final center = _userLatLng;
        if (center == null) {
          // Defensive: success without a stored position should not
          // happen, but never crash or fake a location.
          return const _StatusCard(
            icon: Icons.location_off_outlined,
            title: 'Location unavailable',
            message: 'Your location could not be determined. Tap "Use my location" to try again.',
          );
        }
        return Column(
          children: [
            _FacilityMap(
              controller: _mapController,
              center: center,
              facilities: filtered,
              selectedId: _selectedFacility?.id,
              onMarkerTap: _onMarkerTap,
              onRecenter: _recenterMap,
            ),
            if (_selectedFacility != null) ...[
              const SizedBox(height: CareSyncSpacing.md),
              _FacilityTile(facility: _selectedFacility!),
            ],
          ],
        );
    }
  }

  Future<void> _loadFacilities() async {
    // Prevent duplicate simultaneous requests.
    if (_state == _LoadState.loading) return;

    setState(() {
      _state = _LoadState.loading;
      _errorMessage = null;
      _permissionPermanentlyDenied = false;
    });

    try {
      final position = await _locationService.getCurrentPosition();
      if (!mounted) return;

      final facilities = await _placesService.fetchNearbyFacilities(
        latitude: position.latitude,
        longitude: position.longitude,
      );
      if (!mounted) return;

      setState(() {
        _userLatLng = LatLng(position.latitude, position.longitude);
        _facilities = facilities;
        _selectedFacility = null;
        _state = _LoadState.success;
      });

      // If the map is already visible, recenter it on the fresh
      // position. (When switching to Map View later, initialCenter
      // handles first centering.) No new location request is made.
      if (_isMapView && mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _recenterMap();
        });
      }
    } on LocationServicesDisabledException catch (e) {
      if (!mounted) return;
      setState(() {
        _state = _LoadState.error;
        _errorMessage = e.toString();
      });
    } on LocationPermissionDeniedForeverException catch (e) {
      if (!mounted) return;
      setState(() {
        _state = _LoadState.error;
        _errorMessage = e.toString();
        _permissionPermanentlyDenied = true;
      });
    } on LocationPermissionDeniedException catch (e) {
      if (!mounted) return;
      setState(() {
        _state = _LoadState.error;
        _errorMessage = e.toString();
      });
    } on LocationUnavailableException catch (e) {
      if (!mounted) return;
      setState(() {
        _state = _LoadState.error;
        _errorMessage = e.toString();
      });
    } on HealthcarePlacesException catch (e) {
      if (!mounted) return;
      setState(() {
        _state = _LoadState.error;
        _errorMessage = e.toString();
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _state = _LoadState.error;
        _errorMessage = 'Something went wrong: $e';
      });
    }
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
      _clearSelectionIfFilteredOut();
    });
  }

  void _onCategoryChanged(FacilityCategory? category) {
    setState(() {
      _selectedCategory = category;
      _clearSelectionIfFilteredOut();
    });
  }

  /// Clears the map-selected facility if local filtering no longer
  /// includes it, so the detail card never shows stale results.
  /// Must be called after the filter fields above are updated.
  void _clearSelectionIfFilteredOut() {
    if (_selectedFacility != null && !_filteredFacilities.contains(_selectedFacility)) {
      _selectedFacility = null;
    }
  }

  void _onMarkerTap(HealthcareFacility facility) {
    setState(() {
      _selectedFacility = facility;
    });
  }

  /// Moves the map camera back to the stored user location.
  /// Uses the already-obtained position — no new location request.
  /// Safe no-op when no position has been stored yet.
  void _recenterMap() {
    final center = _userLatLng;
    if (center == null) return;
    _mapController.move(center, 14);
  }

  void _onViewChanged(bool isMapView) {
    setState(() {
      _isMapView = isMapView;
    });
  }
}

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Find nearby care',
          style: CareSyncTypography.display,
        ),
        const SizedBox(height: CareSyncSpacing.xs),
        Text(
          'Search for hospitals, clinics, and pharmacies near you.',
          style: CareSyncTypography.body,
        ),
      ],
    );
  }
}

/// Search field matching the Medical Vault pattern: white rounded
/// container with a search icon and borderless TextField.
class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.hintText,
    required this.onChanged,
  });

  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: CareSyncColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(Icons.search, size: 16, color: CareSyncColors.inkMuted),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: hintText,
                hintStyle: const TextStyle(
                  fontFamily: 'InterTight',
                  fontSize: 12,
                  color: CareSyncColors.inkMuted,
                ),
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
              style: const TextStyle(
                fontFamily: 'InterTight',
                fontSize: 12,
                color: CareSyncColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryFilters extends StatelessWidget {
  const _CategoryFilters({
    required this.selectedCategory,
    required this.onCategoryChanged,
  });

  /// Null means "All".
  final FacilityCategory? selectedCategory;
  final ValueChanged<FacilityCategory?> onCategoryChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      children: [
        CareSyncChip(
          label: 'All',
          active: selectedCategory == null,
          onTap: () => onCategoryChanged(null),
        ),
        CareSyncChip(
          label: 'Clinics',
          active: selectedCategory == FacilityCategory.clinic,
          onTap: () => onCategoryChanged(FacilityCategory.clinic),
        ),
        CareSyncChip(
          label: 'Hospitals',
          active: selectedCategory == FacilityCategory.hospital,
          onTap: () => onCategoryChanged(FacilityCategory.hospital),
        ),
        CareSyncChip(
          label: 'Pharmacies',
          active: selectedCategory == FacilityCategory.pharmacy,
          onTap: () => onCategoryChanged(FacilityCategory.pharmacy),
        ),
      ],
    );
  }
}

/// Segmented Map View / List View toggle styled like [CareSyncChip]:
/// active segment uses ink fill with white text, inactive uses pale.
class _ViewToggle extends StatelessWidget {
  const _ViewToggle({
    required this.isMapView,
    required this.onViewChanged,
  });

  final bool isMapView;
  final ValueChanged<bool> onViewChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: CareSyncColors.pale,
        borderRadius: BorderRadius.circular(CareSyncRadius.pill),
      ),
      child: Row(
        children: [
          Expanded(
            child: _ToggleSegment(
              icon: Icons.list,
              label: 'List View',
              active: !isMapView,
              onTap: () => onViewChanged(false),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _ToggleSegment(
              icon: Icons.map_outlined,
              label: 'Map View',
              active: isMapView,
              onTap: () => onViewChanged(true),
            ),
          ),
        ],
      ),
    );
  }
}

class _ToggleSegment extends StatelessWidget {
  const _ToggleSegment({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
        decoration: BoxDecoration(
          color: active ? CareSyncColors.ink : Colors.transparent,
          borderRadius: BorderRadius.circular(CareSyncRadius.pill),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 14,
              color: active ? CareSyncColors.surface : CareSyncColors.inkMuted,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: CareSyncTypography.chip.copyWith(
                color: active ? CareSyncColors.surface : CareSyncColors.inkMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FacilityList extends StatelessWidget {
  const _FacilityList({required this.facilities});

  final List<HealthcareFacility> facilities;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (int i = 0; i < facilities.length; i++) ...[
          _FacilityTile(facility: facilities[i]),
          if (i != facilities.length - 1) const SizedBox(height: CareSyncSpacing.md),
        ],
      ],
    );
  }
}

class _FacilityTile extends StatelessWidget {
  const _FacilityTile({required this.facility});

  final HealthcareFacility facility;

  IconData get _icon {
    switch (facility.category) {
      case FacilityCategory.hospital:
        return Icons.local_hospital_outlined;
      case FacilityCategory.clinic:
        return Icons.medical_services_outlined;
      case FacilityCategory.pharmacy:
        return Icons.local_pharmacy_outlined;
    }
  }

  /// True only when OpenStreetMap provides a non-blank phone number.
  bool get _hasPhone => facility.phone != null && facility.phone!.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return CareSyncCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: CareSyncColors.pale,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(_icon, size: 18, color: CareSyncColors.ink),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Name is shown only when OpenStreetMap has one.
                if (facility.name != null)
                  Text(
                    facility.name!,
                    style: CareSyncTypography.titleSmall,
                  ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: CareSyncColors.pale,
                        borderRadius: BorderRadius.circular(CareSyncRadius.pill),
                      ),
                      child: Text(
                        facility.category.label,
                        style: const TextStyle(
                          fontFamily: 'InterTight',
                          fontWeight: FontWeight.w600,
                          fontSize: 8.5,
                          color: CareSyncColors.ink,
                        ),
                      ),
                    ),
                  ],
                ),
                if (facility.address != null) ...[
                  const SizedBox(height: 6),
                  _InfoRow(icon: Icons.location_on_outlined, text: facility.address!),
                ],
                if (facility.phone != null) ...[
                  const SizedBox(height: 4),
                  _InfoRow(icon: Icons.phone_outlined, text: facility.phone!),
                ],
                if (facility.openingHours != null) ...[
                  const SizedBox(height: 4),
                  _InfoRow(icon: Icons.access_time_outlined, text: facility.openingHours!),
                ],
                const SizedBox(height: CareSyncSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: CareSyncButton(
                        label: 'Get Directions',
                        icon: const Icon(
                          Icons.directions_outlined,
                          size: 16,
                          color: CareSyncColors.surface,
                        ),
                        expanded: true,
                        onPressed: () => _openDirections(context, facility),
                      ),
                    ),
                    if (_hasPhone) ...[
                      const SizedBox(width: 8),
                      Expanded(
                        child: CareSyncButton(
                          label: 'Call Facility',
                          variant: CareSyncButtonVariant.outline,
                          icon: const Icon(Icons.phone_outlined, size: 16),
                          expanded: true,
                          onPressed: () => _callFacility(context, facility.phone!),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Opens Google Maps directions to the facility's actual coordinates.
///
/// No origin is hardcoded — Google Maps determines the starting
/// point from the device/browser location. Opens in the external
/// Maps app on Android, a new tab on Chrome.
Future<void> _openDirections(BuildContext context, HealthcareFacility facility) async {
  final uri = Uri.https('www.google.com', '/maps/dir/', {
    'api': '1',
    'destination': '${facility.latitude},${facility.longitude}',
  });

  bool launched;
  try {
    launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    launched = false;
  }

  if (!launched && context.mounted) {
    _showLaunchError(context, 'Could not open Google Maps directions. Please try again.');
  }
}

/// Opens the device dialer with the facility's number pre-filled.
/// Never places a call directly.
Future<void> _callFacility(BuildContext context, String phone) async {
  // Strip whitespace so the tel: URI is valid in dialers.
  final cleaned = phone.replaceAll(RegExp(r'\s+'), '');
  if (cleaned.isEmpty) return;

  final uri = Uri(scheme: 'tel', path: cleaned);

  bool launched;
  try {
    launched = await launchUrl(uri);
  } catch (_) {
    launched = false;
  }

  if (!launched && context.mounted) {
    _showLaunchError(context, 'Could not open the phone dialer for this number.');
  }
}

/// Shows a launch failure using the same floating snackbar pattern
/// as the Medical Vault error feedback.
void _showLaunchError(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message, style: CareSyncTypography.body.copyWith(color: CareSyncColors.surface)),
      backgroundColor: CareSyncColors.critical,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(CareSyncRadius.card)),
    ),
  );
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 13, color: CareSyncColors.inkMuted),
        const SizedBox(width: 6),
        Expanded(
          child: Text(text, style: CareSyncTypography.labelSmall),
        ),
      ],
    );
  }
}

/// Centered status card (initial / no-results states), following
/// the Medical Vault empty-state pattern.
class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return CareSyncCard(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: CareSyncColors.pale,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 28, color: CareSyncColors.inkMuted),
          ),
          const SizedBox(height: CareSyncSpacing.md),
          Text(title, style: CareSyncTypography.titleMedium),
          const SizedBox(height: CareSyncSpacing.xs),
          Text(
            message,
            textAlign: TextAlign.center,
            style: CareSyncTypography.body,
          ),
        ],
      ),
    );
  }
}

class _LoadingCard extends StatelessWidget {
  const _LoadingCard();

  @override
  Widget build(BuildContext context) {
    return const CareSyncCard(
      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Column(
        children: [
          SizedBox(
            width: 32,
            height: 32,
            child: CircularProgressIndicator(strokeWidth: 3, color: CareSyncColors.ink),
          ),
          SizedBox(height: CareSyncSpacing.md),
          Text('Finding nearby facilities…', style: CareSyncTypography.titleMedium),
        ],
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({
    required this.message,
    required this.permanentlyDenied,
    required this.onRetry,
  });

  final String message;
  final bool permanentlyDenied;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return CareSyncCard(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: CareSyncColors.pale,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.location_off_outlined,
              size: 28,
              color: CareSyncColors.inkMuted,
            ),
          ),
          const SizedBox(height: CareSyncSpacing.md),
          Text(
            permanentlyDenied ? 'Location permission needed' : 'Could not load facilities',
            textAlign: TextAlign.center,
            style: CareSyncTypography.titleMedium,
          ),
          const SizedBox(height: CareSyncSpacing.xs),
          Text(
            permanentlyDenied
                ? '$message To use Healthcare Finder, please enable location permission for CareSync in your device app settings, then return here and tap "Use my location" again.'
                : message,
            textAlign: TextAlign.center,
            style: CareSyncTypography.body,
          ),
          if (!permanentlyDenied) ...[
            const SizedBox(height: CareSyncSpacing.md),
            CareSyncButton(
              label: 'Try again',
              variant: CareSyncButtonVariant.outline,
              icon: const Icon(Icons.refresh, size: 16),
              onPressed: onRetry,
            ),
          ],
        ],
      ),
    );
  }
}

/// Interactive OpenStreetMap (flutter_map) with facility markers.
///
/// Bounded to a 320px-high rounded surface (same frame as the
/// previous placeholder) so map gestures stay contained within the
/// page ListView. Markers are built from the already-filtered
/// facility list — switching Map/List View never refetches data.
class _FacilityMap extends StatelessWidget {
  const _FacilityMap({
    required this.controller,
    required this.center,
    required this.facilities,
    required this.selectedId,
    required this.onMarkerTap,
    required this.onRecenter,
  });

  final MapController controller;

  /// Stored user position used for initial centering and recenter.
  final LatLng center;
  final List<HealthcareFacility> facilities;
  final String? selectedId;
  final ValueChanged<HealthcareFacility> onMarkerTap;
  final VoidCallback onRecenter;

  static IconData _iconFor(FacilityCategory category) {
    switch (category) {
      case FacilityCategory.hospital:
        return Icons.local_hospital_outlined;
      case FacilityCategory.clinic:
        return Icons.medical_services_outlined;
      case FacilityCategory.pharmacy:
        return Icons.local_pharmacy_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(CareSyncRadius.card),
      child: SizedBox(
        height: 320,
        child: Stack(
          children: [
            FlutterMap(
              mapController: controller,
              options: MapOptions(
                initialCenter: center,
                initialZoom: 14,
                // Prevent camera reset when the map scrolls in/out
                // of view inside the page ListView.
                keepAlive: true,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.caresync',
                ),
                MarkerLayer(
                  markers: [
                    // Stored user position.
                    Marker(
                      point: center,
                      width: 20,
                      height: 20,
                      child: Container(
                        decoration: BoxDecoration(
                          color: CareSyncColors.ink,
                          shape: BoxShape.circle,
                          border: Border.all(color: CareSyncColors.surface, width: 3),
                        ),
                      ),
                    ),
                    // Real facility markers from the filtered list.
                    for (final facility in facilities)
                      Marker(
                        point: LatLng(facility.latitude, facility.longitude),
                        width: 38,
                        height: 38,
                        child: GestureDetector(
                          onTap: () => onMarkerTap(facility),
                          child: _MarkerBadge(
                            icon: _iconFor(facility.category),
                            selected: facility.id == selectedId,
                          ),
                        ),
                      ),
                  ],
                ),
                const RichAttributionWidget(
                  attributions: [
                    TextSourceAttribution('OpenStreetMap contributors'),
                  ],
                ),
              ],
            ),
            Positioned(
              top: 12,
              right: 12,
              child: CareSyncIconButton(
                icon: Icons.my_location,
                tooltip: 'Center on my location',
                onPressed: onRecenter,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Circular category badge used as a map marker. Matches the
/// pale icon container styling of the list tiles; the selected
/// facility uses the ink fill to match active chip styling.
class _MarkerBadge extends StatelessWidget {
  const _MarkerBadge({required this.icon, required this.selected});

  final IconData icon;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: selected ? CareSyncColors.ink : CareSyncColors.surface,
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? CareSyncColors.ink : CareSyncColors.pale,
          width: 2,
        ),
        boxShadow: CareSyncShadow.standard,
      ),
      child: Icon(
        icon,
        size: 18,
        color: selected ? CareSyncColors.surface : CareSyncColors.ink,
      ),
    );
  }
}
