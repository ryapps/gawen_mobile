import 'package:material_ui/material_ui.dart';

import 'gawen_text.dart';

class GawenDropdownMenu<T> extends StatelessWidget {
  const GawenDropdownMenu({
    required this.label,
    required this.entries,
    required this.onSelected,
    this.initialSelection,
    this.hintText,
    this.enabled = true,
    this.leadingIcon,
    this.trailingIcon,
    this.validator,
    this.topPadding = 17,
    super.key,
  });

  final String label;
  final List<DropdownMenuEntry<T>> entries;
  final ValueChanged<T?>? onSelected;
  final T? initialSelection;
  final String? hintText;
  final bool enabled;
  final Widget? leadingIcon;
  final Widget? trailingIcon;
  final FormFieldValidator<T>? validator;
  final double topPadding;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: topPadding),
    child: FormField<T>(
      initialValue: initialSelection,
      validator: validator,
      builder: (field) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 2, bottom: 7),
            child: GawenLabel(label),
          ),
          DropdownMenu<T>(
            key: ValueKey<T?>(field.value),
            initialSelection: field.value,
            enabled: enabled,
            expandedInsets: EdgeInsets.zero,
            hintText: hintText,
            leadingIcon: leadingIcon,
            trailingIcon: trailingIcon,
            menuStyle: const MenuStyle(
              backgroundColor: WidgetStatePropertyAll(Colors.white),
            ),
            inputDecorationTheme: InputDecorationTheme(filled: true, fillColor: Colors.white),
            enableFilter: false,
            enableSearch: false,
            requestFocusOnTap: false,
            dropdownMenuEntries: entries,
            onSelected: enabled
                ? (value) {
                    field.didChange(value);
                    onSelected?.call(value);
                  }
                : null,
          ),
          if (field.errorText != null)
            Padding(
              padding: const EdgeInsets.only(left: 12, top: 5),
              child: Text(
                field.errorText!,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                  fontSize: 12,
                ),
              ),
            ),
        ],
      ),
    ),
  );
}
