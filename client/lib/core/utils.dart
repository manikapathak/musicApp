import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

class PickedFileData {
  const PickedFileData({
    required this.name,
    this.path,
    this.bytes,
  });

  final String name;
  final String? path;
  final Uint8List? bytes;
}

String rgbToHex(Color color) {
  int channelToHex(double value) {
    return (value * 255.0).round().clamp(0, 255);
  }

  return '${channelToHex(color.r).toRadixString(16).padLeft(2, '0')}'
      '${channelToHex(color.g).toRadixString(16).padLeft(2, '0')}'
      '${channelToHex(color.b).toRadixString(16).padLeft(2, '0')}';
}

Color hexToColor(String hex) {
  final normalized = hex.replaceFirst('#', '');
  return Color(int.parse(normalized, radix: 16) + 0xFF000000);
}

void showSnackBar(BuildContext context, String content) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(content)));
}

Future<PickedFileData?> pickImage() async {
  return _pickFile(FileType.image);
}

Future<PickedFileData?> pickAudio() async {
  return _pickFile(FileType.audio);
}

Future<PickedFileData?> _pickFile(FileType type) async {
  try {
    final filePickerRes = await FilePicker.platform.pickFiles(
      type: type,
      withData: true,
    );

    if (filePickerRes == null || filePickerRes.files.isEmpty) {
      return null;
    }
    final file = filePickerRes.files.first;

    return PickedFileData(
      name: file.name,
      path: file.path,
      bytes: file.bytes,
    );
  } catch (_) {
    return null;
  }
}
