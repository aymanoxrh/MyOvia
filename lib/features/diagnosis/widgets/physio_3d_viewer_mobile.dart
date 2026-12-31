import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../core/constants/myovia_colors.dart';
import '../../../core/models/models.dart';
import '../../../core/services/physio3d_bridge.dart';
import 'physio_3d_viewer_controller.dart';

// mobile version (Android/iOS) b webview_flutter
// f desktop kay-affichi fallback button bach ma y-crashich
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
  State<Physio3DViewer> createState() => _Physio3DViewerMobileState();
}

class _Physio3DViewerMobileState extends State<Physio3DViewer> {
  Physio3DBridge? _bridge;
  WebViewController? _webViewController;
  bool _isSupported = false;

  @override
  void initState() {
    super.initState();
    _checkSupportAndInit();
  }

  void _checkSupportAndInit() {
    // check platform l-ewel 9bel WebViewPlatform bach desktop ma y-tfiich
    try {
      _isSupported = (Platform.isAndroid || Platform.isIOS) &&
          Physio3DBridge.isSupported;
    } catch (_) {
      _isSupported = false;
    }

    if (_isSupported) {
      _initMobileWebView();
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        widget.onReady?.call();
      });
    }
  }

  void _initMobileWebView() {
    final bridge = Physio3DBridge();
    final controller = bridge.buildController(
      front: widget.front,
      onSelection: widget.onSelection,
      onDeselection: widget.onDeselection,
      onReady: widget.onReady,
      onError: widget.onError,
    );

    _bridge = bridge;
    _webViewController = controller;

    widget.controller?.attach(
      setView: (front) => _bridge?.setView(front),
      setRotate: (rotate) => _bridge?.setRotate(rotate),
      setSystems: (muscles) => _bridge?.toggleMode(muscles),
      resetCamera: () => _bridge?.resetCamera(),
      clearSelection: () => _bridge?.clearSelection(),
      selectPart: (part) => _bridge?.selectPart(part),
      reload: () => _bridge?.loadViewer(front: widget.front),
      zoomIn: () => _bridge?.zoomIn(),
      zoomOut: () => _bridge?.zoomOut(),
      setColor: (hex) => _bridge?.setColor(hex),
    );
  }

  @override
  void didUpdateWidget(covariant Physio3DViewer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_isSupported && _bridge != null) {
      if (oldWidget.front != widget.front) {
        _bridge!.setView(widget.front);
      }
      if (oldWidget.rotate != widget.rotate) {
        _bridge!.setRotate(widget.rotate);
      }
    }
  }

  @override
  void dispose() {
    _bridge?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isSupported && _webViewController != null) {
      return WebViewWidget(controller: _webViewController!);
    }

    // fallback ila kan run f desktop (Windows/macOS/Linux)
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: MyoviaColors.chair.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.view_in_ar_rounded,
                color: MyoviaColors.chair,
                size: 32,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Atlas 3D Human Anatomy',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: MyoviaColors.midnight,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Le modèle 3D complet s\'exécute en ligne sur https://physio-3d.vercel.app/',
              style: TextStyle(
                fontSize: 13,
                color: MyoviaColors.texteSecondaire,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () async {
                final uri = widget.uri;
                if (await canLaunchUrl(uri)) {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                }
              },
              icon: const Icon(Icons.open_in_browser_rounded, size: 18),
              label: const Text('Ouvrir l\'Atlas 3D'),
              style: ElevatedButton.styleFrom(
                backgroundColor: MyoviaColors.chair,
                foregroundColor: MyoviaColors.blanc,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
