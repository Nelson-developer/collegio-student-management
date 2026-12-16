import 'package:flutter/material.dart';

class ErrorHandler {
  static String getErrorMessage(Object e) =>
      e.toString().replaceFirst('Exception: ', '');
  static void showError(BuildContext c, Object e) => ScaffoldMessenger.of(c)
      .showSnackBar(
        SnackBar(
          content: Text(getErrorMessage(e)),
          backgroundColor: Colors.red,
        ),
      );
  static void showSuccess(BuildContext c, String m) => ScaffoldMessenger.of(c)
      .showSnackBar(SnackBar(content: Text(m), backgroundColor: Colors.green));
}
