import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
// import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;

class UploadResumeScreen extends StatefulWidget {
  const UploadResumeScreen({super.key});

  @override
  _UploadResumeScreenState createState() => _UploadResumeScreenState();
}

class _UploadResumeScreenState extends State<UploadResumeScreen> {
  File? _selectedFile;
  bool _isLoading = false;
  String _responseMessage = "";

  // File picker function
  Future<void> _pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx'],
    );

    if (result != null) {
      setState(() {
        _selectedFile = File(result.files.single.path!);
      });
    }
  }

  // Upload function
  Future<void> _uploadFile() async {
    if (_selectedFile == null) return;

    setState(() {
      _isLoading = true;
      _responseMessage = "";
    });

    var uri = Uri.parse(
      "http://127.0.0.1:4321/upload-resume",
    ); // Change to your API URL
    var request = http.MultipartRequest("POST", uri);
    request.files.add(
      await http.MultipartFile.fromPath("file", _selectedFile!.path),
    );

    var response = await request.send();
    var respStr = await response.stream.bytesToString();

    setState(() {
      _isLoading = false;
      _responseMessage =
          response.statusCode == 200
              ? "Uploaded Successfully ✅\n$respStr"
              : "Failed ❌\n$respStr";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Upload Resume")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _selectedFile == null
                ? Text("No file selected", style: TextStyle(fontSize: 16))
                : Text("Selected: ${_selectedFile!.path.split('/').last}"),
            SizedBox(height: 20),
            ElevatedButton.icon(
              icon: Icon(Icons.attach_file),
              label: Text("Pick Resume"),
              onPressed: _pickFile,
            ),
            SizedBox(height: 20),
            ElevatedButton.icon(
              icon: Icon(Icons.upload_file),
              label: _isLoading ? Text("Uploading...") : Text("Upload"),
              onPressed: _isLoading ? null : _uploadFile,
            ),
            SizedBox(height: 20),
            if (_responseMessage.isNotEmpty)
              Text(
                _responseMessage,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color:
                      _responseMessage.contains("✅")
                          ? Colors.green
                          : Colors.red,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
