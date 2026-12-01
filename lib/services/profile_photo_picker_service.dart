import 'package:flutter/services.dart';

class ProfilePhotoPickerService {
  const ProfilePhotoPickerService();

  static const MethodChannel _channel = MethodChannel(
    'com.arafat.mygp/photo_picker',
  );

  Future<Uint8List?> pickProfilePhoto() async {
    try {
      final bytes = await _channel.invokeMethod<Uint8List>('pickProfilePhoto');
      if (bytes == null || bytes.isEmpty) return null;
      return bytes;
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }
}
