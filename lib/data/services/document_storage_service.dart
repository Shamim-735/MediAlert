import 'dart:io';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:uuid/uuid.dart';
import 'encryption_service.dart';

class StoredDocumentResult {
  final String encryptedPath;
  final String fileType; // 'pdf', 'jpg', 'png'
  final String displayName;

  const StoredDocumentResult({
    required this.encryptedPath,
    required this.fileType,
    required this.displayName,
  });
}

/// Captures or picks PDF/JPG/PNG medical documents, encrypts them with AES-256,
/// and stores them strictly inside the app's private sandbox directory on mobile
/// (or in-memory encrypted vault on Flutter Web preview).
class DocumentStorageService {
  final EncryptionService _encryption;
  final ImagePicker _imagePicker = ImagePicker();
  final Map<String, Uint8List> _webMemoryVault = {};
  static const _uuid = Uuid();

  DocumentStorageService(this._encryption);

  Future<Directory> _privateVaultDir() async {
    final appDir = await getApplicationDocumentsDirectory();
    final vault = Directory(p.join(appDir.path, 'medialert_encrypted_docs'));
    if (!await vault.exists()) {
      await vault.create(recursive: true);
    }
    return vault;
  }

  Future<StoredDocumentResult?> captureWithCamera() async {
    if (kIsWeb) {
      // On desktop/mobile web browsers, fall back cleanly to file picker
      return pickMedicalDocument();
    }
    final status = await Permission.camera.request();
    if (!status.isGranted) {
      throw Exception('Camera permission is required to scan documents.');
    }

    final photo = await _imagePicker.pickImage(
      source: ImageSource.camera,
      imageQuality: 88,
    );
    if (photo == null) return null;

    final bytes = await photo.readAsBytes();
    return _encryptAndSave(bytes, 'jpg', photo.name);
  }

  Future<StoredDocumentResult?> pickMedicalDocument() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) return null;

    final file = result.files.first;
    Uint8List? bytes = file.bytes;
    if (bytes == null && !kIsWeb && file.path != null) {
      bytes = await File(file.path!).readAsBytes();
    }
    if (bytes == null) return null;

    final ext = (file.extension ?? 'pdf').toLowerCase();
    final normalizedExt = ext == 'jpeg' ? 'jpg' : ext;
    return _encryptAndSave(bytes, normalizedExt, file.name);
  }

  Future<StoredDocumentResult> _encryptAndSave(
    Uint8List plainBytes,
    String fileType,
    String originalName,
  ) async {
    final fileName = '${_uuid.v4()}.$fileType.enc';
    if (kIsWeb) {
      final virtualPath = 'web_doc://$fileName';
      _webMemoryVault[virtualPath] = plainBytes;
      return StoredDocumentResult(
        encryptedPath: virtualPath,
        fileType: fileType,
        displayName: originalName,
      );
    }

    final vault = await _privateVaultDir();
    final encryptedBytes = await _encryption.encryptBytes(plainBytes);
    final filePath = p.join(vault.path, fileName);
    await File(filePath).writeAsBytes(encryptedBytes, flush: true);

    return StoredDocumentResult(
      encryptedPath: filePath,
      fileType: fileType,
      displayName: originalName,
    );
  }

  /// Decrypts an encrypted medical document into memory for safe in-app preview.
  Future<Uint8List> readDecryptedBytes(String encryptedPath) async {
    if (kIsWeb && encryptedPath.startsWith('web_doc://')) {
      final data = _webMemoryVault[encryptedPath];
      if (data == null) {
        throw Exception('Document not found in web preview session.');
      }
      return data;
    }
    final file = File(encryptedPath);
    if (!await file.exists()) {
      throw Exception('Encrypted document not found on device.');
    }
    final cipher = await file.readAsBytes();
    return _encryption.decryptBytes(cipher);
  }

  /// Temporarily decrypts a document into cache to open with system PDF/image viewer.
  Future<void> openDecryptedExternally(
    String encryptedPath,
    String fileType,
    String title,
  ) async {
    if (kIsWeb) {
      throw Exception('External file opening is available on Android and iOS.');
    }
    final bytes = await readDecryptedBytes(encryptedPath);
    final tempDir = await getTemporaryDirectory();
    final safeName = title.replaceAll(RegExp(r'[^a-zA-Z0-9_\-]'), '_');
    final tempFile = File(p.join(tempDir.path, '${safeName}_preview.$fileType'));
    await tempFile.writeAsBytes(bytes, flush: true);
    await OpenFilex.open(tempFile.path);
  }

  Future<void> deleteEncryptedFile(String? encryptedPath) async {
    if (encryptedPath == null || encryptedPath.isEmpty) return;
    if (kIsWeb) {
      _webMemoryVault.remove(encryptedPath);
      return;
    }
    final file = File(encryptedPath);
    if (await file.exists()) {
      await file.delete();
    }
  }
}
