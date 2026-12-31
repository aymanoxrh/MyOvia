// controller bash n-siftou commands l 3D viewer mn ay platform
class Physio3DViewerController {
  void Function(bool front)? _setView;
  void Function(bool rotate)? _setRotate;
  void Function(bool muscles)? _setSystems;
  void Function()? _resetCamera;
  void Function()? _clearSelection;
  void Function(String partName)? _selectPart;
  void Function()? _reload;
  void Function()? _zoomIn;
  void Function()? _zoomOut;
  void Function(String hex)? _setColor;

  void setView(bool front) => _setView?.call(front); // true=Face, false=Dos
  void setRotate(bool rotate) => _setRotate?.call(rotate);
  void setSystems(bool muscles) => _setSystems?.call(muscles); // true=Muscles, false=Os
  void resetCamera() => _resetCamera?.call();
  void clearSelection() => _clearSelection?.call();
  void selectPart(String partName) => _selectPart?.call(partName);
  void reload() => _reload?.call();
  void zoomIn() => _zoomIn?.call();
  void zoomOut() => _zoomOut?.call();
  void setColor(String hex) => _setColor?.call(hex);

  // link callbacks dyal web wla mobile implementation
  void attach({
    void Function(bool front)? setView,
    void Function(bool rotate)? setRotate,
    void Function(bool muscles)? setSystems,
    void Function()? resetCamera,
    void Function()? clearSelection,
    void Function(String partName)? selectPart,
    void Function()? reload,
    void Function()? zoomIn,
    void Function()? zoomOut,
    void Function(String hex)? setColor,
  }) {
    _setView = setView;
    _setRotate = setRotate;
    _setSystems = setSystems;
    _resetCamera = resetCamera;
    _clearSelection = clearSelection;
    _selectPart = selectPart;
    _reload = reload;
    _zoomIn = zoomIn;
    _zoomOut = zoomOut;
    _setColor = setColor;
  }
}
