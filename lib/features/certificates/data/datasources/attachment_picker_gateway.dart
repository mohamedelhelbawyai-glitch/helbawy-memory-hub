import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../domain/entities/attach_outcome.dart';

/// A copy the system picker made of what the owner chose.
final class PickedFile {
  const PickedFile({required this.path, required this.name});

  final String path;
  final String name;
}

/// The owner or the device does not allow the chosen source.
final class PickerPermissionDenied implements Exception {
  const PickerPermissionDenied();
}

abstract interface class AttachmentPickerGateway {
  /// Completes with null when nothing was chosen.
  Future<PickedFile?> pick(AttachSource source);
}

final class DeviceAttachmentPicker implements AttachmentPickerGateway {
  DeviceAttachmentPicker([ImagePicker? images])
    : _images = images ?? ImagePicker();

  static const _extensions = ['pdf', 'jpg', 'jpeg', 'png'];
  static const _deniedCodes = {
    'camera_access_denied',
    'camera_access_restricted',
  };

  final ImagePicker _images;

  @override
  Future<PickedFile?> pick(AttachSource source) => switch (source) {
    AttachSource.files => _pickDocument(),
    AttachSource.gallery => _pickImage(ImageSource.gallery),
    AttachSource.camera => _pickImage(ImageSource.camera),
  };

  Future<PickedFile?> _pickDocument() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: _extensions,
    );
    if (file == null) return null;
    return PickedFile(path: file.path!, name: file.name);
  }

  /// No resize or quality options, so the original bytes are kept.
  Future<PickedFile?> _pickImage(ImageSource source) async {
    try {
      final image = await _images.pickImage(
        source: source,
        requestFullMetadata: false,
      );
      return image == null
          ? null
          : PickedFile(path: image.path, name: image.name);
    } on PlatformException catch (error) {
      if (_deniedCodes.contains(error.code)) {
        throw const PickerPermissionDenied();
      }
      rethrow;
    }
  }
}
