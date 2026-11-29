import 'package:kover/utils/constants/kover_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:kover/generated/l10n/app_localizations.dart';
import 'package:kover/pages/onboarding/onboarding_page.dart';
import 'package:kover/riverpod/providers/settings/oneoffs.dart';
import 'package:kover/riverpod/providers/theme.dart' hide Theme;
import 'package:kover/utils/constants/layout_constants.dart';
import 'package:kover/utils/safe_platform.dart';
import 'package:kover/widgets/glass/glass_dialog.dart';
import 'package:kover/widgets/glass/glass_route_group.dart';
import 'package:kover/widgets/glass/glass_surface.dart';
import 'package:kover/widgets/util/async_value.dart';
import 'package:kover/widgets/util/monitoring_opt_out_popup.dart';

/// The fixed destinations, in the order of the shell branches.
enum _Destination {
  library(KoverIcons.library),
  favorites(KoverIcons.wantToRead),
  settings(KoverIcons.settings);

  const _Destination(this.icon);

  final IconData icon;

  String getLabel(AppLocalizations l) => switch (this) {
    .library => l.library,
    .favorites => l.wantToRead,
    .settings => l.settings,
  };
}

class NavigatorContainer extends ConsumerWidget {
  final StatefulNavigationShell navigationShell;

  const NavigatorContainer({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final oneOffs = ref.watch(oneOffsProvider);

    if (oneOffs.isLoading && !oneOffs.hasValue) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (oneOffs.value?.onboardingShown == false) {
      return OnboardingPage(
        onDone: () => ref.read(oneOffsProvider.notifier).setOnboardingShown(),
      );
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      oneOffs.whenData((oneOffs) async {
        if (!oneOffs.monitoringOptOutPopupShown) {
          await showGlassDialog<void>(
            context: context,
            builder: (context) => const MonitoringOptOutPopup(),
          );
          await ref
              .read(oneOffsProvider.notifier)
              .setMonitoringOptOutPopupShown();
        }
      });
    });

    final selectedIndex = navigationShell.currentIndex;
    void onDestinationSelected(int index) {
      navigationShell.goBranch(index, initialLocation: true);
    }

    // The side rail is only used in landscape on short screens (phones and
    // short tablets), where a bottom bar would eat too much vertical space.
    // Everything else, including portrait tablets and desktops, gets the
    // bottom navigation bar.
    final size = MediaQuery.sizeOf(context);
    final useRail =
        size.width > size.height && size.height < LayoutBreakpoints.shortHeight;

    if (useRail) {
      return _ExpandedNavigationLayout(
        key: const ValueKey('expanded_navigation_layout'),
        navigationShell: navigationShell,
        selectedIndex: selectedIndex,
        onDestinationSelected: onDestinationSelected,
      );
    }

    return _CompactNavigationShell(
      navigationShell: navigationShell,
      selectedIndex: selectedIndex,
      onDestinationSelected: onDestinationSelected,
    );
  }
}

class _CompactNavigationShell extends ConsumerWidget {
  final StatefulNavigationShell navigationShell;
  final int selectedIndex;
  final void Function(int) onDestinationSelected;

  const new({
    required this.navigationShell,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = ref.watch(themeProvider);

    return GlassBackdropGroup(
      child: Scaffold(
        extendBody: true,
        body: navigationShell,
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.only(
            left: LayoutConstants.mediumPadding,
            right: LayoutConstants.mediumPadding,
            bottom: LayoutConstants.mediumPadding,
          ),
          child: SafeArea(
            bottom: !SafePlatform.isIOS, // iOS safe area is way too aggressive
            child: MediaQuery.removePadding(
              context: context,
              removeBottom: true,
              removeTop: true,
              child: Async(
                asyncValue: theme,
                data: (theme) {
                  // Keep the floating bar a comfortable size on wide screens.
                  return Align(
                    alignment: .bottomCenter,
                    heightFactor: 1.0,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: LayoutBreakpoints.compact,
                      ),
                      child: GlassSurface(
                        borderRadius: BorderRadius.circular(32.0),
                        child: NavigationBar(
                          selectedIndex: selectedIndex,
                          onDestinationSelected: onDestinationSelected,
                          destinations: [
                            for (final destination in _Destination.values)
                              NavigationDestination(
                                icon: Icon(destination.icon),
                                label: destination.getLabel(l),
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ExpandedNavigationLayout extends StatelessWidget {
  final StatefulNavigationShell navigationShell;
  final int selectedIndex;
  final void Function(int) onDestinationSelected;

  const new({
    super.key,
    required this.navigationShell,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  @override
  Widget build(BuildContext context) {
    return GlassBackdropGroup(
      child: Scaffold(
        body: Row(
          crossAxisAlignment: .stretch,
          children: [
            // Keep the floating rail clear of the status bar, cutouts and the
            // home indicator.
            SafeArea(
              right: false,
              child: Padding(
                padding: LayoutConstants.smallEdgeInsets,
                child: GlassSurface(
                  borderRadius: BorderRadius.circular(32.0),
                  child: NavigationRail(
                    labelType: .all,
                    scrollable: true,
                    selectedIndex: selectedIndex,
                    onDestinationSelected: onDestinationSelected,
                    destinations: [
                      for (final destination in _Destination.values)
                        NavigationRailDestination(
                          icon: Icon(destination.icon),
                          label: Text(
                            destination.getLabel(AppLocalizations.of(context)),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(child: navigationShell),
          ],
        ),
      ),
    );
  }
}
