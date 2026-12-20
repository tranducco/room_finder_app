import 'dart:ui_web' as ui_web;

import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

final Set<String> _registeredViewTypes = <String>{};

/// Nhúng Google Maps tương tác trực tiếp bằng iframe trên Flutter Web.
Widget buildRoomMapEmbed({
  required String embedUrl,
  required String fullAddress,
  required String district,
  required VoidCallback onOpenMap,
}) {
  final viewType = 'room-gmap-${embedUrl.hashCode}';

  if (!_registeredViewTypes.contains(viewType)) {
    _registeredViewTypes.add(viewType);
    ui_web.platformViewRegistry.registerViewFactory(viewType, (int viewId) {
      final wrapper = web.HTMLDivElement()
        ..style.width = '100%'
        ..style.height = '100%'
        ..style.position = 'relative'
        ..style.overflow = 'hidden'
        ..style.borderRadius = '12px'
        ..style.boxSizing = 'border-box'
        ..style.border = '1px solid #E5E7EB'
        ..style.backgroundColor = '#F1F5F9';

      final iframe = web.HTMLIFrameElement()
        ..src = embedUrl
        ..style.position = 'absolute'
        ..style.top = '0'
        ..style.left = '0'
        ..style.width = '100%'
        ..style.height = '100%'
        ..style.border = '0'
        ..style.display = 'block'
        ..allowFullscreen = true;
      iframe.setAttribute('loading', 'eager');
      iframe.setAttribute('referrerpolicy', 'no-referrer-when-downgrade');
      wrapper.append(iframe);
      return wrapper;
    });
  }

  return HtmlElementView(viewType: viewType);
}
