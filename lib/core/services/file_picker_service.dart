import 'dart:io';

import 'package:file_picker/file_picker.dart';

class FilePickerService {
  Future<File?> pickPdf() async {
    // file_picker 13: static API. On Android the picked document is copied into
    // the app cache by default, so `path` is a local file path.
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    final path = file?.path;
    if (path == null) return null;
    return File(path);
  }
}
