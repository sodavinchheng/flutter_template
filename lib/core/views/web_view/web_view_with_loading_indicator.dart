import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class WebViewWithLoadingIndicator extends StatefulWidget {
  final String url;

  WebViewWithLoadingIndicator({required this.url});

  @override
  _WebViewWithLoadingIndicatorState createState() =>
      _WebViewWithLoadingIndicatorState();
}

class _WebViewWithLoadingIndicatorState
    extends State<WebViewWithLoadingIndicator> {
  bool _isLoading = true;

  @override
  Widget build(BuildContext context) {
    WebViewController _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) => setState(() => _isLoading = false),
        ),
      )
      ..loadRequest(Uri.parse(widget.url));

    return Stack(
      children: [
        WebViewWidget(controller: _controller),
        _isLoading ? Center(child: CircularProgressIndicator()) : SizedBox(),
      ],
    );
  }
}
