import 'package:file_saver/file_saver.dart';
import 'package:flutter/foundation.dart';

class ArquivoService {
  Future<String?> salvarPdf({
    required Uint8List bytes,
    required String nomeArquivoSemExtensao,
  }) async {
    if (kIsWeb) {
      return FileSaver.instance.saveFile(
        name: nomeArquivoSemExtensao,
        bytes: bytes,
        fileExtension: 'pdf',
        mimeType: MimeType.pdf,
      );
    }

    return FileSaver.instance.saveAs(
      name: nomeArquivoSemExtensao,
      bytes: bytes,
      fileExtension: 'pdf',
      mimeType: MimeType.pdf,
    );
  }
}
