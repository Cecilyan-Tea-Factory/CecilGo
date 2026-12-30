import 'dart:typed_data';

import 'profile_image_picker_stub.dart'
    if (dart.library.html) 'profile_image_picker_web.dart' as impl;

/// Opens a device file/photo picker (supported on Web) and returns image bytes.
Future<Uint8List?> pickProfileImageBytes() => impl.pickProfileImageBytes();
