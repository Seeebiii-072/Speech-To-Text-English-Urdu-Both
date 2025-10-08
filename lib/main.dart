// import 'package:flutter/material.dart';
// import 'package:piano_app/audio.dart';
// import 'package:piano_app/english_transcription_screen.dart';
// // import 'package:piano_app/piano.dart';
// // import 'package:piano_app/upload.dart'; // Make sure this contains UrduTranscriptionScreen

// void main() {
//   runApp(const MyApp());
// }

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'Speech Transcription App',
//       theme: ThemeData(
//         colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
//         useMaterial3: true,
//         scaffoldBackgroundColor: Colors.black, // 🌙 Dark background
//         textTheme: const TextTheme(
//           bodyMedium: TextStyle(color: Colors.white), // Default text white
//         ),
//       ),
//       debugShowCheckedModeBanner: false,
//       home: const MainMenu(),
//     );
//   }
// }

// class MainMenu extends StatelessWidget {
//   const MainMenu({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         backgroundColor: Colors.blue.shade500,
//         title: Row(
//           mainAxisAlignment: MainAxisAlignment.start,
//           children: [
//             Image.asset(
//               'assets/images/abc.png', // 👈 Your logo path
//               height: 70, // Adjust logo size
//             ),
//             const SizedBox(width: 10), // Space between logo and text
//             const Text(
//               'Smart ECHOC APP',
//               style: TextStyle(
//                 color: Colors.white,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//           ],
//         ),
//       ),

//       body: Center(
//         child: SingleChildScrollView(
//           padding: const EdgeInsets.all(20.0),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Image.asset(
//                 'assets/images/logo.png',
//                 width: double.infinity, // 👈 Full screen width
//                 height: 450, // 👈 You can adjust this height as needed
//                 fit: BoxFit.cover, // 👈 Makes image cover full width neatly
//               ),
//               // const SizedBox(height: 40),
//               const SizedBox(height: 20),
//               ElevatedButton.icon(
//                 icon: const Icon(Icons.mic, color: Colors.white),
//                 label: const Text(
//                   'Urdu Speech Transcription',
//                   style: TextStyle(color: Colors.white),
//                 ),
//                 style: ElevatedButton.styleFrom(
//                   minimumSize: const Size(double.infinity, 50),
//                   backgroundColor: Colors.blue.shade700,
//                 ),
//                 onPressed: () {
//                   Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                       builder: (context) => const UrduTranscriptionScreen(),
//                     ),
//                   );
//                 },
//               ),
//               const SizedBox(height: 20),
//               ElevatedButton.icon(
//                 icon: const Icon(Icons.mic, color: Colors.white),
//                 label: const Text(
//                   'English Speech Translation',
//                   style: TextStyle(color: Colors.white),
//                 ),
//                 style: ElevatedButton.styleFrom(
//                   minimumSize: const Size(double.infinity, 50),
//                   backgroundColor: Colors.blue.shade700,
//                 ),
//                 onPressed: () {
//                   Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                       builder: (context) => const EnglishTranscriptionScreen(),
//                     ),
//                   );
//                 },
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:piano_app/audio.dart';
import 'package:piano_app/english_transcription_screen.dart';
import 'package:video_player/video_player.dart'; // ✅ Add this

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Speech Transcription App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
        textTheme: const TextTheme(bodyMedium: TextStyle(color: Colors.black)),
      ),
      debugShowCheckedModeBanner: false,
      home: const MainMenu(),
    );
  }
}

class MainMenu extends StatefulWidget {
  const MainMenu({super.key});

  @override
  State<MainMenu> createState() => _MainMenuState();
}

class _MainMenuState extends State<MainMenu> {
  late VideoPlayerController _videoController;

  @override
  void initState() {
    super.initState();

    // Video controller
    _videoController = VideoPlayerController.asset('assets/videos/sample.mp4')
      ..initialize().then((_) {
        setState(() {}); // update UI
        _videoController.setLooping(true); // Loop video
        // Windows/Desktop: sound on, Web: mute for autoplay
        _videoController.setVolume(kIsWeb ? 0.0 : 1.0);
        _videoController.play();
      });
  }

  @override
  void dispose() {
    _videoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue.shade500,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Image.asset('assets/images/abc.png', height: 70),
            const SizedBox(width: 10),
            const Text(
              'Smart ECHOC APP',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        elevation: 0, // remove shadow line below the AppBar
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: double.infinity,
                height: 470,
                child: Image.asset(
                  'assets/images/logo.png',
                  fit: BoxFit.cover, // fills horizontally & vertically
                ),
              ),
              // 🔹 Video replacing Image.asset
              // _videoController.value.isInitialized
              //     ? SizedBox(
              //       width: double.infinity,
              //       height: 450,
              //       child: VideoPlayer(_videoController),
              //     )
              //     : const SizedBox(
              //       width: double.infinity,
              //       height: 450,
              //       child: Center(child: CircularProgressIndicator()),
              //     ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                icon: const Icon(Icons.mic, color: Colors.white),
                label: const Text(
                  'Urdu Speech Transcription',
                  style: TextStyle(color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  backgroundColor: Colors.blue.shade700,
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const UrduTranscriptionScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                icon: const Icon(Icons.mic, color: Colors.white),
                label: const Text(
                  'English Speech Translation',
                  style: TextStyle(color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  backgroundColor: Colors.blue.shade700,
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const EnglishTranscriptionScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
