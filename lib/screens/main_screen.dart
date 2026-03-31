import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../models/fair_model.dart';
import '../services/location_service.dart';
import '../services/storage_service.dart';
import '../utils/constants.dart';
import 'history_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen>
    with SingleTickerProviderStateMixin {
  final LocationService _loc = LocationService();
  final MapController _mapController = MapController();

  LatLng _userPos = const LatLng(1.5348, 103.6825);
  String _address = "Fetching location...";
  int _totalPoints = 0;
  bool _isAtFair = false;
  bool _loading = false;

  Fair? _nearestFair;
  double _distanceToNearest = double.infinity;

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  static const Color _navy = Color(0xFF1746A2);
  static const Color _successGreen = Color(0xFF27500A);
  static const Color _successLight = Color(0xFFEAF3DE);
  static const Color _awayLight = Color(0xFFE6F1FB);
  static const Color _surfaceGray = Color(0xFFF4F6F9);

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _pulseAnimation = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _pulseController.repeat(reverse: true);
    _refreshData();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _refreshData() async {
    setState(() => _loading = true);
    try {
      final pos = await _loc.getCurrentLocation();
      final addr = await _loc.getAddress(pos.latitude, pos.longitude);
      final points = await StorageService.getTotalPoints();

      Fair? closest;
      double minDistance = double.infinity;

      for (var fair in AppConstants.allFairs) {
        double d = _loc.getDistance(
          pos.latitude,
          pos.longitude,
          fair.location.latitude,
          fair.location.longitude,
        );
        if (d < minDistance) {
          minDistance = d;
          closest = fair;
        }
      }

      if (!mounted) return;
      setState(() {
        _userPos = LatLng(pos.latitude, pos.longitude);
        _address = addr;
        _totalPoints = points;
        _nearestFair = closest;
        _distanceToNearest = minDistance;
        if (_nearestFair != null) {
          _isAtFair = _distanceToNearest <= _nearestFair!.radius;
        }
      });

      _mapController.move(_userPos, AppConstants.initialZoom);
    } catch (e) {
      debugPrint("Error: $e");
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // 1. One place only allowed to participate once
  // 2. Message shows on Top Center
  Future<void> _joinFair() async {
    if (_nearestFair == null || !_isAtFair) {
      _showTopSnack(
        "You are not within the ${_nearestFair?.radius.toInt() ?? 1000}m zone!",
        isError: true,
      );
      return;
    }

    // CHECK IF ALREADY JOINED
    bool alreadyJoined = await StorageService.hasJoined(_nearestFair!.name);
    if (alreadyJoined) {
      _showTopSnack(
        "You have already participated in this fair!",
        isError: true,
      );
      return;
    }

    await StorageService.saveParticipation(
      _nearestFair!.name,
      _nearestFair!.points,
    );

    if (!mounted) return;
    _refreshData();
    _showTopSnack("Success! +${_nearestFair!.points} pts earned.");
  }

  // Updated SnackBar to show at TOP CENTER (below appbar)
  void _showTopSnack(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: isError ? Colors.redAccent : _successGreen,
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.only(
          bottom:
              MediaQuery.of(context).size.height -
              730, // Calculated for Top Position
          left: 30,
          right: 30,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _zoom(double amount) {
    _mapController.move(
      _mapController.camera.center,
      _mapController.camera.zoom + amount,
    );
  }

  String get _distanceLabel {
    if (_distanceToNearest == double.infinity) return "—";
    if (_distanceToNearest >= 1000) {
      return "${(_distanceToNearest / 1000).toStringAsFixed(1)} km";
    }
    return "${_distanceToNearest.toInt()} m";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _surfaceGray,
      appBar: _buildAppBar(),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _userPos,
              initialZoom: AppConstants.initialZoom,
            ),
            children: [
              TileLayer(
                urlTemplate: AppConstants.mapUrl,
                subdomains: AppConstants.mapSubdomains,
                userAgentPackageName: AppConstants.userAgent,
              ),
              if (_nearestFair != null)
                CircleLayer(
                  circles: [
                    CircleMarker(
                      point: _nearestFair!.location,
                      radius: _nearestFair!.radius,
                      useRadiusInMeter: true,
                      color: _navy.withValues(alpha: 0.08),
                      borderColor: _navy.withValues(alpha: 0.5),
                      borderStrokeWidth: 1.5,
                    ),
                  ],
                ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: _userPos,
                    width: 60,
                    height: 60,
                    child: AnimatedBuilder(
                      animation: _pulseAnimation,
                      builder: (context, child) {
                        return Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: _navy.withValues(
                                  alpha: 0.15 * _pulseAnimation.value,
                                ),
                                shape: BoxShape.circle,
                              ),
                            ),
                            Container(
                              width: 14,
                              height: 14,
                              decoration: BoxDecoration(
                                color: _navy,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 2.5,
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  ...AppConstants.allFairs.map(
                    (fair) => Marker(
                      point: fair.location,
                      width: 44,
                      height: 44,
                      child: Icon(
                        Icons.school_rounded,
                        color: fair == _nearestFair
                            ? _navy
                            : Colors.grey.shade400,
                        size: 28,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          Positioned(left: 16, top: 16, child: _buildDistancePill()),
          Positioned(right: 16, top: 16, child: _buildMapControls()),
          if (_loading)
            const Center(child: CircularProgressIndicator(color: _navy)),
          Positioned(bottom: 0, left: 0, right: 0, child: _buildInfoCard()),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
      title: const Text(
        "Fair Tracker",
        style: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 20,
          color: Color(0xFF1A1A2E),
        ),
      ),
      leading: const SizedBox.shrink(),
      actions: [
        Container(
          margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: _navy,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Center(
            child: Text(
              "$_totalPoints pts",
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDistancePill() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8)],
      ),
      child: Text(
        _isAtFair ? "Inside fair zone" : "$_distanceLabel to fair",
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: _isAtFair ? _successGreen : _navy,
        ),
      ),
    );
  }

  Widget _buildMapControls() {
    return Column(
      children: [
        _mapControlBtn(Icons.add_rounded, () => _zoom(1)),
        const SizedBox(height: 8),
        _mapControlBtn(Icons.remove_rounded, () => _zoom(-1)),
        const SizedBox(height: 8),
        _mapControlBtn(Icons.my_location_rounded, _refreshData, accent: true),
      ],
    );
  }

  Widget _mapControlBtn(
    IconData icon,
    VoidCallback onTap, {
    bool accent = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: accent ? _navy : Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
        ),
        child: Icon(
          icon,
          color: accent ? Colors.white : Colors.blueGrey,
          size: 18,
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 20)],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _nearestFair?.name ?? "No fair found",
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      _address,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: _isAtFair ? _successLight : _awayLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  _isAtFair ? "At fair" : "Away",
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: _isAtFair ? _successGreen : _navy,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _isAtFair ? _joinFair : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: _isAtFair
                    ? _successGreen
                    : Colors.grey.shade300,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              child: Text(
                _isAtFair ? "Earn Points Now" : "Move closer to Join",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: OutlinedButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HistoryScreen()),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.grey.shade700,
                side: const BorderSide(color: Colors.grey),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history_rounded, size: 16),
                  SizedBox(width: 8),
                  Text(
                    "View participation history",
                    style: TextStyle(fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
