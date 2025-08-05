import 'package:flutter/material.dart'
    show BuildContext, Widget, StatelessWidget;
import 'package:flutter_template/core/views/error/default_error_view.dart';

class SomethingWentWrongView extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      DefaultErrorView(message: 'Oops, Something Went Wrong.');
}
