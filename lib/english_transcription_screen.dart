import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;

// Import record package only for mobile
import 'package:record/record.dart';

class EnglishTranscriptionScreen extends StatefulWidget {
  const EnglishTranscriptionScreen({super.key});

  @override
  State<EnglishTranscriptionScreen> createState() =>
      _EnglishTranscriptionScreenState();
}

class _EnglishTranscriptionScreenState
    extends State<EnglishTranscriptionScreen> {
  late final AudioRecorder _recorder;
  bool _isRecording = false;
  bool _isLoading = false;
  String? _filePath;
  Uint8List? _webAudioBytes;
  String? _transcript;

  @override
  void initState() {
    super.initState();
    if (!kIsWeb) {
      _recorder = AudioRecorder();
    }
  }

  // 🎙 Start or stop recording - Web version
  Future<void> _toggleRecording() async {
    try {
      if (_isRecording) {
        // Stop recording
        if (kIsWeb) {
          _stopWebRecording();
        } else {
          final path = await _recorder.stop();
          setState(() {
            _isRecording = false;
            _filePath = path;
          });
          debugPrint('✅ Recording stopped: $path');
        }
      } else {
        // Start recording
        if (kIsWeb) {
          await _startWebRecording();
        } else {
          bool hasPermission = await _recorder.hasPermission();
          if (!hasPermission) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("🎙 Microphone permission not granted"),
                backgroundColor: Colors.red,
              ),
            );
            return;
          }

          Directory tempDir = await Directory.systemTemp.createTemp();
          final filePath =
              '${tempDir.path}/recorded_english_${DateTime.now().millisecondsSinceEpoch}.wav';

          await _recorder.start(
            RecordConfig(
              encoder: AudioEncoder.wav,
              bitRate: 16000,
              sampleRate: 16000,
            ),
            path: filePath,
          );

          setState(() => _isRecording = true);
          debugPrint("🎤 English recording started...");
        }
      }
    } catch (e) {
      debugPrint("⚠️ Recording error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Recording error: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Web recording implementation
  Future<void> _startWebRecording() async {
    try {
      setState(() => _isRecording = true);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("🎤 Web recording started - Please speak now"),
          backgroundColor: Colors.green,
        ),
      );

      debugPrint("🎤 Web recording started...");
    } catch (e) {
      setState(() => _isRecording = false);
      throw Exception("Web recording not supported: $e");
    }
  }

  void _stopWebRecording() {
    setState(() => _isRecording = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          "For web, please use 'Pick Audio File' to upload an existing audio file",
        ),
        backgroundColor: Colors.orange,
        duration: Duration(seconds: 5),
      ),
    );

    debugPrint("✅ Web recording stopped");
  }

  // 📂 Pick an existing audio file
  Future<void> _pickAudioFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.audio,
        allowMultiple: false,
      );

      if (result == null || result.files.isEmpty) return;

      if (kIsWeb) {
        _webAudioBytes = result.files.single.bytes;
        setState(() {
          _filePath = null;
          _transcript = null;
          _isRecording = false;
        });
        debugPrint("📁 Web file selected: ${result.files.single.name}");

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("✅ File selected: ${result.files.single.name}"),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        _filePath = result.files.single.path;
        setState(() {
          _webAudioBytes = null;
          _transcript = null;
          _isRecording = false;
        });
        debugPrint("📁 File selected: $_filePath");

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("✅ File selected successfully"),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      debugPrint("⚠️ File picker error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("File picker error: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // ☁️ Upload & transcribe to English endpoint
  Future<void> _uploadAudio() async {
    if (_filePath == null && _webAudioBytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("⚠️ Please record or pick a file first"),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _transcript = null;
    });

    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse(
          'http://127.0.0.1:4321/transcribe_english',
        ), // English endpoint
      );

      // Add audio file to request
      if (kIsWeb && _webAudioBytes != null) {
        request.files.add(
          http.MultipartFile.fromBytes(
            'audio',
            _webAudioBytes!,
            filename:
                'recorded_english_${DateTime.now().millisecondsSinceEpoch}.wav',
          ),
        );
        debugPrint("📤 Uploading web audio bytes to English endpoint...");
      } else if (_filePath != null && await File(_filePath!).exists()) {
        request.files.add(
          await http.MultipartFile.fromPath('audio', _filePath!),
        );
        debugPrint("📤 Uploading file to English endpoint: $_filePath");
      } else {
        throw Exception("No valid audio file found");
      }

      // Send request
      var response = await request.send();
      var responseData = await http.Response.fromStream(response);

      if (response.statusCode == 200) {
        var data = jsonDecode(responseData.body);
        setState(
          () => _transcript = data['transcript'] ?? "No transcript received",
        );
        debugPrint("✅ English transcription successful");

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("✅ English transcription completed successfully"),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        setState(
          () =>
              _transcript =
                  "❌ Server Error: ${response.statusCode} - ${responseData.body}",
        );
        debugPrint("❌ Server error: ${response.statusCode}");

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Server error: ${response.statusCode}"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      setState(() => _transcript = "⚠️ Connection Error: $e");
      debugPrint("⚠️ Upload error: $e");

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Upload error: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }

    setState(() => _isLoading = false);
  }

  @override
  void dispose() {
    if (!kIsWeb) {
      _recorder.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("English Speech Transcription"),
        backgroundColor: Colors.blueAccent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // File picker button
            ElevatedButton.icon(
              onPressed: _pickAudioFile,
              icon: const Icon(Icons.audiotrack),
              label: const Text("Pick Audio File"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                minimumSize: const Size(double.infinity, 50),
              ),
            ),
            const SizedBox(height: 15),

            // Recording button with web warning
            ElevatedButton.icon(
              onPressed: _toggleRecording,
              icon: Icon(
                _isRecording ? Icons.stop : Icons.mic,
                color: Colors.white,
              ),
              label: Text(kIsWeb ? "Record Voice (Web)" : "Record Voice"),
              style: ElevatedButton.styleFrom(
                backgroundColor: _isRecording ? Colors.red : Colors.blueAccent,
                minimumSize: const Size(double.infinity, 50),
              ),
            ),

            // Web recording info
            if (kIsWeb)
              const Padding(
                padding: EdgeInsets.only(top: 10),
                child: Text(
                  "ℹ️ For web, please use 'Pick Audio File' for best results",
                  style: TextStyle(color: Colors.orange, fontSize: 12),
                  textAlign: TextAlign.center,
                ),
              ),

            // File status indicator
            if (_filePath != null || _webAudioBytes != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  kIsWeb
                      ? "📁 Web audio file ready for upload"
                      : "📁 File ready: ${_filePath?.split('/').last}",
                  style: const TextStyle(color: Colors.green, fontSize: 14),
                  textAlign: TextAlign.center,
                ),
              ),

            const SizedBox(height: 20),

            // Upload button
            ElevatedButton.icon(
              onPressed: _isLoading ? null : _uploadAudio,
              icon:
                  _isLoading
                      ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                      : const Icon(Icons.cloud_upload),
              label: Text(
                _isLoading ? "Transcribing..." : "Upload & Transcribe",
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
                minimumSize: const Size(double.infinity, 50),
                disabledBackgroundColor: Colors.blueAccent.withOpacity(0.5),
              ),
            ),
            const SizedBox(height: 30),

            // Transcript display
            if (_transcript != null)
              Card(
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "English Transcription:",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.blueAccent,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _transcript!,
                        textAlign: TextAlign.left,
                        style: const TextStyle(
                          fontSize: 18,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // Loading indicator
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.only(top: 20),
                child: Column(
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 10),
                    Text(
                      "Processing audio...",
                      style: TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
