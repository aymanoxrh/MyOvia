// conditional export: iframe f Web, WebView f Android/iOS, stub f ba9i
library;

export 'physio_3d_viewer_controller.dart';
export 'physio_3d_viewer_stub.dart'
    if (dart.library.html) 'physio_3d_viewer_web.dart'
    if (dart.library.io) 'physio_3d_viewer_mobile.dart';
