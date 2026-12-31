import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../models/models.dart';
import 'env.dart';

// bridge bin Flutter w model 3D (https://physio-3d.vercel.app/)
// kay-rbet clicks dyal muscles m3a diagnostic flow
class Physio3DBridge {
  WebViewController? _controller;

  void attach(WebViewController controller) {
    _controller = controller;
  }

  // url dyal viewer m3a default params (view, rotate, bg)
  Uri viewerUri({
    bool front = true,
    bool rotate = false,
    String bg = 'FAF8F5',
  }) {
    final base = Uri.parse(Env.physio3dUrl);
    final params = Map<String, String>.from(base.queryParameters);
    params['bg'] = bg;
    params['view'] = front ? 'front' : 'back';
    params['mode'] = 'complete';
    params['rotate'] = rotate ? 'true' : 'false';
    return base.replace(queryParameters: params);
  }

  // check wach mobile webview khdam f had platform
  static bool get isSupported {
    try {
      if (kIsWeb) return false;
      if (defaultTargetPlatform != TargetPlatform.android &&
          defaultTargetPlatform != TargetPlatform.iOS) {
        return false;
      }
      return WebViewPlatform.instance != null;
    } catch (_) {
      return false;
    }
  }

  // setup dyal WebViewController + JS channels dyal selection
  WebViewController? buildController({
    required void Function(ZoneCorps) onSelection,
    void Function()? onDeselection,
    void Function()? onReady,
    void Function(String)? onError,
    bool front = true,
  }) {
    if (!isSupported) return null;
    final c = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFFFAF8F5))
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) {
            _injectBridge();
            onReady?.call();
          },
          onWebResourceError: (e) {
            if (e.isForMainFrame == true && (e.errorCode == -2 || e.errorCode == -6 || e.errorCode == -8)) {
              onError?.call(e.description);
            }
          },
        ),
      );

    void messageHandler(JavaScriptMessage message) {
      _handleIncomingMessage(
        message.message,
        onSelection: onSelection,
        onDeselection: onDeselection,
        onReady: onReady,
      );
    }

    // channels li kay-tsta3mlo bach JS ysifet message l Flutter
    c.addJavaScriptChannel('MyoviaAnatomyChannel', onMessageReceived: messageHandler);
    c.addJavaScriptChannel('MuscleChannel', onMessageReceived: messageHandler);
    c.addJavaScriptChannel('HumanAtlas', onMessageReceived: messageHandler);

    c.loadRequest(viewerUri(front: front));
    _controller = c;
    return c;
  }

  // shim JS bach ay click wla deselect ywsel l Flutter f mobile webview
  void _injectBridge() {
    _controller?.runJavaScript('''
      (function() {
        if (window.__myoviaBridgeInstalled) return;
        window.__myoviaBridgeInstalled = true;

        function forward(value) {
          if (value === null || value === undefined) return;
          var text = typeof value === 'string' ? value : JSON.stringify(value);
          try {
            if (window.MyoviaAnatomyChannel && typeof window.MyoviaAnatomyChannel.postMessage === 'function') {
              window.MyoviaAnatomyChannel.postMessage(text);
            } else if (window.MuscleChannel && typeof window.MuscleChannel.postMessage === 'function') {
              window.MuscleChannel.postMessage(text);
            } else if (window.HumanAtlas && typeof window.HumanAtlas.postMessage === 'function') {
              window.HumanAtlas.postMessage(text);
            }
          } catch(e) {
            console.warn('[MyoviaBridge] postMessage error:', e);
          }
        }

        // Forward global callbacks
        var origMuscleClick = window.onMuscleClick;
        window.onMuscleClick = function(part) {
          forward({ type: 'MUSCLE_CLICK', event: 'muscleClick', part: part });
          if (typeof origMuscleClick === 'function') {
            try { origMuscleClick(part); } catch(_) {}
          }
        };

        var origPartClick = window.onPartClick;
        window.onPartClick = function(part) {
          forward({ type: 'PART_CLICK', event: 'partClick', part: part });
          if (typeof origPartClick === 'function') {
            try { origPartClick(part); } catch(_) {}
          }
        };

        // Listen to custom DOM events
        window.addEventListener('muscleClick', function(evt) {
          if (evt && evt.detail) forward(evt.detail);
        });
        window.addEventListener('partClick', function(evt) {
          if (evt && evt.detail) forward(evt.detail);
        });

        // Listen to window postMessage
        window.addEventListener('message', function(evt) {
          if (!evt || !evt.data) return;
          var d = evt.data;
          if (typeof d === 'string') {
            try { d = JSON.parse(d); } catch(_) { return; }
          }
          if (d && typeof d === 'object') {
            var t = (d.type || d.event || d.action || '').toString().toUpperCase();
            if (t.indexOf('CLICK') !== -1 || t.indexOf('SELECT') !== -1 || t.indexOf('READY') !== -1) {
              forward(d);
            }
          }
        });

        // Notify Flutter when model finishes loading
        if (window.Physio3D && typeof window.Physio3D.onReady === 'function') {
          window.Physio3D.onReady(function() {
            forward({ type: 'MODEL_READY', event: 'modelReady' });
          });
        }
      })();
    ''');
  }

  void _handleIncomingMessage(
    String rawMessage, {
    required void Function(ZoneCorps) onSelection,
    void Function()? onDeselection,
    void Function()? onReady,
  }) {
    final raw = rawMessage.trim();
    if (raw.isEmpty) return;

    if (isModelReady(raw)) {
      onReady?.call();
      return;
    }

    if (isDeselection(raw)) {
      onDeselection?.call();
      return;
    }

    final zone = zoneFromMessage(raw);
    if (zone != null) {
      onSelection(zone);
    }
  }

  bool isModelReady(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        final type = decoded['type']?.toString().toUpperCase();
        final event = decoded['event']?.toString().toLowerCase();
        return type == 'MODEL_READY' || event == 'modelready';
      }
    } catch (_) {}
    return false;
  }

  bool isDeselection(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        final type = decoded['type']?.toString().toUpperCase();
        final event = decoded['event']?.toString().toLowerCase();
        return type == 'MUSCLE_DESELECTED' ||
            type == 'PART_DESELECTED' ||
            type == 'DESELECT' ||
            event == 'muscledeselect' ||
            event == 'partdeselect' ||
            event == 'deselect';
      }
    } catch (_) {}
    return false;
  }

  ZoneCorps? zoneFromMessage(String raw) {
    final value = raw.trim();
    if (value.isEmpty || value == '[object Object]') return null;

    try {
      final decoded = jsonDecode(value);
      if (decoded is Map) {
        final d = decoded.cast<String, dynamic>();
        final part = d['part'] ?? d['muscle'] ?? d['data'] ?? d['detail'] ?? d['payload'] ?? d['selectedPart'] ?? d['mesh'] ?? d;
        if (part is Map) {
          final map = part.cast<String, dynamic>();
          final id = (map['id'] ?? map['conceptId'] ?? map['name'] ?? map['meshId'] ?? map['partId'])?.toString() ?? '';
          if (id.isNotEmpty) {
            final rawName = map['name']?.toString() ?? id;
            final system = map['system']?.toString().toLowerCase() ?? '';
            final bool isMuscle = (map['isMuscle'] as bool?) ??
                (system == 'muscular' || system == 'donor-muscle') ||
                rawName.toLowerCase().contains('muscle') ||
                rawName.toLowerCase().contains('tendon');

            final side = _determineSide(rawName, id);
            final nomAffiche = _translateAnatomyToFrench(rawName, side, isMuscle);

            return ZoneCorps(
              idAnatomique: id,
              nomAffiche: nomAffiche,
              estMuscle: isMuscle,
              cote: side,
            );
          }
        } else if (part is String && part.isNotEmpty && part != '[object Object]') {
          final rawStr = part.trim();
          final side = _determineSide(rawStr, rawStr);
          final bool isMuscle = !rawStr.toLowerCase().contains('bone') &&
              !rawStr.toLowerCase().contains('patella') &&
              !rawStr.toLowerCase().contains('vertebra');
          final nomAffiche = _translateAnatomyToFrench(rawStr, side, isMuscle);
          return ZoneCorps(
            idAnatomique: rawStr,
            nomAffiche: nomAffiche,
            estMuscle: isMuscle,
            cote: side,
          );
        }
      }
    } catch (_) {
      // Plain identifier string fallback
    }

    if (value.startsWith('{') || value.startsWith('[')) return null;
    final side = _determineSide(value, value);
    final bool isMuscle = !value.toLowerCase().contains('bone') &&
        !value.toLowerCase().contains('patella') &&
        !value.toLowerCase().contains('vertebra');
    final nomAffiche = _translateAnatomyToFrench(value, side, isMuscle);
    return ZoneCorps(
      idAnatomique: value,
      nomAffiche: nomAffiche,
      estMuscle: isMuscle,
      cote: side,
    );
  }

  String determineSide(String name, String id) => _determineSide(name, id);
  String translateAnatomyToFrench(String rawName, String side, bool isMuscle) =>
      _translateAnatomyToFrench(rawName, side, isMuscle);

  String _determineSide(String name, String id) {
    final n = name.toLowerCase();
    final i = id.toLowerCase();
    if (n.contains('left') || i.contains('left') || n.contains('gauche') || i.contains('gauche')) {
      return 'gauche';
    }
    if (n.contains('right') || i.contains('right') || n.contains('droit') || i.contains('droit')) {
      return 'droit';
    }
    return '';
  }

  // dictionary francais dyal muscles/bones (kay-tbedel English IDs l texte bayn)
  static const Map<String, String> _frenchDictionary = {
    // Quadriceps & Cuisse
    'rectus femoris': 'Droit fémoral (Quadriceps)',
    'vastus lateralis': 'Vaste latéral (Quadriceps)',
    'vastus medialis': 'Vaste médial (Quadriceps)',
    'vastus intermedius': 'Vaste intermédiaire (Quadriceps)',
    'quadriceps femoris': 'Quadriceps',
    'quadriceps': 'Quadriceps',
    'sartorius': 'Sartorius',
    'gracilis': 'Gracile (Adducteurs)',
    'pectineus': 'Pectiné',
    'adductor longus': 'Long adducteur',
    'adductor magnus': 'Grand adducteur',
    'adductor brevis': 'Court adducteur',
    'adductor': 'Adducteurs',
    'tensor fasciae latae': 'Tenseur du fascia lata (TFL)',

    // Ischio-jambiers & Fessiers
    'biceps femoris': 'Biceps fémoral (Ischio-jambiers)',
    'semitendinosus': 'Semi-tendineux (Ischio-jambiers)',
    'semimembranosus': 'Semi-membraneux (Ischio-jambiers)',
    'ischio': 'Ischio-jambiers',
    'hamstring': 'Ischio-jambiers',
    'gluteus maximus': 'Grand fessier',
    'gluteus medius': 'Moyen fessier',
    'gluteus minimus': 'Petit fessier',
    'gluteus': 'Fessiers',
    'glute': 'Fessiers',
    'fessier': 'Fessiers',
    'piriformis': 'Pyramidal (Piriforme)',

    // Jambe, Mollet & Cheville
    'gastrocnemius': 'Gastrocnémien (Mollet)',
    'soleus': 'Soléaire (Mollet)',
    'calf': 'Mollet',
    'tibialis anterior': 'Tibial antérieur',
    'tibialis posterior': 'Tibial postérieur',
    'fibularis longus': 'Long fibulaire (Péronier)',
    'fibularis brevis': 'Court fibulaire (Péronier)',
    'peroneus longus': 'Long fibulaire (Péronier)',
    'peroneus brevis': 'Court fibulaire (Péronier)',
    'achilles tendon': 'Tendon d\'Achille',
    'calcaneal tendon': 'Tendon calcanéen (Achille)',
    'plantar fascia': 'Aponévrose plantaire',
    'plantar aponeurosis': 'Aponévrose plantaire',

    // Tronc & Dos
    'rectus abdominis': 'Grand droit (Abdominaux)',
    'external oblique': 'Oblique externe (Abdominaux)',
    'abdominal external oblique': 'Oblique externe (Abdominaux)',
    'internal oblique': 'Oblique interne (Abdominaux)',
    'abdominal internal oblique': 'Oblique interne (Abdominaux)',
    'transversus abdominis': 'Transverse de l\'abdomen',
    'abdominis': 'Abdominaux',
    'abdominal': 'Abdominaux',
    'abdo': 'Abdominaux',
    'latissimus dorsi': 'Grand dorsal',
    'dorsi': 'Grand dorsal',
    'trapezius': 'Trapèzes',
    'trapeze': 'Trapèzes',
    'rhomboid major': 'Grand rhomboïde',
    'rhomboid minor': 'Petit rhomboïde',
    'levator scapulae': 'Élévateur de la scapula',
    'serratus anterior': 'Dentelé antérieur',
    'erector spinae': 'Érecteurs du rachis (Lombaires)',
    'lombaire': 'Lombaires',
    'lumbar': 'Lombaires',

    // Épaule & Bras
    'pectoralis major': 'Grand pectoral',
    'pectoralis minor': 'Petit pectoral',
    'pectoralis': 'Pectoraux',
    'pectoral': 'Pectoraux',
    'deltoid': 'Épaule (Deltoïdes)',
    'deltoide': 'Épaule (Deltoïdes)',
    'shoulder': 'Épaule (Deltoïdes)',
    'biceps brachii': 'Biceps',
    'biceps': 'Biceps',
    'brachialis': 'Brachial antérieur',
    'brachioradialis': 'Avant-bras (Brachio-radial)',
    'triceps brachii': 'Triceps',
    'triceps': 'Triceps',
    'supraspinatus': 'Sus-épineux (Coiffe des rotateurs)',
    'infraspinatus': 'Sous-épineux (Coiffe des rotateurs)',
    'subscapularis': 'Sous-scapulaire',
    'teres minor': 'Petit rond',
    'teres major': 'Grand rond',

    // Os & Articulations
    'patella': 'Rotule (Patella)',
    'rotule': 'Rotule (Patella)',
    'femur': 'Fémur',
    'tibia': 'Tibia',
    'fibula': 'Fibula (Péroné)',
    'calcaneus': 'Calcanéum (Talon)',
    'talus': 'Talus (Astragale)',
    'clavicle': 'Clavicule',
    'scapula': 'Scapula (Omoplate)',
    'humerus': 'Humérus',
    'radius': 'Radius',
    'ulna': 'Ulna (Cubitus)',
    'pelvis': 'Bassin',
    'sternum': 'Sternum',
    'rib': 'Côte',

    // Ligaments
    'anterior cruciate ligament': 'Ligament croisé antérieur (LCA)',
    'posterior cruciate ligament': 'Ligament croisé postérieur (LCP)',
    'medial collateral ligament': 'Ligament collatéral médial (LCM)',
    'lateral collateral ligament': 'Ligament collatéral latéral (LCL)',
    'patellar ligament': 'Tendon rotulien',
    'patellar tendon': 'Tendon rotulien',
  };

  String _translateAnatomyToFrench(String rawName, String side, bool isMuscle) {
    var clean = rawName
        .replaceAll('_', ' ')
        .replaceAll('Left', '')
        .replaceAll('Right', '')
        .replaceAll('left', '')
        .replaceAll('right', '')
        .replaceAll('muscle', '')
        .replaceAll('Muscle', '')
        .trim()
        .toLowerCase();

    String? matchedFrench;
    // 1. Exact match
    for (final entry in _frenchDictionary.entries) {
      if (clean == entry.key) {
        matchedFrench = entry.value;
        break;
      }
    }

    // 2. match b longest key l-ewel bach ma y-ghletch f smiyat mtchabhin
    if (matchedFrench == null) {
      final sortedEntries = _frenchDictionary.entries.toList()
        ..sort((a, b) => b.key.length.compareTo(a.key.length));

      for (final entry in sortedEntries) {
        if (clean.contains(entry.key)) {
          matchedFrench = entry.value;
          break;
        }
      }
    }

    if (matchedFrench != null) {
      if (side.isNotEmpty) {
        return '$matchedFrench · ${side == 'gauche' ? 'Gauche' : 'Droit'}';
      }
      return matchedFrench;
    }

    var fallback = rawName
        .replaceAll('_', ' ')
        .replaceAll('Left', '')
        .replaceAll('Right', '')
        .replaceAll('left', '')
        .replaceAll('right', '')
        .replaceAll('muscle', '')
        .replaceAll('Muscle', '')
        .trim();
    if (fallback.isNotEmpty) {
      fallback = fallback[0].toUpperCase() + fallback.substring(1);
    }
    if (side.isNotEmpty && !fallback.toLowerCase().contains(side)) {
      return '$fallback · ${side == 'gauche' ? 'Gauche' : 'Droit'}';
    }
    return fallback;
  }

  // controls dyal 3D scene (window.Physio3D)

  Future<void> _run(String js) =>
      _controller?.runJavaScript(js) ?? Future.value();

  Future<void> resetCamera() =>
      _run('window.Physio3D && window.Physio3D.resetCamera();');

  Future<void> reload() => _controller?.reload() ?? Future.value();

  Future<void> loadViewer({bool front = true}) =>
      _controller?.loadRequest(viewerUri(front: front)) ?? Future.value();

  Future<void> setRotate(bool rotate) =>
      _run('window.Physio3D && window.Physio3D.setRotate($rotate);');

  // toggle bin muscles w skeletal mode
  Future<void> toggleMode(bool muscles) => _run(
      'window.Physio3D && window.Physio3D.setSystems('
      '${jsonEncode(muscles ? const ['muscular', 'donor-muscle'] : const ['skeletal', 'borrowed', 'connective'])});');

  Future<void> setView(bool front) => _run(
      'window.Physio3D && window.Physio3D.setView(${jsonEncode(front ? 'front' : 'back')});');

  Future<void> clearSelection() =>
      _run('window.Physio3D && window.Physio3D.clearSelection();');

  Future<void> selectPart(String idOrName) => _run(
      'window.Physio3D && window.Physio3D.selectPart(${jsonEncode(idOrName)});');

  // 4 wheel events f center dyal canvas bach zoom + / - yban mzyan f mobile
  Future<void> zoomIn() => _zoomSteps(deltaY: -120, fallbackFactor: 1.2);

  Future<void> zoomOut() => _zoomSteps(deltaY: 120, fallbackFactor: 0.8);

  Future<void> _zoomSteps({
    required int deltaY,
    required double fallbackFactor,
  }) =>
      _run('''
    (function() {
      if (window.Physio3D && typeof window.Physio3D.zoom === 'function') {
        window.Physio3D.zoom($fallbackFactor);
      }
      var c = document.querySelector('canvas');
      if (c) {
        var r = c.getBoundingClientRect();
        var cx = r.left + r.width / 2;
        var cy = r.top + r.height / 2;
        for (var i = 0; i < 4; i++) {
          c.dispatchEvent(new WheelEvent('wheel', {
            deltaY: $deltaY,
            deltaMode: 0,
            clientX: cx,
            clientY: cy,
            bubbles: true,
            cancelable: true
          }));
        }
      }
    })();
  ''');

  Future<void> setColor(String hex) =>
      _run('window.Physio3D && window.Physio3D.setColor && window.Physio3D.setColor(${jsonEncode(hex)});');

  void dispose() {}
}

// state dyal view 3D (Muscles/Os, Face/Dos, color)
class Modele3dController extends StateNotifier<Modele3dState> {
  Modele3dController() : super(const Modele3dState());

  void update({bool? muscles, bool? face, String? couleurHex}) {
    state = state.copyWith(
      muscles: muscles,
      face: face,
      couleurHex: couleurHex,
    );
  }

  void reset() => state = const Modele3dState();
}

final modele3dStateProvider =
    StateNotifierProvider<Modele3dController, Modele3dState>(
        (ref) => Modele3dController());

class Modele3dState {
  final bool muscles; // false => bones
  final bool face; // false => back
  final String couleurHex;

  const Modele3dState({
    this.muscles = true,
    this.face = true,
    this.couleurHex = '#8FB4E3',
  });

  Modele3dState copyWith({bool? muscles, bool? face, String? couleurHex}) =>
      Modele3dState(
        muscles: muscles ?? this.muscles,
        face: face ?? this.face,
        couleurHex: couleurHex ?? this.couleurHex,
      );
}
