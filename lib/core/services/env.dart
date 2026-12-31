import 'package:flutter_dotenv/flutter_dotenv.dart';

// helper bach njibo keys mn .env (wla --dart-define ila .env makaynch)
class Env {
  Env._();

  static bool _loaded = false;

  static Future<void> load() async {
    if (_loaded) return;
    try {
      await dotenv.load(fileName: '.env', isOptional: true);
    } catch (_) {
      // safe fallback: dart-define mazal khdam
    }
    _loaded = true;
  }

  static String _fromFile(String key) {
    final v = dotenv.maybeGet(key);
    return (v == null || v.isEmpty) ? '' : v;
  }

  static String get aiApiKey {
    final v = _fromFile('MYOVIA_AI_KEY');
    if (v.isNotEmpty) return v;
    const d = String.fromEnvironment('MYOVIA_AI_KEY');
    return d;
  }

  static String get physio3dUrl {
    final v = _fromFile('PHYSIO3D_URL');
    if (v.isNotEmpty) return v;
    const d = String.fromEnvironment('PHYSIO3D_URL');
    return d.isNotEmpty ? d : 'https://physio-3d.vercel.app/';
  }

  static bool get aiConfigured => aiApiKey.isNotEmpty;
}
