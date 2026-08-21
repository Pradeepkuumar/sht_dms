import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dms_app/appColors/appColors.dart';
import 'package:dms_app/utils/appTextStyles.dart';

class CustomTextField extends StatefulWidget {
  final String? labelText;
  final String hintText;
  final Icon? prefixIcon;
  final String? errorText;
  final TextEditingController? controller;
  final bool obscureText;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final TextCapitalization? textCapitalization;
  final int? maxLines;
  final bool? readOnly;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  const CustomTextField(
      {super.key,
      required this.labelText,
      required this.hintText,
      required this.prefixIcon,
      this.controller,
      this.errorText,
      this.obscureText = true,
      this.keyboardType = TextInputType.text,
      this.textInputAction = TextInputAction.done,
      this.textCapitalization = TextCapitalization.none,
      this.maxLines,
      this.readOnly,
      this.onChanged,
      this.onSubmitted});
  @override
  _CustomTextField createState() => _CustomTextField();
}

class AddCommentTextField extends StatefulWidget {
  final String? labelText;
  final String hintText;
  final Icon? prefixIcon;
  final String? errorText;
  final TextEditingController? controller;
  final bool obscureText;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final TextCapitalization? textCapitalization;
  final int? maxLines;
  final ValueChanged<String>? onChanged;
  const AddCommentTextField(
      {super.key,
      required this.labelText,
      required this.hintText,
      required this.prefixIcon,
      this.controller,
      this.errorText,
      this.obscureText = true,
      this.keyboardType = TextInputType.text,
      this.textInputAction = TextInputAction.done,
      this.textCapitalization = TextCapitalization.none,
      this.maxLines,
      this.onChanged});
  @override
  _addCommentTextField createState() => _addCommentTextField();
}

class _CustomTextField extends State<CustomTextField> {
  late bool _obscureText;

  @override
  void initState() {
    super.initState();
    _obscureText = widget.obscureText;
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controller,
      obscureText: _obscureText,
      keyboardType: widget.keyboardType,
      textCapitalization: widget.textCapitalization ?? TextCapitalization.none,
      textInputAction: widget.textInputAction,
      maxLines: widget.maxLines ?? 1,
      minLines: 1,
      onChanged: (value) {
        widget.onChanged?.call(value);
      },
      onSubmitted: widget.onSubmitted,
      readOnly: widget.readOnly ?? false,
      style: AppTextStyle.tsTextFieldCustom(
          Get.isDarkMode ? AppColors.white : AppColors.black, 14),
      cursorColor: Get.isDarkMode ? AppColors.white : AppColors.black,
      decoration: InputDecoration(
        labelText: widget.labelText,
        filled: true,
        fillColor: Get.isDarkMode ? AppColors.mainColor : AppColors.grey200,
        labelStyle: AppTextStyle.tsTextFieldCustom(
            Get.isDarkMode ? AppColors.white : AppColors.black, 14),
        hintText: widget.hintText,
        hintStyle: AppTextStyle.tsTextFieldCustom(
            Get.isDarkMode ? AppColors.white : AppColors.black, 14),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(
              color: Get.isDarkMode ? AppColors.mainColor : AppColors.grey300,
              width: 1.0),
          borderRadius: BorderRadius.circular(8.0),
        ),
        errorBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: AppColors.red400, width: 1.0),
          borderRadius: BorderRadius.circular(8.0),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderSide: BorderSide(color: AppColors.red400, width: 1.0),
          borderRadius: BorderRadius.circular(8.0),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: AppColors.mainColor, width: 1.0),
          borderRadius: BorderRadius.circular(8.0),
        ),
        prefixIcon: widget.prefixIcon,
        iconColor: AppColors.main50,
        errorText: widget.errorText,
        errorStyle: AppTextStyle.tsTextFieldCustom(AppColors.red400, 10),
        suffixIcon: widget.obscureText
            ? IconButton(
                icon: Icon(
                  _obscureText ? Icons.visibility_off : Icons.visibility,
                  color: AppColors.mainColor,
                ),
                onPressed: () {
                  setState(() {
                    _obscureText = !_obscureText;
                  });
                },
              )
            : null,
      ),
    );
  }
}

class _addCommentTextField extends State<AddCommentTextField> {
  late bool _obscureText;

  @override
  void initState() {
    super.initState();
    _obscureText = widget.obscureText;
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controller,
      obscureText: _obscureText,
      keyboardType: widget.keyboardType,
      textCapitalization: widget.textCapitalization ?? TextCapitalization.none,
      textInputAction: widget.textInputAction,
      maxLines: widget.maxLines ?? 1,
      minLines: 1,
      onChanged: (value) {
        widget.onChanged?.call(value);
      },
      style: AppTextStyle.tsTextFieldCustom(
          Get.isDarkMode ? AppColors.white : AppColors.black, 12),
      cursorColor: Get.isDarkMode ? AppColors.white : AppColors.black,
      decoration: InputDecoration(
        labelText: widget.labelText,
        filled: true,
        fillColor: Get.isDarkMode ? AppColors.mainDarkColor : AppColors.white,
        labelStyle: AppTextStyle.tsTextFieldCustom(
            Get.isDarkMode ? AppColors.white : AppColors.black, 12),
        hintText: widget.hintText,
        hintStyle: AppTextStyle.tsTextFieldCustom(
            Get.isDarkMode ? AppColors.white : AppColors.black, 12),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(
              color:
                  Get.isDarkMode ? AppColors.mainDarkColor : AppColors.grey400,
              width: 1.0),
          borderRadius: BorderRadius.circular(25.0),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(
              color: Get.isDarkMode ? AppColors.mainDarkColor : AppColors.white,
              width: 1.0),
          borderRadius: BorderRadius.circular(25.0),
        ),
        prefixIcon: widget.prefixIcon,
        iconColor: AppColors.main50,
        errorText: widget.errorText,
        errorStyle: AppTextStyle.tsTextFieldCustom(AppColors.red400, 10),
        suffixIcon: widget.obscureText
            ? IconButton(
                icon: Icon(
                  _obscureText ? Icons.visibility_off : Icons.visibility,
                  color: AppColors.mainColor,
                ),
                onPressed: () {
                  setState(() {
                    _obscureText = !_obscureText;
                  });
                },
              )
            : null,
      ),
    );
  }
}

class CustomTextFormField extends StatefulWidget {
  final String? labelText;
  final String hintText;
  final Icon? prefixIcon;
  final String? errorText;
  final TextEditingController? controller;
  final bool obscureText;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final TextCapitalization? textCapitalization;
  final int? maxLines;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;

  const CustomTextFormField(
      {super.key,
      required this.labelText,
      required this.hintText,
      required this.prefixIcon,
      this.controller,
      this.errorText,
      this.obscureText = true,
      this.keyboardType = TextInputType.text,
      this.textInputAction = TextInputAction.done,
      this.textCapitalization = TextCapitalization.none,
      this.maxLines,
      this.validator,
      this.onChanged});
  @override
  _CustomTextFormField createState() => _CustomTextFormField();
}

class _CustomTextFormField extends State<CustomTextFormField> {
  late bool _obscureText;
  @override
  void initState() {
    super.initState();
    _obscureText = widget.obscureText;
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      obscureText: _obscureText,
      keyboardType: widget.keyboardType,
      textCapitalization: widget.textCapitalization ?? TextCapitalization.none,
      textInputAction: widget.textInputAction,
      maxLines: widget.maxLines ?? 1,
      minLines: 1,
      validator: widget.validator,
      onChanged: (value) {
        widget.onChanged?.call(value);
      },
      style: AppTextStyle.tsTextFieldCustom(
          Get.isDarkMode ? AppColors.white : AppColors.black, 14),
      cursorColor: Get.isDarkMode ? AppColors.white : AppColors.black,
      decoration: InputDecoration(
        labelText: widget.labelText,
        filled: true,
        fillColor: Get.isDarkMode ? AppColors.mainDarkColor : AppColors.grey400,
        labelStyle: AppTextStyle.tsTextFieldCustom(
            Get.isDarkMode ? AppColors.white : AppColors.black, 14),
        hintText: widget.hintText,
        hintStyle: AppTextStyle.tsTextFieldCustom(
            Get.isDarkMode ? AppColors.white : AppColors.black, 14),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(
              color:
                  Get.isDarkMode ? AppColors.mainDarkColor : AppColors.grey400,
              width: 1.0),
          borderRadius: BorderRadius.circular(8.0),
        ),
        errorBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: AppColors.red400, width: 1.0),
          borderRadius: BorderRadius.circular(8.0),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: AppColors.red400, width: 1.0),
          borderRadius: BorderRadius.circular(8.0),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: AppColors.mainColor, width: 1.0),
          borderRadius: BorderRadius.circular(8.0),
        ),
        prefixIcon: widget.prefixIcon,
        iconColor: AppColors.main50,
        errorText: widget.errorText,
        errorStyle: AppTextStyle.tsTextFieldCustom(AppColors.red400, 10),
        suffixIcon: widget.obscureText
            ? IconButton(
                icon: Icon(
                  _obscureText ? Icons.visibility_off : Icons.visibility,
                  color: AppColors.mainColor,
                ),
                onPressed: () {
                  setState(() {
                    _obscureText = !_obscureText;
                  });
                },
              )
            : null,
      ),
    );
  }
}
