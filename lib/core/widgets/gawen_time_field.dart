import 'package:flutter/material.dart';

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
  final _layerLink = LayerLink();
  final _focusNode = FocusNode();
  OverlayEntry? _overlayEntry;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_handleFocusChange);
  }

  @override
  void dispose() {
    _removeOverlay();
    _focusNode
      ..removeListener(_handleFocusChange)
      ..dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant GawenTimeField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled && _overlayEntry != null) {
      _removeOverlay();
    }
  }

  @override
  Widget build(BuildContext context) => CompositedTransformTarget(
    link: _layerLink,
    child: KeyedSubtree(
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
                onTap: widget.enabled ? _toggleOverlay : null,
                borderRadius: BorderRadius.circular(GawenRadius.md),
                focusNode: _focusNode,
                child: InputDecorator(
                  isFocused: _overlayEntry != null,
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
                        ? const TextStyle(
                            fontSize: 14,
                            color: GawenColors.muted,
                          )
                        : GawenTextStyles.body,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  String? get _formattedValue =>
      widget.value == null ? null : _formatTime(widget.value!);

  void _handleFocusChange() {
    if (!_focusNode.hasFocus && _overlayEntry != null) {
      _removeOverlay();
    }
  }

  void _toggleOverlay() {
    if (_overlayEntry == null) {
      _showOverlay();
    } else {
      _removeOverlay();
    }
  }

  void _showOverlay() {
    final renderBox =
        _fieldKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return;
    final size = renderBox.size;
    final top = renderBox.localToGlobal(Offset.zero).dy;
    final mediaQuery = MediaQuery.of(context);
    final availableBelow =
        mediaQuery.size.height - top - size.height - mediaQuery.padding.bottom;
    final showAbove = availableBelow < 290 && top > availableBelow;

    _focusNode.requestFocus();
    _overlayEntry = OverlayEntry(
      builder: (context) => _TimePickerOverlay(
        link: _layerLink,
        width: size.width,
        showAbove: showAbove,
        initialValue: widget.value,
        onChanged: widget.onChanged,
        onClose: _removeOverlay,
      ),
    );
    Overlay.of(context, rootOverlay: true).insert(_overlayEntry!);
    setState(() {});
  }

  void _removeOverlay() {
    final entry = _overlayEntry;
    if (entry == null) return;
    _overlayEntry = null;
    entry.remove();
    if (mounted) setState(() {});
  }
}

class _TimePickerOverlay extends StatefulWidget {
  const _TimePickerOverlay({
    required this.link,
    required this.width,
    required this.showAbove,
    required this.initialValue,
    required this.onChanged,
    required this.onClose,
  });

  final LayerLink link;
  final double width;
  final bool showAbove;
  final TimeOfDay? initialValue;
  final ValueChanged<TimeOfDay?> onChanged;
  final VoidCallback onClose;

  @override
  State<_TimePickerOverlay> createState() => _TimePickerOverlayState();
}

class _TimePickerOverlayState extends State<_TimePickerOverlay> {
  static const _itemExtent = 40.0;
  late int _hour = widget.initialValue?.hour ?? 0;
  late int _minute = widget.initialValue?.minute ?? 0;
  late final FixedExtentScrollController _hourController =
      FixedExtentScrollController(initialItem: 24 * 100 + _hour);
  late final FixedExtentScrollController _minuteController =
      FixedExtentScrollController(initialItem: 60 * 100 + _minute);

  @override
  void dispose() {
    _hourController.dispose();
    _minuteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned.fill(
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: widget.onClose,
        ),
      ),
      CompositedTransformFollower(
        link: widget.link,
        showWhenUnlinked: false,
        targetAnchor: widget.showAbove
            ? Alignment.topLeft
            : Alignment.bottomLeft,
        followerAnchor: widget.showAbove
            ? Alignment.bottomLeft
            : Alignment.topLeft,
        offset: Offset(0, widget.showAbove ? -8 : 8),
        child: Material(
          elevation: 8,
          shadowColor: Colors.black.withValues(alpha: 0.16),
          color: GawenColors.surface,
          borderRadius: BorderRadius.circular(GawenRadius.lg),
          child: Container(
            width: widget.width,
            constraints: const BoxConstraints(maxHeight: 310),
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
            decoration: BoxDecoration(
              border: Border.all(color: GawenColors.border),
              borderRadius: BorderRadius.circular(GawenRadius.lg),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Row(
                  children: [
                    Expanded(child: Center(child: Text('Jam'))),
                    SizedBox(width: 28),
                    Expanded(child: Center(child: Text('Menit'))),
                  ],
                ),
                const SizedBox(height: 4),
                SizedBox(
                  height: 200,
                  child: Row(
                    children: [
                      Expanded(child: _picker(_hourController, 24, true)),
                      const SizedBox(
                        width: 28,
                        child: Center(
                          child: Text(
                            ':',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                      Expanded(child: _picker(_minuteController, 60, false)),
                    ],
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: widget.onClose,
                    child: const Text('Selesai'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ],
  );

  Widget _picker(
    FixedExtentScrollController controller,
    int itemCount,
    bool isHour,
  ) => ListWheelScrollView.useDelegate(
    controller: controller,
    itemExtent: _itemExtent,
    physics: const FixedExtentScrollPhysics(),
    perspective: 0.002,
    diameterRatio: 2.4,
    onSelectedItemChanged: (value) {
      final selectedValue = value % itemCount;
      setState(() {
        if (isHour) {
          _hour = selectedValue;
        } else {
          _minute = selectedValue;
        }
      });
      widget.onChanged(TimeOfDay(hour: _hour, minute: _minute));
    },
    childDelegate: ListWheelChildLoopingListDelegate(
      children: List<Widget>.generate(
        itemCount,
        (index) => Center(
          child: Text(
            index.toString().padLeft(2, '0'),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
      ),
    ),
  );
}

String _formatTime(TimeOfDay value) =>
    '${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';
