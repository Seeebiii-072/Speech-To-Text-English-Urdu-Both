// import 'package:flutter/material.dart';
// import 'package:audioplayers/audioplayers.dart';

// class PianoScreen extends StatefulWidget {
//   const PianoScreen({super.key});

//   @override
//   State<PianoScreen> createState() => _PianoScreenState();
// }

// class _PianoScreenState extends State<PianoScreen> {
//   // Function to play note from assets
//   Future<void> playNote(String fileName) async {
//     final player = AudioPlayer();
//     await player.play(AssetSource('sounds/$fileName'));
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("Simple Flutter Piano")),
//       body: Padding(
//         padding: const EdgeInsets.all(20.0),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             ElevatedButton(
//               onPressed: () => playNote("B0.wav"),
//               child: const Text("Play B0"),
//             ),
//             const SizedBox(height: 16),
//             ElevatedButton(
//               onPressed: () => playNote("C1.wav"),
//               child: const Text("Play C1"),
//             ),
//             const SizedBox(height: 16),
//             ElevatedButton(
//               onPressed: () => playNote("bp0.wav"),
//               child: const Text("Play bp0"),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

class PianoScreen extends StatefulWidget {
  const PianoScreen({super.key});

  @override
  State<PianoScreen> createState() => _PianoScreenState();
}

class _PianoScreenState extends State<PianoScreen> {
  Future<void> playNote(String fileName) async {
    final player = AudioPlayer();
    await player.play(AssetSource('sounds/$fileName'));
  }

  // White notes jo tumhare paas hain
  final List<String> whiteNotes = ['B0', 'C1', 'G4', 'A4', 'C5'];

  // Black note sirf ek tumne diya: bp0
  final Map<int, String> blackNotes = {
    1: 'bp0', // C1 aur G4 ke beech me
  };

  Widget buildWhiteKey(String note) {
    return Expanded(
      child: GestureDetector(
        onTap: () => playNote("$note.wav"),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 2),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(6),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                offset: Offset(2, 2),
                blurRadius: 4,
              ),
            ],
          ),
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Text(note, style: const TextStyle(color: Colors.black87)),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildBlackKey(String note, double width, double height) {
    return SizedBox(
      width: width,
      height: height,
      child: GestureDetector(
        onTap: () => playNote("$note.wav"),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(4),
            boxShadow: const [
              BoxShadow(
                color: Colors.black54,
                offset: Offset(2, 2),
                blurRadius: 4,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Mini Flutter Piano 🎹")),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: AspectRatio(
                aspectRatio: 5 / 3,
                child: Stack(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children:
                          whiteNotes.map((n) => buildWhiteKey(n)).toList(),
                    ),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final w = constraints.maxWidth / whiteNotes.length;
                        List<Widget> blacks = [];
                        blackNotes.forEach((whiteIndex, note) {
                          final left = w * (whiteIndex + 1) - (w * 0.3);
                          blacks.add(
                            Positioned(
                              left: left,
                              top: 0,
                              child: buildBlackKey(
                                note,
                                w * 0.6,
                                constraints.maxHeight * 0.6,
                              ),
                            ),
                          );
                        });
                        return Stack(children: blacks);
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
