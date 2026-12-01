import 'package:flutter/material.dart';

import '../../../../core/utils/custom_text.dart';

class CustomDropdown extends StatelessWidget {
  final String hintText;
  final String? selectedItem;
  final List<String> items;
  final Function(String?) onChanged;
  final String? Function(String?)? validator;
  final double borderRadius;
  final InputBorder? focusedBorder;
  final InputBorder? enabledBorder;

  const CustomDropdown({
    super.key,
    required this.hintText,
    this.selectedItem,
    required this.items,
    required this.onChanged,
    this.validator,
    this.borderRadius = 10,
    this.focusedBorder,
    this.enabledBorder,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      value: selectedItem,
      isExpanded: true,
      hint: MyText(
        text: hintText,
        textStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: Theme.of(context).hintColor,
            ),
      ),
      style: Theme.of(context).textTheme.bodyMedium,
      dropdownColor: null,
      icon: const Icon(Icons.arrow_drop_down),
      iconSize: 20,
      elevation: 10,
      onChanged: onChanged,
      items: items.map<DropdownMenuItem<String>>((String value) {
        return DropdownMenuItem<String>(
          value: value,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        );
      }).toList(),
      decoration: InputDecoration(
        isDense: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        filled: true,
        fillColor: Theme.of(context).scaffoldBackgroundColor,
        errorStyle: TextStyle(
          color: const Color(0xFFc4204e).withOpacity(0.8),
          fontWeight: FontWeight.bold,
          fontSize: 13,
        ),
        floatingLabelBehavior: FloatingLabelBehavior.always,
        focusedErrorBorder: OutlineInputBorder(
          borderSide: BorderSide(
            color: const Color(0xFFc4204e).withOpacity(0.8),
            width: 1,
          ),
          borderRadius: BorderRadius.circular(5),
        ),
        errorBorder: OutlineInputBorder(
          borderSide: BorderSide(
            color: const Color(0xFFc4204e).withOpacity(0.5),
            width: 1,
          ),
          borderRadius: BorderRadius.circular(5),
        ),
        focusedBorder: focusedBorder ??
            OutlineInputBorder(
              borderSide: BorderSide(
                  // color: Theme.of(context).primaryColorDark,
                  color: Theme.of(context).hintColor,
                  width: 1),
              borderRadius: BorderRadius.circular(borderRadius),
            ),
        enabledBorder: enabledBorder ??
            OutlineInputBorder(
              borderSide: BorderSide(
                color: Theme.of(context).hintColor,
                // color: Theme.of(context).primaryColorDark,
                width: 1,
              ),
              borderRadius: BorderRadius.circular(borderRadius),
            ),
      ),
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: validator,
    );
  }
}
