// Stub file for dart:html when building for non-web platforms
// This file provides empty implementations for web-only APIs

/// Stub for html.Blob
class Blob {
  Blob(List<dynamic> data, {String? mimeType, String? ending});
}

/// Stub for html.HttpRequest
class HttpRequest {
  void open(String method, String url,
      {bool? async, String? user, String? password}) {}
  void send([dynamic data]) {}
  int get status => 0;
  String? get responseText => null;
  String? get statusText => null;
  Stream<dynamic> get onLoad => const Stream.empty();
  Stream<dynamic> get onError => const Stream.empty();
}

/// Stub for html.FormData
class FormData {
  void appendBlob(String name, Blob blob, String filename) {}
}

/// Stub for html.ImageElement
class ImageElement {
  ImageElement();
  String? src;
  int width = 0;
  int height = 0;
  Stream<dynamic> get onLoad => const Stream.empty();
  Stream<dynamic> get onError => const Stream.empty();
}

/// Stub for html.CanvasElement
class CanvasElement {
  CanvasElement({int? width, int? height});
  int? width;
  int? height;
  dynamic getContext(String contextType) => null;
  CanvasRenderingContext2D get context2D => CanvasRenderingContext2D();
  String toDataUrl([String? type, double? quality]) => '';
  Future<Blob> toBlob([String? type, double? quality]) =>
      Future.value(Blob([]));
}

/// Stub for html.CanvasRenderingContext2D
class CanvasRenderingContext2D {
  void fillRect(num x, num y, num width, num height) {}
  void clearRect(num x, num y, num width, num height) {}
  void drawImage(dynamic image, num dx, num dy,
      [num? dw, num? dh, num? sx, num? sy, num? sw, num? sh]) {}
  void fillText(String text, num x, num y, [num? maxWidth]) {}
  void strokeText(String text, num x, num y, [num? maxWidth]) {}
  set fillStyle(dynamic value) {}
  set strokeStyle(dynamic value) {}
  set font(String value) {}
  set textAlign(String value) {}
  set textBaseline(String value) {}
  void beginPath() {}
  void moveTo(num x, num y) {}
  void lineTo(num x, num y) {}
  void arc(num x, num y, num radius, num startAngle, num endAngle,
      [bool? anticlockwise]) {}
  void fill() {}
  void stroke() {}
  void closePath() {}
  void save() {}
  void restore() {}
  void translate(num x, num y) {}
  void rotate(num angle) {}
  void scale(num x, num y) {}
  void setLineDash(List<num> dash) {}
  void quadraticCurveTo(num cpx, num cpy, num x, num y) {}
  TextMetrics? measureText(String text) => null;
  dynamic createLinearGradient(num x0, num y0, num x1, num y1) => null;
  CanvasElement get canvas => CanvasElement();
  void drawImageScaled(dynamic image, num dx, num dy, num dw, num dh) {}
  void strokeRect(num x, num y, num width, num height) {}
  void setTransform(num a, num b, num c, num d, num e, num f) {}
  set lineWidth(num value) {}
  set direction(String value) {}
}

/// Stub for html.TextMetrics
class TextMetrics {
  double get width => 0.0;
}

/// Stub for html.AnchorElement
class AnchorElement {
  AnchorElement({String? href});
  String? href;
  void setAttribute(String name, String value) {}
  void click() {}
  set download(String value) {}
}

/// Stub for html.Url
class Url {
  static String createObjectUrlFromBlob(Blob blob) => '';
  static String createObjectUrl(dynamic blob) => '';
  static void revokeObjectUrl(String url) {}
}

/// Stub for html.window
class Window {
  Console get console => Console();
}

/// Stub for html.Console
class Console {
  void log(dynamic message) {}
  void error(dynamic message) {}
  void warn(dynamic message) {}
}

/// Stub for html.window (as a getter)
Window get window => Window();
