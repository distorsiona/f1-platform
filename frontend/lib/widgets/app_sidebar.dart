import 'package:flutter/material.dart';

enum AppSection {
  home,
  drivers,
  teams,
  schedule,
  news,
  settings,
}

class AppSidebar extends StatelessWidget {
  final AppSection activeSection;

  final VoidCallback? onHome;
  final VoidCallback? onDrivers;
  final VoidCallback? onTeams;
  final VoidCallback? onSchedule;
  final VoidCallback? onNews;
  final VoidCallback? onSettings;
  final VoidCallback? onLogout;

  final bool compact;

  const AppSidebar({
    super.key,
    required this.activeSection,
    this.onHome,
    this.onDrivers,
    this.onTeams,
    this.onSchedule,
    this.onNews,
    this.onSettings,
    this.onLogout,
    this.compact = false,
  });

  static const Color _white = Color(0xFFFFFFFF);
  static const Color _black = Color(0xFF1A1C1C);
  static const Color _grey = Color(0xFF646464);
  static const Color _red = Color(0xFFE10600);
  static const Color _activeBackground = Color(0xFFF3F3F3);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: compact ? 76 : 235,
      height: double.infinity,
      decoration: const BoxDecoration(
        color: _white,
        border: Border(
          right: BorderSide(
            color: _black,
            width: 1,
          ),
        ),
      ),
      child: Column(
        children: [
          _buildLogo(),

          Expanded(
            child: Column(
              children: [
                const SizedBox(height: 10),

                _SidebarItem(
                  icon: Icons.home_outlined,
                  title: 'Home',
                  active: activeSection == AppSection.home,
                  compact: compact,
                  onTap: onHome,
                ),

                _SidebarItem(
                  icon: Icons.sports_score_outlined,
                  title: 'Drivers',
                  active: activeSection == AppSection.drivers,
                  compact: compact,
                  onTap: onDrivers,
                ),

                _SidebarItem(
                  icon: Icons.groups_2_outlined,
                  title: 'Teams',
                  active: activeSection == AppSection.teams,
                  compact: compact,
                  onTap: onTeams,
                ),

                _SidebarItem(
                  icon: Icons.calendar_today_outlined,
                  title: 'Schedule',
                  active: activeSection == AppSection.schedule,
                  compact: compact,
                  onTap: onSchedule,
                ),

                _SidebarItem(
                  icon: Icons.newspaper_outlined,
                  title: 'News',
                  active: activeSection == AppSection.news,
                  compact: compact,
                  onTap: onNews,
                ),

                const Spacer(),

                _buildLiveData(),

                const SizedBox(height: 22),

                const Divider(
                  height: 1,
                  color: Color(0xFFE2E2E2),
                ),

                _SidebarItem(
                  icon: Icons.settings_outlined,
                  title: 'Settings',
                  active: activeSection == AppSection.settings,
                  compact: compact,
                  small: true,
                  onTap: onSettings,
                ),

                _SidebarItem(
                  icon: Icons.logout_rounded,
                  title: 'Log Out',
                  compact: compact,
                  small: true,
                  onTap: onLogout,
                ),

                const SizedBox(height: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // LOGO / BRAND
  // ============================================================

  Widget _buildLogo() {
    if (compact) {
      return Container(
        height: 78,
        width: double.infinity,
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: Color(0xFFE2E2E2),
            ),
          ),
        ),
        alignment: Alignment.center,
        child: const Text(
          'F1',
          style: TextStyle(
            color: _red,
            fontSize: 21,
            fontWeight: FontWeight.w900,
            fontStyle: FontStyle.italic,
            letterSpacing: -1,
          ),
        ),
      );
    }

    return Container(
      height: 84,
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        20,
        16,
        12,
        12,
      ),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Color(0xFFE2E2E2),
          ),
        ),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'F1 TELEMETRY',
            style: TextStyle(
              color: _red,
              fontSize: 18,
              fontWeight: FontWeight.w900,
              fontStyle: FontStyle.italic,
              letterSpacing: -0.8,
              height: 1,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Engineering Suite',
            style: TextStyle(
              color: _grey,
              fontSize: 9,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.7,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // LIVE DATA
  // ============================================================

  Widget _buildLiveData() {
    if (compact) {
      return Tooltip(
        message: 'LIVE DATA',
        child: Container(
          width: 42,
          height: 42,
          decoration: const BoxDecoration(
            color: _red,
          ),
          alignment: Alignment.center,
          child: const _LivePulse(),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
      ),
      child: Container(
        width: double.infinity,
        height: 44,
        color: _red,
        alignment: Alignment.center,
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _LivePulse(),
            SizedBox(width: 8),
            Text(
              'LIVE DATA',
              style: TextStyle(
                color: Colors.white,
                fontSize: 9,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.9,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// SIDEBAR ITEM
// ============================================================

class _SidebarItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool active;
  final bool compact;
  final bool small;
  final VoidCallback? onTap;

  const _SidebarItem({
    required this.icon,
    required this.title,
    required this.compact,
    required this.onTap,
    this.active = false,
    this.small = false,
  });

  static const Color _red = Color(0xFFE10600);
  static const Color _black = Color(0xFF1A1C1C);

  @override
  Widget build(BuildContext context) {
    final content = Container(
      width: double.infinity,
      height: small ? 47 : 51,
      decoration: BoxDecoration(
        color: active
            ? const Color(0xFFF3F3F3)
            : Colors.transparent,
        border: active
            ? const Border(
                right: BorderSide(
                  color: _red,
                  width: 4,
                ),
              )
            : null,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 0 : 16,
      ),
      child: compact
          ? Center(
              child: Icon(
                icon,
                size: small ? 19 : 21,
                color: active ? _red : _black,
              ),
            )
          : Row(
              children: [
                Icon(
                  icon,
                  size: small ? 18 : 20,
                  color: active ? _red : _black,
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: active ? _red : _black,
                      fontSize: small ? 12 : 14,
                      fontWeight: active
                          ? FontWeight.w800
                          : FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
    );

    if (compact) {
      return Tooltip(
        message: title,
        child: InkWell(
          onTap: onTap,
          child: content,
        ),
      );
    }

    return InkWell(
      onTap: onTap,
      child: content,
    );
  }
}

// ============================================================
// LIVE PULSE
// ============================================================

class _LivePulse extends StatefulWidget {
  const _LivePulse();

  @override
  State<_LivePulse> createState() => _LivePulseState();
}

class _LivePulseState extends State<_LivePulse>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacity;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(
        milliseconds: 850,
      ),
    )..repeat(
        reverse: true,
      );

    _opacity = Tween<double>(
      begin: 0.35,
      end: 1,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: Container(
        width: 7,
        height: 7,
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}