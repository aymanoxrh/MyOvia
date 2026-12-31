import 'dart:async';
import 'dart:convert';
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
// ignore: avoid_web_libraries_in_flutter
import 'dart:ui_web' as ui_web;

import 'package:flutter/material.dart';

import '../../../core/models/models.dart';
import '../../../core/services/physio3d_bridge.dart';
import 'physio_3d_viewer_controller.dart';

// web version dyal 3D viewer: iframe + postMessage bin Flutter w model 3D
class Physio3DViewer extends StatefulWidget {
  final Uri uri;
  final bool front;
  final bool rotate;
  final void Function(ZoneCorps zone) onSelection;
  final void Function()? onDeselection;
  final void Function()? onReady;
  final void Function(String message)? onError;
  final Physio3DViewerController? controller;

  const Physio3DViewer({
    super.key,
    required this.uri,
    required this.front,
    required this.rotate,
    required this.onSelection,
    this.onDeselection,
    this.onReady,
    this.onError,
    this.controller,
  });

  @override
  State<Physio3DViewer> createState() => _Physio3DViewerWebState();
}

class _Physio3DViewerWebState extends State<Physio3DViewer> {
  late final String _viewId;
  html.IFrameElement? _iframe;
  StreamSubscription<html.MessageEvent>? _messageSub;
  final Physio3DBridge _bridge = Physio3DBridge();
  bool _isReadyFired = false;
  double _zoomScale = 1.0;

  // CSS scale bach + / - zoom ykhdem f web (iframe cross-origin)
  void _applyZoomTransform() {
    if (_iframe == null) return;
    _iframe!.style.transformOrigin = 'center center';
    _iframe!.style.transition = 'transform 180ms ease-out';
    _iframe!.style.transform = 'scale($_zoomScale)';
  }

  @override
  void initState() {
    super.initState();
    _viewId = 'physio-3d-iframe-${identityHashCode(this)}';

    _iframe = html.IFrameElement()
      ..src = widget.uri.toString()
      ..style.border = 'none'
      ..style.width = '100%'
      ..style.height = '100%'
      ..style.backgroundColor = '#FAF8F5'
      ..style.pointerEvents = 'auto'
      ..allow = 'accelerometer; autoplay; encrypted-media; gyroscope; picture-in-picture'
      ..onLoad.listen((_) {
        if (mounted && !_isReadyFired) {
          _isReadyFired = true;
          widget.onReady?.call();
        }
      });

    ui_web.platformViewRegistry.registerViewFactory(
      _viewId,
      (int viewId) => _iframe!,
    );

    widget.controller?.attach(
      setView: _setView,
      setRotate: _setRotate,
      setSystems: _setSystems,
      resetCamera: _resetCamera,
      clearSelection: _clearSelection,
      selectPart: _selectPart,
      reload: _reload,
      zoomIn: _zoomIn,
      zoomOut: _zoomOut,
      setColor: _setColor,
    );

    _listenToWindowMessages();

    // timer fallback ila onLoad t3tlat chwiya
    Timer(const Duration(milliseconds: 1600), () {
      if (mounted && !_isReadyFired) {
        _isReadyFired = true;
        widget.onReady?.call();
      }
    });
  }

  void _listenToWindowMessages() {
    _messageSub = html.window.onMessage.listen((html.MessageEvent event) {
      final data = event.data;
      if (data == null) return;

      // 1. If data is a String
      if (data is String) {
        final raw = data.trim();
        if (raw.isEmpty || raw == '[object Object]') return;

        if (_bridge.isModelReady(raw)) {
          if (!_isReadyFired) {
            _isReadyFired = true;
            widget.onReady?.call();
          }
          return;
        }

        if (_bridge.isDeselection(raw)) {
          widget.onDeselection?.call();
          return;
        }

        // Try JSON decode if formatted as JSON object
        if (raw.startsWith('{') && raw.endsWith('}')) {
          try {
            final decoded = jsonDecode(raw);
            if (decoded is Map) {
              _processDataMapOrObject(decoded);
              return;
            }
          } catch (_) {}
        }

        // fallback ila message jat direct string (ex: "Biceps_brachii_muscle")
        final zone = _bridge.zoneFromMessage(raw);
        if (zone != null) {
          widget.onSelection(zone);
          return;
        }
      }

      // sinon n-qraw JS object / Map
      _processDataMapOrObject(data);
    });
  }

  void _processDataMapOrObject(dynamic data) {
    try {
      final type = _getPropString(data, 'type')?.toUpperCase() ??
                   _getPropString(data, 'event')?.toUpperCase() ??
                   _getPropString(data, 'action')?.toUpperCase() ?? '';

      if (type == 'MODEL_READY' || type == 'MODELREADY') {
        if (!_isReadyFired) {
          _isReadyFired = true;
          widget.onReady?.call();
        }
        return;
      }

      if (type == 'PART_DESELECTED' || type == 'DESELECT' || type == 'MUSCLE_DESELECTED') {
        widget.onDeselection?.call();
        return;
      }

      // Look for nested object: part, muscle, data, detail, payload, selectedPart, mesh
      final nested = _getProp(data, 'part') ??
                     _getProp(data, 'muscle') ??
                     _getProp(data, 'data') ??
                     _getProp(data, 'detail') ??
                     _getProp(data, 'payload') ??
                     _getProp(data, 'selectedPart') ??
                     _getProp(data, 'mesh');

      String? id;
      String? name;
      dynamic target = data;

      if (nested != null) {
        if (nested is String && nested.isNotEmpty && nested != '[object Object]') {
          id = nested.trim();
          name = nested.trim();
        } else {
          target = nested;
          id = _getPropString(nested, 'id') ??
               _getPropString(nested, 'meshId') ??
               _getPropString(nested, 'conceptId') ??
               _getPropString(nested, 'partId') ??
               _getPropString(nested, 'name');

          name = _getPropString(nested, 'name') ??
                 _getPropString(nested, 'label') ??
                 _getPropString(nested, 'title') ??
                 id;
        }
      }

      // Fallback to top-level properties if not found in nested
      id ??= _getPropString(data, 'id') ??
             _getPropString(data, 'meshId') ??
             _getPropString(data, 'conceptId') ??
             _getPropString(data, 'partId') ??
             _getPropString(data, 'name');

      name ??= _getPropString(data, 'name') ??
               _getPropString(data, 'label') ??
               _getPropString(data, 'title') ??
               id;

      if (id != null && id.isNotEmpty && id != '[object Object]') {
        final system = _getPropString(target, 'system')?.toLowerCase() ??
                       _getPropString(data, 'system')?.toLowerCase() ?? '';
        final isMuscleDynamic = _getProp(target, 'isMuscle') ?? _getProp(data, 'isMuscle');
        final bool isMuscle = (isMuscleDynamic is bool ? isMuscleDynamic : null) ??
            (system == 'muscular' || system == 'donor-muscle') ||
            (!id.toLowerCase().contains('bone') &&
             !id.toLowerCase().contains('patella') &&
             !id.toLowerCase().contains('vertebra') &&
             !id.toLowerCase().contains('femur') &&
             !id.toLowerCase().contains('tibia') &&
             !id.toLowerCase().contains('fibula'));

        final side = _bridge.determineSide(name ?? id, id);
        final nomAffiche = _bridge.translateAnatomyToFrench(name ?? id, side, isMuscle);

        final zone = ZoneCorps(
          idAnatomique: id,
          nomAffiche: nomAffiche,
          estMuscle: isMuscle,
          cote: side,
        );
        widget.onSelection(zone);
        return;
      }
    } catch (_) {
      // ignore invalid message payloads
    }
  }

  dynamic _getProp(dynamic obj, String prop) {
    if (obj == null) return null;
    if (obj is Map) return obj[prop];
    try {
      if (obj.isA<JSObject>()) {
        final jsObj = obj as JSObject;
        if (jsObj.has(prop)) {
          return jsObj.getProperty(prop.toJS)?.dartify();
        }
      }
    } catch (_) {}
    return null;
  }

  String? _getPropString(dynamic obj, String prop) {
    final val = _getProp(obj, prop);
    if (val == null) return null;
    if (val is String) {
      final s = val.trim();
      return (s.isNotEmpty && s != '[object Object]') ? s : null;
    }
    final s = val.toString().trim();
    return (s.isNotEmpty && s != '[object Object]') ? s : null;
  }

  void _post(Map<String, dynamic> message) {
    if (_iframe == null) return;
    try {
      _iframe!.contentWindow?.postMessage(jsonEncode(message), '*');
    } catch (_) {}
  }

  void _setView(bool front) {
    final view = front ? 'front' : 'back';
    _post({'type': 'SET_VIEW', 'action': 'setView', 'data': view, 'view': view});
  }

  void _setRotate(bool rotate) {
    _post({'type': 'SET_ROTATE', 'action': 'setRotate', 'data': rotate, 'rotate': rotate});
  }

  void _setSystems(bool muscles) {
    final systems = muscles
        ? const ['muscular', 'donor-muscle']
        : const ['skeletal', 'borrowed', 'connective'];
    _post({
      'type': 'setSystems',
      'action': 'setSystems',
      'data': systems,
      'systems': systems,
    });
  }

  void _resetCamera() {
    _zoomScale = 1.0;
    _applyZoomTransform();
    _post({'type': 'RESET_CAMERA', 'action': 'resetCamera'});
  }

  void _clearSelection() {
    _post({'type': 'CLEAR_SELECTION', 'action': 'clearSelection'});
  }

  void _selectPart(String name) {
    _post({'type': 'SELECT_PART', 'action': 'selectPart', 'data': name, 'name': name, 'id': name});
  }

  void _zoomIn() {
    _zoomScale = (_zoomScale + 0.25).clamp(0.75, 2.5);
    _applyZoomTransform();
    _post({'type': 'ZOOM', 'zoom': 'in', 'delta': 0.25, 'action': 'zoom'});
  }

  void _zoomOut() {
    _zoomScale = (_zoomScale - 0.25).clamp(0.75, 2.5);
    _applyZoomTransform();
    _post({'type': 'ZOOM', 'zoom': 'out', 'delta': -0.25, 'action': 'zoom'});
  }

  void _setColor(String hex) {
    _post({'type': 'SET_COLOR', 'color': hex, 'action': 'setColor'});
  }

  void _reload() {
    if (_iframe != null) {
      _isReadyFired = false;
      _iframe!.src = widget.uri.toString();
    }
  }

  @override
  void didUpdateWidget(covariant Physio3DViewer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.front != widget.front) {
      _setView(widget.front);
    }
    if (oldWidget.rotate != widget.rotate) {
      _setRotate(widget.rotate);
    }
  }

  @override
  void dispose() {
    _messageSub?.cancel();
    _bridge.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return HtmlElementView(viewType: _viewId);
  }
}
