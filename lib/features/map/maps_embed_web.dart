import 'dart:ui_web' as ui_web;
import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

Widget buildGoogleMapsEmbedView({
  required String embedUrl,
  required String venueName,
  required double latitude,
  required double longitude,
  required VoidCallback onOpenDirections,
}) {
  return _WebGoogleMapsEmbed(embedUrl: embedUrl);
}

class _WebGoogleMapsEmbed extends StatefulWidget {
  final String embedUrl;
  const _WebGoogleMapsEmbed({required this.embedUrl});

  @override
  State<_WebGoogleMapsEmbed> createState() => _WebGoogleMapsEmbedState();
}

class _WebGoogleMapsEmbedState extends State<_WebGoogleMapsEmbed> {
  static int _counter = 0;
  late String _viewType;

  @override
  void initState() {
    super.initState();
    _registerView(widget.embedUrl);
  }

  @override
  void didUpdateWidget(covariant _WebGoogleMapsEmbed oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.embedUrl != widget.embedUrl) {
      _registerView(widget.embedUrl);
    }
  }

  void _registerView(String url) {
    _counter++;
    _viewType = 'biletixx-google-map-$_counter';
    ui_web.platformViewRegistry.registerViewFactory(_viewType, (int viewId) {
      final iframe = web.HTMLIFrameElement()
        ..src = url
        ..style.border = '0'
        ..style.width = '100%'
        ..style.height = '100%'
        ..allowFullscreen = true;
      iframe.setAttribute('loading', 'lazy');
      iframe.setAttribute('referrerpolicy', 'no-referrer-when-downgrade');
      return iframe;
    });
  }

  @override
  Widget build(BuildContext context) {
    return HtmlElementView(
      key: ValueKey(_viewType),
      viewType: _viewType,
    );
  }
}
