import 'package:flutter/material.dart';

import '../screens/HomeScreen.dart';
import '../screens/DriversScreen.dart';
import '../screens/TeamsScreen.dart';
import '../screens/SeasonsScreen.dart';

import 'app_sidebar.dart';

class AppLayout extends StatelessWidget {
  final AppSection activeSection;
  final Widget child;
  final String? title;

  const AppLayout({
    super.key,
    required this.activeSection,
    required this.child,
    this.title,
  });

  // ==========================================================================
  // COLORS
  // ==========================================================================

  static const Color background = Color(0xFFF3F3F3);
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF1A1C1C);
  static const Color ferrariRed = Color(0xFFE10600);

  // ==========================================================================
  // NAVIGATION
  // ==========================================================================

  void _replace(
    BuildContext context,
    Widget screen,
  ) {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (
          context,
          animation,
          secondaryAnimation,
        ) {
          return screen;
        },
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
      ),
    );
  }

  // ==========================================================================
  // BUILD
  // ==========================================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (
            context,
            constraints,
          ) {
            final double width = constraints.maxWidth;

            // ================================================================
            // SIDEBAR RESPONSIVE
            //
            // >= 900 px → sidebar completa
            // < 900 px  → sidebar compacta
            // ================================================================

            final bool compactSidebar = width < 900;

            return Row(
              children: [
                // ============================================================
                // SIDEBAR GLOBAL
                // ============================================================

                AppSidebar(
                  activeSection: activeSection,
                  compact: compactSidebar,

                  // ==========================================================
                  // HOME
                  // ==========================================================

                  onHome: () {
                    if (activeSection == AppSection.home) {
                      return;
                    }

                    _replace(
                      context,
                      const HomeScreen(),
                    );
                  },

                  // ==========================================================
                  // DRIVERS
                  // ==========================================================

                  onDrivers: () {
                    if (activeSection == AppSection.drivers) {
                      return;
                    }

                    _replace(
                      context,
                      const DriversScreen(),
                    );
                  },

                  // ==========================================================
                  // TEAMS
                  // ==========================================================

                  onTeams: () {
                    if (activeSection == AppSection.teams) {
                      return;
                    }

                    _replace(
                      context,
                      const TeamsScreen(),
                    );
                  },

                  // ==========================================================
                  // SCHEDULE
                  // ==========================================================

                  onSchedule: () {
                    if (activeSection == AppSection.schedule) {
                      return;
                    }

                    _replace(
                      context,
                      const SeasonsScreen(),
                    );
                  },

                  // ==========================================================
                  // NEWS
                  // ==========================================================

                  onNews: () {
                    if (activeSection == AppSection.news) {
                      return;
                    }

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'News se conectará más adelante.',
                        ),
                      ),
                    );
                  },

                  // ==========================================================
                  // SETTINGS
                  // ==========================================================

                  onSettings: () {
                    if (activeSection == AppSection.settings) {
                      return;
                    }

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Settings se conectará más adelante.',
                        ),
                      ),
                    );
                  },

                  // ==========================================================
                  // LOGOUT
                  // ==========================================================

                  onLogout: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Log Out se conectará con autenticación.',
                        ),
                      ),
                    );
                  },
                ),

                // ============================================================
                // PAGE
                // ============================================================

                Expanded(
                  child: Column(
                    children: [
                      // ======================================================
                      // HEADER SUPERIOR
                      //
                      // Esto NO es navegación.
                      // La navegación está completamente en AppSidebar.
                      // ======================================================

                      if (title != null)
                        _PageHeader(
                          title: title!,
                          compact: width < 700,
                        ),

                      // ======================================================
                      // SCREEN CONTENT
                      // ======================================================

                      Expanded(
                        child: child,
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// ============================================================================
// PAGE HEADER
//
// Header visual del mockup:
//
// RACING ANALYTICS        🔔 🏆 👤   UPGRADE PRO
//
// NO contiene navegación entre screens.
// ============================================================================

class _PageHeader extends StatelessWidget {
  final String title;
  final bool compact;

  const _PageHeader({
    required this.title,
    required this.compact,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: compact ? 56 : 64,
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 18 : 36,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(
            color: Color(0xFF1A1C1C),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          // ================================================================
          // TITLE
          // ================================================================

          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: const Color(0xFF1A1C1C),
                fontSize: compact ? 17 : 20,
                height: 1,
                fontWeight: FontWeight.w900,
                fontStyle: FontStyle.italic,
                letterSpacing: -0.7,
              ),
            ),
          ),

          // ================================================================
          // ICONS
          // ================================================================

          IconButton(
            tooltip: 'Notifications',
            onPressed: () {},
            icon: const Icon(
              Icons.notifications_none_rounded,
              size: 20,
              color: Color(0xFF5E3F3A),
            ),
          ),

          if (!compact) ...[
            const SizedBox(width: 2),

            IconButton(
              tooltip: 'Podium',
              onPressed: () {},
              icon: const Icon(
                Icons.emoji_events_outlined,
                size: 20,
                color: Color(0xFF5E3F3A),
              ),
            ),
          ],

          const SizedBox(width: 2),

          IconButton(
            tooltip: 'Profile',
            onPressed: () {},
            icon: const Icon(
              Icons.account_circle_outlined,
              size: 21,
              color: Color(0xFF5E3F3A),
            ),
          ),

          // ================================================================
          // UPGRADE PRO
          // Solo desktop / tablet ancho.
          // ================================================================

          if (!compact) ...[
            const SizedBox(width: 14),

            InkWell(
              onTap: () {},
              child: Container(
                height: 30,
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                ),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(
                    color: const Color(0xFF1A1C1C),
                    width: 1.2,
                  ),
                ),
                child: const Text(
                  'UPGRADE PRO',
                  style: TextStyle(
                    color: Color(0xFFE10600),
                    fontSize: 8,
                    height: 1,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}