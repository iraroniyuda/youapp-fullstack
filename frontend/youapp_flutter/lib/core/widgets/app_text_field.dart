import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppTextField extends StatelessWidget {
  final Key? fieldKey;

  final TextEditingController? controller;
  final String? initialValue;

  final bool obscure;
  final bool readOnly;
  final bool enabled;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final FocusNode? focusNode;
  final void Function(String)? onSubmitted;
  final void Function(String)? onChanged;
  final VoidCallback? onTap;
  final List<TextInputFormatter>? inputFormatters;
  final TextCapitalization textCapitalization;

  final int? maxLines;
  final int? minLines;

  final String? hint;
  final Widget? leading;
  final Widget? trailing;
  final String? Function(String?)? validator;
  final AutovalidateMode autovalidateMode;

  const AppTextField({
    super.key,
    this.fieldKey,
    this.controller,
    this.initialValue,
    this.obscure = false,
    this.readOnly = false,
    this.enabled = true,
    this.keyboardType,
    this.textInputAction,
    this.focusNode,
    this.onSubmitted,
    this.onChanged,
    this.onTap,
    this.inputFormatters,
    this.textCapitalization = TextCapitalization.none,
    this.maxLines = 1,
    this.minLines,
    this.hint,
    this.leading,
    this.trailing,
    this.validator,
    this.autovalidateMode = AutovalidateMode.disabled,
  });

  @override
  Widget build(BuildContext context) {
    final isPassword = obscure == true;

    return TextFormField(
      key: fieldKey,
      controller: controller,
      initialValue: controller == null ? initialValue : null,
      enabled: enabled,
      readOnly: readOnly,
      onTap: onTap,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      focusNode: focusNode,
      onFieldSubmitted: onSubmitted,
      onChanged: onChanged,
      inputFormatters: inputFormatters,
      textCapitalization: textCapitalization,

      obscureText: isPassword,
      obscuringCharacter: '*',

      enableSuggestions: !isPassword,
      autocorrect: !isPassword,

      maxLines: isPassword ? 1 : maxLines,
      minLines: isPassword ? 1 : minLines,

      validator: validator,
      autovalidateMode: autovalidateMode,

      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: leading,
        suffixIcon: trailing,
      ),
    );
  }
}
