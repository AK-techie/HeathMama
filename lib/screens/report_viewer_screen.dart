import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:pdfrx/pdfrx.dart';

class ReportViewerScreen extends StatelessWidget {
  final String fileName;
  final String fileData;

  const ReportViewerScreen({
    super.key,
    required this.fileName,
    required this.fileData,
  });

  @override
  Widget build(BuildContext context) {
    Widget viewer;

    try {
      final bytes = base64Decode(fileData);

      if (fileName.toLowerCase().endsWith('.pdf')) {
        viewer = PdfViewer.data(
          bytes,
          sourceName: fileName,
        );
      } else {
        viewer = Center(
          child: InteractiveViewer(
            child: Image.memory(
              bytes,
              errorBuilder: (context, error, stackTrace) {
                return const Text('Unable to display image');
              },
            ),
          ),
        );
      }
    } catch (e) {
      viewer = const Center(
        child: Text('Unable to open report'),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(fileName),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),

      body: viewer,
    );
  }
}