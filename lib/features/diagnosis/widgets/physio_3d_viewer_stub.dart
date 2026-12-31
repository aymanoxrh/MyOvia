import 'package:flutter/material.dart';

import '../../../core/models/models.dart';
import 'physio_3d_viewer_controller.dart';

// fallback stub ila l-platform ma fih la html la mobile webview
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
  State<Physio3DViewer> createState() => _Physio3DViewerStubState();
}

class _Physio3DViewerStubState extends State<Physio3DViewer> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.onReady?.call();
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'Modèle 3D non supporté sur cette plateforme',
        style: TextStyle(color: Colors.grey),
      ),
    );
  }
}
