import 'package:flutter/services.dart' show PlatformException;
import 'package:image_picker/image_picker.dart';

/// A photo taken with the phone's camera, held in memory until it is
/// queued.
class Photo {
  const Photo({required this.bytes, this.mime = 'image/jpeg'});

  final List<int> bytes;
  final String mime;
}

/// What asking for a photo gave.
sealed class PhotoResult {
  const PhotoResult();
}

class PhotoTaken extends PhotoResult {
  const PhotoTaken(this.photo);

  final Photo photo;
}

/// The rep closed the camera without a photo.
class PhotoCancelled extends PhotoResult {
  const PhotoCancelled();
}

/// The rep refused the camera; it can be allowed in Settings.
class PhotoDenied extends PhotoResult {
  const PhotoDenied();
}

/// Takes photos just in time (proof of delivery).
abstract class PhotoCapture {
  Future<PhotoResult> take();
}

/// The phone's own camera through image_picker. Photos are scaled down to
/// at most 1280 px and JPEG quality 70 (a few hundred KB), small enough
/// for the sync queue.
class ImagePickerPhotoCapture implements PhotoCapture {
  ImagePickerPhotoCapture([ImagePicker? picker])
    : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<PhotoResult> take() async {
    try {
      final file = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1280,
        maxHeight: 1280,
        imageQuality: 70,
      );
      if (file == null) return const PhotoCancelled();
      return PhotoTaken(
        Photo(
          bytes: await file.readAsBytes(),
          mime: file.mimeType ?? 'image/jpeg',
        ),
      );
    } on PlatformException catch (e) {
      if (e.code == 'camera_access_denied') return const PhotoDenied();
      rethrow;
    }
  }
}
