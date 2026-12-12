import 'dart:async';
import 'package:flutter/material.dart';

import '../../../domain/models/room.dart';
import '../../../domain/models/room_search_criteria.dart';

/// Khối "Phòng trọ theo địa điểm" dạng Bento 5 ô (1 ô lớn trái + 4 ô phải 2x2),
/// tự động chuyển đổi ảnh phòng mượt mà sau mỗi 4 giây.
class LocationBentoSection extends StatefulWidget {
  final List<Room> allRooms;
  final ValueChanged<String> onSelectProvince;
  final VoidCallback onOpenAreaPicker;

  const LocationBentoSection({
    super.key,
    required this.allRooms,
    required this.onSelectProvince,
    required this.onOpenAreaPicker,
  });

  @override
  State<LocationBentoSection> createState() => _LocationBentoSectionState();
}

class _LocationBentoSectionState extends State<LocationBentoSection> {
  Timer? _timer;
  int _tick = 0;
  String? _hoveredProvince;

  static const List<String> _bentoProvinces = [
    'Hà Nội',
    'TP. Hồ Chí Minh',
    'Đà Nẵng',
    'Bình Dương',
    'Đồng Nai',
  ];

  static const List<String> _extraProvinces = [
    'Thừa Thiên Huế',
    'Nghệ An',
    'Hải Phòng',
    'Cần Thơ',
    'Khánh Hòa',
    'Lâm Đồng',
    'Quảng Ninh',
    'Thanh Hóa',
  ];

  static const Map<String, List<String>> _fallbackPhotos = {
    'TP. Hồ Chí Minh': [
      'https://images.unsplash.com/photo-1615874694520-474822394e73?auto=format&fit=crop&w=1200&h=800&q=80',
      'https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1200&h=800&q=80',
      'https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?auto=format&fit=crop&w=1200&h=800&q=80',
      'https://images.unsplash.com/photo-1560448075-bb485b067938?auto=format&fit=crop&w=1200&h=800&q=80',
    ],
    'Hà Nội': [
      'https://images.unsplash.com/photo-1598928506311-c55ded91a20c?auto=format&fit=crop&w=1200&h=800&q=80',
      'https://images.unsplash.com/photo-1586023492125-27b2c045efd7?auto=format&fit=crop&w=1200&h=800&q=80',
      'https://images.unsplash.com/photo-1616046229478-9901c5536a45?auto=format&fit=crop&w=1200&h=800&q=80',
      'https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?auto=format&fit=crop&w=1200&h=800&q=80',
    ],
    'Đà Nẵng': [
      'https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1200&h=800&q=80',
      'https://images.unsplash.com/photo-1617806118233-18e1de247200?auto=format&fit=crop&w=1200&h=800&q=80',
      'https://images.unsplash.com/photo-1560185007-cde436f6a4d0?auto=format&fit=crop&w=1200&h=800&q=80',
      'https://images.unsplash.com/photo-1600573472591-ee6b68d14c68?auto=format&fit=crop&w=1200&h=800&q=80',
    ],
    'Bình Dương': [
      'https://images.unsplash.com/photo-1616594039964-ae9021a400a0?auto=format&fit=crop&w=1200&h=800&q=80',
      'https://images.unsplash.com/photo-1595526114035-0d45ed16cfbf?auto=format&fit=crop&w=1200&h=800&q=80',
      'https://images.unsplash.com/photo-1524758631624-e2822e304c36?auto=format&fit=crop&w=1200&h=800&q=80',
      'https://images.unsplash.com/photo-1583847268964-b28dc8f51f92?auto=format&fit=crop&w=1200&h=800&q=80',
    ],
    'Đồng Nai': [
      'https://images.unsplash.com/photo-1567496898669-ee935f5f647a?auto=format&fit=crop&w=1200&h=800&q=80',
      'https://images.unsplash.com/photo-1544457070-4cd773b4d71e?auto=format&fit=crop&w=1200&h=800&q=80',
      'https://images.unsplash.com/photo-1615873968403-89e068629265?auto=format&fit=crop&w=1200&h=800&q=80',
      'https://images.unsplash.com/photo-1615874959474-d609969a20ed?auto=format&fit=crop&w=1200&h=800&q=80',
    ],
  };

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (mounted) {
        setState(() => _tick++);
        _precacheNextImages();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _precacheNextImages();
  }

  void _precacheNextImages() {
    for (int i = 0; i < _bentoProvinces.length; i++) {
      final prov = _bentoProvinces[i];
      final photos = _photosForProvince(prov);
      if (photos.isEmpty) continue;
      final nextUrl = photos[(_tick + 1 + i) % photos.length];
      if (nextUrl.startsWith('http')) {
        precacheImage(NetworkImage(nextUrl), context).catchError((_) {});
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  int _countRooms(String province) {
    return widget.allRooms
        .where((r) => VietnamAreaCatalog.matchesProvince(r.province, province))
        .length;
  }

  List<String> _photosForProvince(String province) {
    final urls = <String>[];
    for (final r in widget.allRooms) {
      if (VietnamAreaCatalog.matchesProvince(r.province, province) &&
          r.images.isNotEmpty) {
        final first = r.images.first.trim();
        if (first.startsWith('http') && !urls.contains(first)) {
          urls.add(first);
          if (urls.length >= 6) break;
        }
      }
    }
    final fallbacks = _fallbackPhotos[province] ?? const [];
    for (final fb in fallbacks) {
      if (!urls.contains(fb)) urls.add(fb);
    }
    return urls;
  }

  String _formatCount(int count) {
    final s = count.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return '${buf.toString()} tin đăng';
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isWide = screenWidth >= 760;

    return Container(
      padding: EdgeInsets.all(isWide ? 22 : 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Phòng trọ theo địa điểm',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1A1A2E),
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Khám phá phòng trọ nổi bật tại các tỉnh thành trên toàn quốc',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),
              OutlinedButton.icon(
                onPressed: widget.onOpenAreaPicker,
                icon: const Icon(Icons.map_outlined, size: 16),
                label: const Text(
                  'Chọn Tỉnh / Huyện',
                  style: TextStyle(fontSize: 12.5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (isWide)
            SizedBox(
              height: 332,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    flex: 5,
                    child: _buildBentoCard(_bentoProvinces[0], isHero: true, offsetSeed: 0),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 6,
                    child: Column(
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Expanded(
                                child: _buildBentoCard(_bentoProvinces[1], offsetSeed: 1),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildBentoCard(_bentoProvinces[2], offsetSeed: 2),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Expanded(
                          child: Row(
                            children: [
                              Expanded(
                                child: _buildBentoCard(_bentoProvinces[3], offsetSeed: 3),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildBentoCard(_bentoProvinces[4], offsetSeed: 4),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )
          else
            Column(
              children: [
                SizedBox(
                  height: 190,
                  width: double.infinity,
                  child: _buildBentoCard(_bentoProvinces[0], isHero: true, offsetSeed: 0),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 126,
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildBentoCard(_bentoProvinces[1], offsetSeed: 1),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildBentoCard(_bentoProvinces[2], offsetSeed: 2),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 126,
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildBentoCard(_bentoProvinces[3], offsetSeed: 3),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildBentoCard(_bentoProvinces[4], offsetSeed: 4),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _extraProvinces.map((prov) {
              final count = _countRooms(prov);
              return ActionChip(
                avatar: const Icon(
                  Icons.location_on_outlined,
                  size: 15,
                  color: Color(0xFF00796B),
                ),
                label: Text(
                  count > 0 ? '$prov ($count)' : prov,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1A1A2E),
                  ),
                ),
                backgroundColor: const Color(0xFFF3F7F6),
                side: BorderSide(color: Colors.grey.shade200),
                onPressed: () => widget.onSelectProvince(prov),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildBentoCard(
    String province, {
    bool isHero = false,
    required int offsetSeed,
  }) {
    final photos = _photosForProvince(province);
    final currentUrl = photos.isEmpty
        ? ''
        : photos[(_tick + offsetSeed) % photos.length];
    final count = _countRooms(province);
    final isHovered = _hoveredProvince == province;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hoveredProvince = province),
      onExit: (_) {
        if (_hoveredProvince == province) {
          setState(() => _hoveredProvince = null);
        }
      },
      child: GestureDetector(
        onTap: () => widget.onSelectProvince(province),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Stack(
            fit: StackFit.expand,
            children: [
              AnimatedScale(
                scale: isHovered ? 1.025 : 1.0,
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeOutCubic,
                child: _FadeOutThenInImage(imageUrl: currentUrl),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.60),
                      Colors.black.withValues(alpha: 0.14),
                      Colors.black.withValues(alpha: 0.30),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(isHero ? 16 : 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      province,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: isHero ? 18 : 14.5,
                        fontWeight: FontWeight.w800,
                        shadows: const [
                          Shadow(
                            color: Colors.black54,
                            blurRadius: 6,
                          ),
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _formatCount(count),
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.92),
                        fontSize: isHero ? 13 : 11.5,
                        fontWeight: FontWeight.w500,
                        shadows: const [
                          Shadow(
                            color: Colors.black54,
                            blurRadius: 4,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Hiệu ứng chuyển ảnh tuần tự: ảnh hiện tại mờ dần (fade-out) -> đổi sang ảnh mới -> hiện dần (fade-in).
class _FadeOutThenInImage extends StatefulWidget {
  final String imageUrl;

  const _FadeOutThenInImage({required this.imageUrl});

  @override
  State<_FadeOutThenInImage> createState() => _FadeOutThenInImageState();
}

class _FadeOutThenInImageState extends State<_FadeOutThenInImage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late String _displayedUrl;
  String? _pendingUrl;

  @override
  void initState() {
    super.initState();
    _displayedUrl = widget.imageUrl;
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
      reverseDuration: const Duration(milliseconds: 450),
      value: 1.0,
    );
    _opacity = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );
    _controller.addStatusListener(_handleStatus);
  }

  void _handleStatus(AnimationStatus status) {
    if (status == AnimationStatus.dismissed && _pendingUrl != null && mounted) {
      setState(() {
        _displayedUrl = _pendingUrl!;
        _pendingUrl = null;
      });
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(covariant _FadeOutThenInImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.imageUrl != oldWidget.imageUrl && widget.imageUrl != _displayedUrl) {
      _pendingUrl = widget.imageUrl;
      _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.removeStatusListener(_handleStatus);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFF0F3D39),
      child: FadeTransition(
        opacity: _opacity,
        child: _displayedUrl.isNotEmpty
            ? Image.network(
                _displayedUrl,
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
                gaplessPlayback: true,
                errorBuilder: (_, _, _) => const ColoredBox(
                  color: Color(0xFF134E4A),
                ),
              )
            : const ColoredBox(color: Color(0xFF134E4A)),
      ),
    );
  }
}
