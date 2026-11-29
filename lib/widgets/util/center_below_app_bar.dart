import 'package:material_ui/material_ui.dart';

/// Centres [child] in the space below a transparent app bar, for pages whose
/// body extends behind the bar.
class CenterBelowAppBar extends StatelessWidget {
  final Widget child;

  const CenterBelowAppBar({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top),
      child: Center(child: child),
    );
  }
}
