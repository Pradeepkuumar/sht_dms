// widgets/custom_dropdown.dart
import 'package:flutter/material.dart';

class CustomDropdown<T> extends StatelessWidget {
  final T value;
  final List<DropdownMenuItem<T>> items;
  final String label;
  final String? hint;
  final IconData? prefixIcon;
  final bool isRequired;
  final String? Function(T?)? validator;
  final ValueChanged<T?>? onChanged;
  final bool enabled;
  final EdgeInsets? padding;
  final Color? dropdownColor;

  const CustomDropdown({
    Key? key,
    required this.value,
    required this.items,
    required this.label,
    this.hint,
    this.prefixIcon,
    this.isRequired = false,
    this.validator,
    this.onChanged,
    this.enabled = true,
    this.padding,
    this.dropdownColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      value: value,
      decoration: InputDecoration(
        labelText: isRequired ? '$label *' : label,
        hintText: hint,
        border: const OutlineInputBorder(),
        prefixIcon: prefixIcon != null ? Icon(prefixIcon) : null,
        contentPadding: padding ?? const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      ),
      items: items,
      onChanged: enabled ? onChanged : null,
      validator: validator,
      isExpanded: true,
      dropdownColor: dropdownColor ?? Theme.of(context).dialogBackgroundColor,
      icon: const Icon(Icons.arrow_drop_down),
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
        color: enabled ? null : Theme.of(context).disabledColor,
      ),
    );
  }
}

// Helper extension to create dropdown items from List<String>
extension DropdownExtension on List<String> {
  List<DropdownMenuItem<String>> toDropdownItems() {
    return map<DropdownMenuItem<String>>((String value) {
      return DropdownMenuItem<String>(
        value: value,
        child: Text(value),
      );
    }).toList();
  }
}