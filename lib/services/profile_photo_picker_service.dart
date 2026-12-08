import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfilePhotoPickerService {
  const ProfilePhotoPickerService();

  static const MethodChannel _channel = MethodChannel(
    'com.arafat.mygp/photo_picker',
  );

  static String _prefsKey(String phone) {
    final safe = phone.replaceAll(RegExp(r'[^0-9a-zA-Z_-]'), '');
    return 'mygp_local_avatar_${safe.isEmpty ? 'default' : safe}';
  }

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

  Future<void> saveLocalProfilePhoto(String phoneNumber, Uint8List bytes) async {
    try {
      await _channel.invokeMethod<bool>('saveLocalProfilePhoto', {
        'phone': phoneNumber,
        'bytes': bytes,
      });
    } catch (_) {}
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsKey(phoneNumber), base64Encode(bytes));
    } catch (_) {}
  }

  Future<Uint8List?> loadLocalProfilePhoto(String phoneNumber) async {
    try {
      final bytes = await _channel.invokeMethod<Uint8List>(
        'loadLocalProfilePhoto',
        {'phone': phoneNumber},
      );
      if (bytes != null && bytes.isNotEmpty) return bytes;
    } catch (_) {}
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = prefs.getString(_prefsKey(phoneNumber));
      if (encoded != null && encoded.isNotEmpty) {
        return base64Decode(encoded);
      }
    } catch (_) {}
    return null;
  }

  Future<void> clearLocalProfilePhoto(String phoneNumber) async {
    try {
      await _channel.invokeMethod<bool>('clearLocalProfilePhoto', {
        'phone': phoneNumber,
      });
    } catch (_) {}
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_prefsKey(phoneNumber));
    } catch (_) {}
  }
}
