import 'package:flutter/material.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

Widget createTextField({
  TextInputType type = TextInputType.text,
  TextInputAction action = TextInputAction.done,
  TextEditingController? controller,
  String? labelText,
  String? helperText,
  bool obscureText = false,
  String? Function(String?)? validator,
  bool autoValidate = false,
  void Function(String)? onChanged,
  void Function(String)? onSubmit,
}) {
  return TextFormField(
    keyboardType: type,
    textInputAction: action,
    autovalidateMode: autoValidate ? AutovalidateMode.onUserInteraction : null,
    onFieldSubmitted: onSubmit,
    onChanged: onChanged,
    controller: controller,
    decoration: InputDecoration(
      labelText: labelText,
      helperText: helperText,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(),
      ),
    ),
    validator: validator,
    obscureText: obscureText,
    enableSuggestions: false,
    autocorrect: false,
  );
}

Widget createPinCodeTextField({
  required BuildContext context,
  required int length,
  required void Function(String) onCompleted,
  TextEditingController? controller,
  String? Function(String?)? validator,
  void Function(String)? onChanged,
  PinCodeFieldShape shape = PinCodeFieldShape.underline,
  bool obscureText = true,
  bool enableAutofill = false,
}) {
  return PinCodeTextField(
    appContext: context,
    length: length,
    animationType: AnimationType.fade,
    autoFocus: true,
    autoDismissKeyboard: false,
    autoDisposeControllers: true,
    enablePinAutofill: enableAutofill,
    pinTheme: PinTheme(
      shape: shape,
      activeColor: Theme.of(context).primaryColor,
      selectedColor: Theme.of(context).primaryColor,
      inactiveColor: Colors.grey,
    ),
    controller: controller,
    keyboardType: TextInputType.number,
    obscureText: obscureText,
    validator: validator,
    onChanged: onChanged ?? (value) {},
    onCompleted: onCompleted,
  );
}
