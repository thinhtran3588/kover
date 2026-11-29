import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kover/utils/constants/layout_constants.dart';
import 'package:kover/widgets/glass/glass_sheet.dart';
import 'package:kover/widgets/settings/navigate_option.dart';

class BottomSheetOption extends ConsumerWidget {
  final String title;
  final IconData? leadingIcon;
  final Widget Function(BuildContext) bottomSheetBuilder;
  const BottomSheetOption({
    super.key,
    required this.title,
    required this.leadingIcon,
    required this.bottomSheetBuilder,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return NavigateOption(
      title: title,
      leadingIcon: leadingIcon,
      onTap: () {
        showGlassBottomSheet<void>(
          context: context,
          ref: ref,
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.85,
            maxWidth: LayoutBreakpoints.medium,
          ),
          builder: bottomSheetBuilder,
        );
      },
    );
  }
}
