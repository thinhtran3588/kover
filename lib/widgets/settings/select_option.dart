import 'package:collection/collection.dart';
import 'package:kover/widgets/settings/option_container.dart';
import 'package:material_ui/material_ui.dart';

class SelectOption<T> extends StatelessWidget {
  final String title;
  final String? description;
  final T value;
  final List<SelectOptionEntry<T>> options;
  final IconData? icon;
  final void Function(T?)? onChanged;

  static const double _sameRowMinWidth = 480.0;

  const SelectOption({
    super.key,
    required this.title,
    required this.value,
    required this.options,
    this.description,
    this.icon,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // selected item or null
        final selectedItem = options.firstWhereOrNull(
          (option) => option.value == value,
        );

        // Narrow layouts give the dropdown its own full-width line, as it
        // would truncate its label and squeeze the title otherwise.
        final sameRow = constraints.maxWidth >= _sameRowMinWidth;

        return OptionContainer(
          title: title,
          description: description,
          icon: icon ?? selectedItem?.icon,
          sameRow: sameRow,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: sameRow ? constraints.maxWidth * 0.5 : double.infinity,
            ),
            child: DropdownMenu<T>(
              expandedInsets: sameRow ? null : EdgeInsets.zero,
              inputDecorationTheme: const InputDecorationTheme(
                isDense: true,
                visualDensity: .compact,
              ),
              initialSelection: value,
              dropdownMenuEntries: options
                  .map(
                    (option) => DropdownMenuEntry<T>(
                      value: option.value,
                      label: option.label,
                      leadingIcon: option.icon != null
                          ? Icon(option.icon)
                          : null,
                    ),
                  )
                  .toList(),
              onSelected: (T? newValue) {
                onChanged?.call(newValue);
              },
            ),
          ),
        );
      },
    );
  }
}

class SelectOptionEntry<T> {
  final T value;
  final String label;
  final IconData? icon;

  const SelectOptionEntry({
    required this.value,
    required this.label,
    this.icon,
  });
}
