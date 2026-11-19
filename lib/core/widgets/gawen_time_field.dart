import 'package:cupertino_calendar_picker/cupertino_calendar_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'gawen_text.dart';

class GawenTimeField extends StatefulWidget {
  const GawenTimeField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.hint = 'Pilih waktu',
    this.enabled = true,
    this.validator,
    this.icon = Icons.schedule_outlined,
  });

  final String label;
  final String hint;
  final TimeOfDay? value;
  final ValueChanged<TimeOfDay?> onChanged;
  final bool enabled;
  final String? Function(String?)? validator;
  final IconData? icon;

  @override
  State<GawenTimeField> createState() => _GawenTimeFieldState();
}

class _GawenTimeFieldState extends State<GawenTimeField> {
  final _fieldKey = GlobalKey();
  bool _isPickerOpen = false;

  @override
  Widget build(BuildContext context) => KeyedSubtree(
    key: _fieldKey,
    child: Padding(
      padding: const EdgeInsets.only(top: 17),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 2, bottom: 7),
            child: GawenLabel(widget.label),
          ),
          FormField<TimeOfDay>(
            initialValue: widget.value,
            validator: (_) => widget.validator?.call(_formattedValue),
            builder: (state) => InkWell(
              onTap: widget.enabled ? _pickTime : null,
              borderRadius: BorderRadius.circular(GawenRadius.md),
              child: InputDecorator(
                isFocused: _isPickerOpen,
                decoration: InputDecoration(
                  hintText: widget.hint,
                  hintStyle: const TextStyle(
                    fontSize: 14,
                    color: GawenColors.muted,
                  ),
                  errorText: state.errorText,
                  suffixIcon: const Icon(Icons.expand_more_rounded, size: 20),
                ),
                child: Text(
                  _formattedValue ?? widget.hint,
                  style: _formattedValue == null
                      ? const TextStyle(fontSize: 14, color: GawenColors.muted)
                      : GawenTextStyles.body,
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  String? get _formattedValue =>
      widget.value == null ? null : _formatTime(widget.value!);

  Future<void> _pickTime() async {
    final renderBox =
        _fieldKey.currentContext?.findRenderObject() as RenderBox?;
    setState(() => _isPickerOpen = true);
    TimeOfDay? emittedTime;

    try {
      final selectedTime = await showCupertinoTimePicker(
        context,
        widgetRenderBox: renderBox,
        initialTime: widget.value ?? const TimeOfDay(hour: 0, minute: 0),
        use24hFormat: true,
        onTimeChanged: (time) {
          emittedTime = time;
          widget.onChanged(time);
        },
      );
      if (selectedTime != null && selectedTime != emittedTime) {
        widget.onChanged(selectedTime);
      }
    } finally {
      if (mounted) setState(() => _isPickerOpen = false);
    }
  }
}

String _formatTime(TimeOfDay value) =>
    '${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';
