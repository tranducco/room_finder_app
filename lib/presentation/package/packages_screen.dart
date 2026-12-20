import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../data/package_service.dart';
import '../../domain/models/package_plan.dart';
import '../home/widgets/desktop_header.dart';
import '../home/widgets/home_app_footer.dart';
import '../widgets/app_back_button.dart';

class PackagesScreen extends StatefulWidget {
  final String? preselectedRoomId;
  final List<PackagePlan>? initialPlans;

  const PackagesScreen({
    super.key,
    this.preselectedRoomId,
    this.initialPlans,
  });

  @override
  State<PackagesScreen> createState() => _PackagesScreenState();
}

class _PackagesScreenState extends State<PackagesScreen> {
  late final PackageService _packageService = PackageService();
  late List<PackagePlan> _plans;
  late bool _isLoading;

  @override
  void initState() {
    super.initState();
    if (widget.initialPlans != null) {
      _plans = widget.initialPlans!;
      _isLoading = false;
    } else {
      _plans = PackagePlan.defaultPlans;
      _isLoading = true;
      _loadPlans();
    }
  }

  Future<void> _loadPlans() async {
    final plans = await _packageService.getPackagePlans();
    if (mounted) {
      setState(() {
        _plans = plans;
        _isLoading = false;
      });
    }
  }

  void _onSelectPlan(PackagePlan plan) {
    Navigator.pushNamed(
      context,
      '/order-confirmation',
      arguments: {
        'package': plan,
        'preselectedRoomId': widget.preselectedRoomId,
      },
    );
  }

  String _formatVnd(num amount) {
    return '${NumberFormat('#,###', 'vi_VN').format(amount.round())} đ';
  }

  String _buttonLabel(PackagePlan plan) {
    final lower = plan.name.toLowerCase();
    if (lower.startsWith('gói ')) {
      return 'Chọn ${plan.name[0].toLowerCase()}${plan.name.substring(1)}';
    }
    return 'Chọn ${plan.name}';
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth >= 900;
    final isDesktopHeader = screenWidth >= 850;
    final isTablet = screenWidth >= 720;

    final bodyContent = _isLoading
        ? const Center(
            child: CircularProgressIndicator(color: Color(0xFF0D8A6B)),
          )
        : SingleChildScrollView(
            child: Column(
              children: [
                // ─── HERO BANNER (FULL-WIDTH MINT GRADIENT) ───
                _buildHeroBanner(isDesktop: isDesktop, isTablet: isTablet),

                // ─── MAIN CONTENT (CARDS + BOTTOM INFO) ───
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1120),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        isDesktop ? 24 : 16,
                        28,
                        isDesktop ? 24 : 16,
                        40,
                      ),
                      child: Column(
                        children: [
                          // 3 Gói Đăng Tin (Đồng – Bạc – Vàng)
                            if (isDesktop)
                              IntrinsicHeight(
                                child: Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: _plans.asMap().entries.map((entry) {
                                    final idx = entry.key;
                                    final plan = entry.value;
                                    return Expanded(
                                      child: Padding(
                                        padding: EdgeInsets.only(
                                          left: idx == 0 ? 0 : 10,
                                          right:
                                              idx == _plans.length - 1 ? 0 : 10,
                                        ),
                                        child: _buildPlanCard(
                                          plan,
                                          equalHeight: true,
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              )
                            else
                              Column(
                                children: _plans.map((plan) {
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 20),
                                    child: _buildPlanCard(
                                      plan,
                                      equalHeight: false,
                                    ),
                                  );
                                }).toList(),
                              ),

                            const SizedBox(height: 28),

                            // 2 Card thông tin dưới: Thứ tự hiển thị tin đăng | Lưu ý
                            if (isTablet)
                              IntrinsicHeight(
                                child: Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Expanded(
                                      flex: 55,
                                      child: _buildPriorityOrderCard(),
                                    ),
                                    const SizedBox(width: 20),
                                    Expanded(
                                      flex: 45,
                                      child: _buildNotesCard(),
                                    ),
                                  ],
                                ),
                              )
                            else ...[
                              _buildPriorityOrderCard(),
                              const SizedBox(height: 16),
                              _buildNotesCard(),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                  const HomeAppFooter(),
                ],
              ),
            );

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAF9),
      appBar: isDesktopHeader
          ? null
          : AppBar(
              automaticallyImplyLeading: false,
              leading: const AppBackButton(color: Color(0xFF122026)),
              title: const Text(
                'Gói đăng tin VIP',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
              ),
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFF122026),
              elevation: 0,
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(1),
                child: Container(height: 1, color: const Color(0xFFE7EFEC)),
              ),
              actions: [
                TextButton.icon(
                  onPressed: () => Navigator.pushNamed(context, '/my-packages'),
                  icon: const Icon(Icons.history_rounded, size: 19),
                  label: const Text('Gói của tôi'),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF0D8A6B),
                    textStyle: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: 8),
              ],
            ),
      body: isDesktopHeader
          ? Column(
              children: [
                const DesktopHeader(isVipActive: true),
                Container(
                  color: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                  child: Row(
                    children: [
                      const AppBackButton(color: Color(0xFF122026)),
                      const SizedBox(width: 4),
                      const Text(
                        'Gói đăng tin VIP',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                          color: Color(0xFF122026),
                        ),
                      ),
                      const Spacer(),
                      TextButton.icon(
                        onPressed: () =>
                            Navigator.pushNamed(context, '/my-packages'),
                        icon: const Icon(Icons.history_rounded, size: 18),
                        label: const Text('Gói của tôi'),
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xFF0D8A6B),
                          textStyle:
                              const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: Color(0xFFE7EFEC)),
                Expanded(child: bodyContent),
              ],
            )
          : bodyContent,
    );
  }

  Widget _buildHeroBanner({required bool isDesktop, required bool isTablet}) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFEEF9F5), Color(0xFFE0F3EC)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border(
          bottom: BorderSide(color: Color(0xFFDCECE6), width: 1),
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isDesktop ? 24 : 16,
              vertical: isDesktop ? 32 : 24,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  flex: 6,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Pill badge: Gói đăng tin VIP
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFD6EFE6),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.workspace_premium_rounded,
                              size: 16,
                              color: Color(0xFF0B6B53),
                            ),
                            SizedBox(width: 6),
                            Text(
                              'Gói đăng tin VIP',
                              style: TextStyle(
                                color: Color(0xFF0B6B53),
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Đăng tin nổi bật – Cho thuê nhanh hơn',
                        style: TextStyle(
                          color: const Color(0xFF122026),
                          fontSize: isDesktop ? 30 : 22,
                          fontWeight: FontWeight.w800,
                          height: 1.25,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Tăng khả năng tiếp cận khách thuê, tin đăng hiển thị ưu tiên và nhiều quyền lợi hấp dẫn khác.',
                        style: TextStyle(
                          color: Color(0xFF4A5D66),
                          fontSize: 14.5,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Wrap(
                        spacing: 24,
                        runSpacing: 12,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          _buildHeroMetric(
                            icon: Icons.bar_chart_rounded,
                            line1: 'Gấp 4 lần',
                            line2: 'lượt xem',
                          ),
                          Container(
                            width: 1,
                            height: 30,
                            color: const Color(0xFFC5DDD4),
                          ),
                          _buildHeroMetric(
                            icon: Icons.bolt_rounded,
                            line1: 'Cho thuê',
                            line2: 'nhanh hơn',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (isTablet) ...[
                  const SizedBox(width: 28),
                  Expanded(
                    flex: 4,
                    child: _buildHeroLaptopIllustration(),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeroMetric({
    required IconData icon,
    required String line1,
    required String line2,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: const Color(0xFF0D8A6B), size: 28),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              line1,
              style: const TextStyle(
                color: Color(0xFF122026),
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                height: 1.2,
              ),
            ),
            Text(
              line2,
              style: const TextStyle(
                color: Color(0xFF4A5D66),
                fontSize: 13,
                fontWeight: FontWeight.w600,
                height: 1.2,
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Minh họa khung Laptop hiển thị thẻ phòng VIP giống mockup thiết kế.
  Widget _buildHeroLaptopIllustration() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          constraints: const BoxConstraints(maxWidth: 320),
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F172A).withAlpha(32),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          padding: const EdgeInsets.all(7),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(9),
            ),
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Mini header bar
                Container(
                  height: 22,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.home_rounded,
                        size: 12,
                        color: Color(0xFF0D8A6B),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        width: 64,
                        height: 6,
                        decoration: BoxDecoration(
                          color: const Color(0xFFCBD5E1),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      const Spacer(),
                      Container(
                        width: 12,
                        height: 12,
                        decoration: const BoxDecoration(
                          color: Color(0xFFD6EFE6),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                // Featured VIP Listing row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Stack(
                      children: [
                        Container(
                          width: 96,
                          height: 62,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFE2E8F0), Color(0xFFCBD5E1)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(7),
                          ),
                          child: const Icon(
                            Icons.bed_rounded,
                            color: Color(0xFF64748B),
                            size: 26,
                          ),
                        ),
                        Positioned(
                          top: 4,
                          right: 4,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF15803D),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'VIP',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            height: 10,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE2E8F0),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            height: 8,
                            width: 110,
                            decoration: BoxDecoration(
                              color: const Color(0xFFD6EFE6),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            height: 22,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(5),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Secondary row
                Row(
                  children: [
                    Container(
                      width: 96,
                      height: 36,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Icon(
                        Icons.apartment_rounded,
                        color: Color(0xFF94A3B8),
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            height: 8,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE2E8F0),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            height: 8,
                            width: 80,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE2E8F0),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        // Laptop base
        Container(
          width: 344,
          height: 8,
          decoration: const BoxDecoration(
            color: Color(0xFFCBD5E1),
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(8)),
          ),
        ),
      ],
    );
  }

  Widget _buildPlanCard(PackagePlan plan, {required bool equalHeight}) {
    final isGold = plan.id == 'gold';
    final isSilver = plan.id == 'silver';

    final Color circleBg;
    final Color iconColor;
    final Color titleColor;
    final Color priceColor;

    if (isGold) {
      circleBg = const Color(0xFFFEF3C7);
      iconColor = const Color(0xFFD97706);
      titleColor = const Color(0xFFB45309);
      priceColor = const Color(0xFFB45309);
    } else if (isSilver) {
      circleBg = const Color(0xFFECEFF4);
      iconColor = const Color(0xFF64748B);
      titleColor = const Color(0xFF122026);
      priceColor = const Color(0xFF1E293B);
    } else {
      // Bronze
      circleBg = const Color(0xFFF5EDE4);
      iconColor = const Color(0xFFA97142);
      titleColor = const Color(0xFF122026);
      priceColor = const Color(0xFFA97142);
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isGold ? const Color(0xFFF59E0B) : const Color(0xFFE5ECEA),
              width: isGold ? 1.8 : 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: isGold
                    ? const Color(0xFFD97706).withAlpha(28)
                    : const Color(0xFF0F172A).withAlpha(10),
                blurRadius: isGold ? 20 : 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Circular crown icon + Title & subtitle
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: circleBg,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.workspace_premium_rounded,
                      color: iconColor,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          plan.name,
                          style: TextStyle(
                            color: titleColor,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          plan.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF64748B),
                            fontSize: 12.5,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Price + duration
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.end,
                spacing: 6,
                runSpacing: 2,
                children: [
                  Text(
                    _formatVnd(plan.price),
                    style: TextStyle(
                      color: priceColor,
                      fontSize: 25,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.4,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: Text(
                      '/ ${plan.durationDays} ngày',
                      style: const TextStyle(
                        color: Color(0xFF475569),
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Ưu tiên hiển thị mức ${plan.priority} • Hiệu lực ${plan.durationDays} ngày',
                style: const TextStyle(
                  color: Color(0xFF64748B),
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                ),
              ),

              const SizedBox(height: 16),
              const Divider(height: 1, color: Color(0xFFEEF2F1)),
              const SizedBox(height: 16),

              // Benefits checklist
              ...plan.benefits.map(
                (benefit) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 1),
                        child: Icon(
                          Icons.check_rounded,
                          size: 17,
                          color: Color(0xFF0D8A6B),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          benefit,
                          style: const TextStyle(
                            color: Color(0xFF263238),
                            fontSize: 13,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              if (equalHeight) const Spacer(),
              const SizedBox(height: 12),

              // Pill CTA button
              SizedBox(
                width: double.infinity,
                height: 44,
                child: isGold
                    ? ElevatedButton(
                        onPressed: () => _onSelectPlan(plan),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFD97706),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                        child: Text(
                          _buttonLabel(plan),
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      )
                    : OutlinedButton(
                        onPressed: () => _onSelectPlan(plan),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF122026),
                          side: const BorderSide(
                            color: Color(0xFFCBD5E1),
                            width: 1.2,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                        child: Text(
                          _buttonLabel(plan),
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ),

        // Top-right floating "★ Phổ biến" badge on Gói Vàng
        if (isGold)
          Positioned(
            top: -12,
            right: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFD97706),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFD97706).withAlpha(70),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.star_rounded, color: Colors.white, size: 14),
                  SizedBox(width: 4),
                  Text(
                    'Phổ biến',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildPriorityOrderCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5ECEA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.layers_outlined,
                color: Color(0xFF0D8A6B),
                size: 22,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Thứ tự hiển thị tin đăng',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF122026),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Tin đăng trên Trọ Tốt được sắp xếp theo mức ưu tiên như sau:',
            style: TextStyle(
              fontSize: 13,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _buildPriorityStep(
                  rank: '1',
                  label: 'Gói Vàng',
                  icon: Icons.workspace_premium_rounded,
                  color: const Color(0xFFD49B1A),
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: Color(0xFF94A3B8),
              ),
              Expanded(
                child: _buildPriorityStep(
                  rank: '2',
                  label: 'Gói Bạc',
                  icon: Icons.workspace_premium_rounded,
                  color: const Color(0xFF7B8794),
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: Color(0xFF94A3B8),
              ),
              Expanded(
                child: _buildPriorityStep(
                  rank: '3',
                  label: 'Gói Đồng',
                  icon: Icons.workspace_premium_rounded,
                  color: const Color(0xFFA97142),
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: Color(0xFF94A3B8),
              ),
              Expanded(
                child: _buildPriorityStep(
                  rank: '4',
                  label: 'Tin thường',
                  icon: Icons.home_outlined,
                  color: const Color(0xFF0D8A6B),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPriorityStep({
    required String rank,
    required String label,
    required IconData icon,
    required Color color,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 4),
        Text(
          rank,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: Color(0xFF64748B),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: Color(0xFF122026),
          ),
        ),
      ],
    );
  }

  Widget _buildNotesCard() {
    const notes = [
      'Gói chỉ có hiệu lực với các tin đăng đã được Admin phê duyệt.',
      'Tin VIP sẽ tự động về trạng thái tin thường khi hết hạn.',
      'Giá gói có thể thay đổi theo chính sách của hệ thống.',
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5ECEA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.info_outline_rounded,
                color: Color(0xFF0D8A6B),
                size: 22,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Lưu ý',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF122026),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...notes.map(
            (note) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 6),
                    child: Icon(
                      Icons.circle,
                      size: 5,
                      color: Color(0xFF0D8A6B),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      note,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF475569),
                        height: 1.45,
                      ),
                    ),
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
