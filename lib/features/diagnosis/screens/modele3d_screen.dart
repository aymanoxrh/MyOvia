import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/constants/myovia_colors.dart';
import '../../../core/models/models.dart';
import '../../../core/router/routes.dart';
import '../../../core/services/physio3d_bridge.dart';
import '../../../shared/widgets/common.dart';
import '../widgets/physio_3d_viewer.dart';

// screen dyal model 3D: user kay-clicki direct 3la muscle li kay-drbo
class Modele3dScreen extends ConsumerStatefulWidget {
  const Modele3dScreen({super.key});

  @override
  ConsumerState<Modele3dScreen> createState() => _Modele3dScreenState();
}

class _Modele3dScreenState extends ConsumerState<Modele3dScreen> {
  final Physio3DViewerController _viewerController = Physio3DViewerController();
  final Physio3DBridge _bridge = Physio3DBridge();
  bool _viewerReady = false;
  String? _errorMessage;
  bool _rotationActive = false;
  ZoneCorps? _selection;

  @override
  void initState() {
    super.initState();
    _selection = null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(diagnosticProvider.notifier).clearZone();
      }
    });
  }

  @override
  void dispose() {
    _bridge.dispose();
    super.dispose();
  }

  void _continuerVersDiagnosticIA() {
    final zone = _selection;
    if (zone == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Touchez un muscle sur le modèle 3D pour commencer le diagnostic'),
        duration: Duration(seconds: 2),
      ));
      return;
    }
    ref.read(diagnosticProvider.notifier).reset();
    ref.read(diagnosticProvider.notifier).setZone(zone);
    context.go(RouteNames.diagnosticIa);
  }

  void _reinitialiserSelection() {
    _viewerController.clearSelection();
    setState(() {
      _selection = null;
    });
    ref.read(diagnosticProvider.notifier).clearZone();
  }

  void _rechargerViewer() {
    setState(() {
      _errorMessage = null;
      _viewerReady = false;
    });
    _viewerController.reload();
  }

  @override
  Widget build(BuildContext context) {
    final modele = ref.watch(modele3dStateProvider);
    final notifier = ref.read(modele3dStateProvider.notifier);

    final viewerUri = _bridge.viewerUri(
      front: modele.face,
      rotate: _rotationActive,
      bg: 'FAF8F5',
    );

    return Scaffold(
      backgroundColor: MyoviaColors.creme,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: MyoviaSpace.page),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              Row(
                children: [
                  const BoutonRetour(),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Modèle 3D',
                      style: MyoviaText.titreEcran(context),
                    ),
                  ),
                  IconButton(
                    onPressed: _rechargerViewer,
                    icon: const Icon(Icons.refresh_rounded, color: MyoviaColors.midnight),
                    tooltip: 'Recharger le modèle 3D',
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // banner dyal muscle li t-khtar wla hint bach y-khtar
              if (_selection != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: MyoviaColors.midnight,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: MyoviaColors.midnight.withValues(alpha: 0.15),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.my_location_rounded,
                          color: MyoviaColors.chair, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _selection!.nomAffiche,
                              style: const TextStyle(
                                color: MyoviaColors.blanc,
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _selection!.estMuscle ? 'Système musculaire' : 'Structure osseuse',
                              style: TextStyle(
                                color: MyoviaColors.blanc.withValues(alpha: 0.75),
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: _reinitialiserSelection,
                        icon: const Icon(Icons.close_rounded,
                            color: MyoviaColors.blanc, size: 20),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                        splashRadius: 18,
                        tooltip: 'Désélectionner',
                      ),
                    ],
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: MyoviaColors.blanc,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: MyoviaColors.os),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.touch_app_rounded,
                          color: MyoviaColors.chair, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Touchez directement le muscle sur le modèle 3D',
                          style: TextStyle(
                            color: MyoviaColors.midnight.withValues(alpha: 0.9),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              // viewport dyal 3D viewer
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: MyoviaColors.blanc,
                    borderRadius: BorderRadius.circular(MyoviaSpace.carte),
                    border: Border.all(color: MyoviaColors.os),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    children: [
                      // web iframe / mobile webview
                      Physio3DViewer(
                        uri: viewerUri,
                        front: modele.face,
                        rotate: _rotationActive,
                        controller: _viewerController,
                        onSelection: (zone) {
                          if (!mounted) return;
                          setState(() {
                            _selection = zone;
                          });
                          ref.read(diagnosticProvider.notifier).setZone(zone);
                        },
                        onDeselection: () {
                          if (!mounted) return;
                          setState(() {
                            _selection = null;
                          });
                          ref.read(diagnosticProvider.notifier).clearZone();
                        },
                        onReady: () {
                          if (mounted) {
                            setState(() {
                              _viewerReady = true;
                              _errorMessage = null;
                            });
                          }
                        },
                        onError: (err) {
                          if (mounted) {
                            setState(() => _errorMessage = err);
                          }
                        },
                      ),

                      // Loading indicator
                      if (!_viewerReady)
                        Container(
                          color: MyoviaColors.creme.withValues(alpha: 0.94),
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const CircularProgressIndicator(color: MyoviaColors.chair),
                                const SizedBox(height: 14),
                                const Text(
                                  'Chargement de l\'Atlas 3D...',
                                  style: TextStyle(
                                    color: MyoviaColors.midnight,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'https://physio-3d.vercel.app/',
                                  style: TextStyle(
                                    color: MyoviaColors.texteSecondaire,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                      // Network notification banner if applicable
                      if (_errorMessage != null)
                        Positioned(
                          top: 10,
                          left: 10,
                          right: 10,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: MyoviaColors.midnight.withValues(alpha: 0.92),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.wifi_off_rounded, color: MyoviaColors.blanc, size: 16),
                                const SizedBox(width: 8),
                                const Expanded(
                                  child: Text(
                                    'Connexion au 3D perturbée',
                                    style: TextStyle(color: MyoviaColors.blanc, fontSize: 12),
                                  ),
                                ),
                                TextButton(
                                  onPressed: _rechargerViewer,
                                  style: TextButton.styleFrom(
                                    foregroundColor: MyoviaColors.chair,
                                    padding: const EdgeInsets.symmetric(horizontal: 8),
                                    minimumSize: Size.zero,
                                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: const Text('Réessayer', style: TextStyle(fontWeight: FontWeight.w700)),
                                ),
                              ],
                            ),
                          ),
                        ),

                      // controls (+, -, rotation, reset)
                      Positioned(
                        top: 14,
                        right: 14,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _rond(
                              Icons.add_rounded,
                              () => _viewerController.zoomIn(),
                              tooltip: 'Zoom avant (+)',
                            ),
                            const SizedBox(height: 8),
                            _rond(
                              Icons.remove_rounded,
                              () => _viewerController.zoomOut(),
                              tooltip: 'Zoom arrière (−)',
                            ),
                            const SizedBox(height: 8),
                            _rond(
                              Icons.rotate_right_rounded,
                              () {
                                final prochain = !_rotationActive;
                                setState(() => _rotationActive = prochain);
                                _viewerController.setRotate(prochain);
                              },
                              actif: _rotationActive,
                              tooltip: 'Rotation 360°',
                            ),
                            const SizedBox(height: 8),
                            _rond(
                              Icons.restart_alt_rounded,
                              () => _viewerController.resetCamera(),
                              tooltip: 'Recadrer',
                            ),
                          ],
                        ),
                      ),

                      // toggle muscles / os
                      Positioned(
                        bottom: 12,
                        right: 12,
                        child: Material(
                          color: MyoviaColors.blanc.withValues(alpha: 0.94),
                          borderRadius: BorderRadius.circular(20),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: () {
                              final prochain = !modele.muscles;
                              notifier.update(muscles: prochain);
                              _viewerController.setSystems(prochain);
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: MyoviaColors.os),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    modele.muscles ? Icons.accessibility_new_rounded : Icons.type_specimen_rounded,
                                    size: 16,
                                    color: MyoviaColors.chairProfonde,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    modele.muscles ? 'Muscles' : 'Os',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: MyoviaColors.midnight,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // switch Face / Dos
              Row(
                children: [
                  Expanded(
                    child: ChipMyovia(
                      'Face',
                      actif: modele.face,
                      onTap: () {
                        notifier.update(face: true);
                        _viewerController.setView(true);
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ChipMyovia(
                      'Dos',
                      actif: !modele.face,
                      onTap: () {
                        notifier.update(face: false);
                        _viewerController.setView(false);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // continue button -> diagnostic IA
              BoutonPrincipal(
                'Continuer',
                onPressed: _continuerVersDiagnosticIA,
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _rond(
    IconData icone,
    VoidCallback onTap, {
    bool actif = false,
    String? tooltip,
  }) {
    final button = Material(
      color: actif ? MyoviaColors.chair : MyoviaColors.chairProfonde,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      elevation: 2,
      shadowColor: Colors.black26,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icone, color: MyoviaColors.blanc, size: 20),
        ),
      ),
    );

    if (tooltip != null) {
      return Tooltip(message: tooltip, child: button);
    }
    return button;
  }
}
