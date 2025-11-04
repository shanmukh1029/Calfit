import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

final photoServiceProvider = Provider<PhotoService>((ref) => PhotoService());

class PhotoService {
  final ImagePicker _picker = ImagePicker();

  Future<String?> pickAndCompress() async {
    final image = await _picker.pickImage(source: ImageSource.camera, imageQuality: 100);
    if (image == null) return null;
    final bytes = await image.readAsBytes();
    final tmp = await getTemporaryDirectory();
    final outPath = p.join(tmp.path, 'calfit-${DateTime.now().millisecondsSinceEpoch}.jpg');

    final result = await FlutterImageCompress.compressWithList(
      bytes,
      minWidth: 1280,
      minHeight: 1280,
      quality: 70,
      format: CompressFormat.jpeg,
    );

    final docs = await getApplicationDocumentsDirectory();
    final photosDir = Directory(p.join(docs.path, 'photos'));
    if (!await photosDir.exists()) await photosDir.create(recursive: true);
    final finalPath = p.join(photosDir.path, p.basename(outPath));
    final file = File(finalPath);
    await file.writeAsBytes(result, flush: true);
    return finalPath;
  }
}
