import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

enum AppSection {
  home,
  drivers,
  seasons,
  history,
}

class TopNavigationBar extends StatelessWidget {
  final AppSection activeSection;

  final VoidCallback? onHome;
  final VoidCallback? onDrivers;
  final VoidCallback? onSeasons;
  final VoidCallback? onHistory;

  const TopNavigationBar({
    super.key,
    required this.activeSection,
    this.onHome,
    this.onDrivers,
    this.onSeasons,
    this.onHistory,
  });

  static const Color colorGrisFondo = Color(0xFFEFEFEF);
  static const Color colorRojoBarraSup = Color(0xFFB40000);
  static const Color colorGrisTexto = Color(0xFF383838);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = constraints.maxWidth;

        // =====================================================
        // MOBILE
        // =====================================================

        if (width < 760) {
          return Column(
            children: [
              _buildBrand(
                compact: true,
              ),

              Container(
                width: double.infinity,
                height: 58,
                color: colorRojoBarraSup,
                child: _buildNavigation(
                  isMobile: true,
                ),
              ),
            ],
          );
        }

        // =====================================================
        // DESKTOP / TABLET
        // =====================================================

        return SizedBox(
          height: 64,
          child: Row(
            children: [
              SizedBox(
                width: width >= 1100 ? 390 : 330,
                child: _buildBrand(),
              ),

              Expanded(
                child: Container(
                  height: double.infinity,
                  decoration: const BoxDecoration(
                    color: colorRojoBarraSup,
                    // borderRadius: BorderRadius.only(
                    //   bottomLeft: Radius.circular(16),
                    // ),
                  ),
                  child: _buildNavigation(
                    isMobile: false,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // =====================================================
  // BRAND
  // =====================================================

  Widget _buildBrand({
    bool compact = false,
  }) {
    return Container(
      height: compact ? 58 : 64,
      color: colorGrisFondo,
      padding: EdgeInsets.only(
        left: compact ? 12 : 18,
      ),
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: compact ? 138 : 165,
            height: compact ? 42 : 50,
            child: Transform.translate(
              offset: Offset(
                0,
                compact ? 3 : 5,
              ),
              child: Transform.scale(
                scale: compact ? 1.7 : 1.95,
                alignment: Alignment.centerLeft,
                child: Image.asset(
                  'lib/assets/fbre.png',
                  fit: BoxFit.contain,
                  alignment: Alignment.centerLeft,
                  errorBuilder: (
                    context,
                    error,
                    stackTrace,
                  ) {
                    return const SizedBox.shrink();
                  },
                ),
              ),
            ),
          ),

          Transform.translate(
            offset: Offset(
              compact ? -32 : -42,
              0,
            ),
            child: Text(
              'platform',
              style: TextStyle(
                color: colorGrisTexto,
                fontSize: compact ? 27 : 33,
                height: 1,
                fontWeight: FontWeight.w900,
                fontStyle: FontStyle.italic,
                letterSpacing: -1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // NAVIGATION
  // =====================================================

  Widget _buildNavigation({
    required bool isMobile,
  }) {
    if (isMobile) {
      return Row(
        children: [
          Expanded(
            child: _navButton(
              title: 'Home',
              section: AppSection.home,
              onTap: onHome,
              isMobile: true,
            ),
          ),
          Expanded(
            child: _navButton(
              title: 'Drivers',
              section: AppSection.drivers,
              onTap: onDrivers,
              isMobile: true,
            ),
          ),
          Expanded(
            child: _navButton(
              title: 'Season',
              section: AppSection.seasons,
              onTap: onSeasons,
              isMobile: true,
            ),
          ),
          Expanded(
            child: _navButton(
              title: 'History',
              section: AppSection.history,
              onTap: onHistory,
              isMobile: true,
            ),
          ),
        ],
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 32,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _navButton(
            title: 'Home',
            section: AppSection.home,
            onTap: onHome,
          ),
          _navButton(
            title: 'Drivers',
            section: AppSection.drivers,
            onTap: onDrivers,
          ),
          _navButton(
            title: 'Season',
            section: AppSection.seasons,
            onTap: onSeasons,
          ),
          _navButton(
            title: 'History',
            section: AppSection.history,
            onTap: onHistory,
          ),
        ],
      ),
    );
  }

// =====================================================
// NAV BUTTON
// =====================================================

Widget _navButton({
  required String title,
  required AppSection section,
  required VoidCallback? onTap,
  bool isMobile = false,
}) {
  final bool selected = activeSection == section;

  return Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      hoverColor: Colors.white.withValues(
        alpha: 0.08,
      ),
      splashColor: Colors.white.withValues(
        alpha: 0.12,
      ),
      child: Container(
        height: double.infinity,
        padding: EdgeInsets.symmetric(
          horizontal: isMobile ? 4 : 10,
        ),
        alignment: Alignment.center,
        child: AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOut,
          style: GoogleFonts.dotGothic16(
            // Categoría seleccionada
            color: selected
                ? const Color(0xFF393939)
                : Colors.white,

            fontSize: isMobile ? 14 : 18,
            height: 1,

            fontWeight: selected
                ? FontWeight.w700
                : FontWeight.w500,

            letterSpacing: 0.1,
          ),
          child: Text(
            title,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    ),
  );
}
}