import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_fortune_wheel/flutter_fortune_wheel.dart';
import 'package:fortune_wheel_spin/data/firebase_data.dart';
import 'create.dart';

class Wheel extends StatefulWidget {
  const Wheel({super.key});

  @override
  State<Wheel> createState() => _WheelState();
}

class _WheelState extends State<Wheel> {
  final FirebaseService _firebaseService = FirebaseService();
  final StreamController<int> controller = StreamController<int>();
  int selectedIndex = -1;

  void _addLunch(String name, File? image) {
    final newLunch = Lunch(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      imagePath: image?.path,
    );
    _firebaseService.addLunch(newLunch); // Firebasega yozamiz
  }

  void spinWheel(List<Lunch> ideas) {
    if (ideas.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Game is Over — No more names!")),
      );
      return;
    }
    final randomIndex = Random().nextInt(ideas.length);
    selectedIndex = randomIndex;
    controller.add(randomIndex);
  }

  void onWheelStop(List<Lunch> ideas) {
    if (selectedIndex == -1) return;

    String winner = ideas[selectedIndex].name;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Winner 🎉"),
        content: Text("$winner Congratulations!"),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              selectedIndex = -1;
            },
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _firebaseService.deleteLunch(ideas[selectedIndex].id);
              selectedIndex = -1;
            },
            child: const Text("Continue"),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    controller.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Fortune Wheel Game"),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => Create(onCreate: _addLunch)),
              );
            },
            child: const Text('Create', style: TextStyle(color: Colors.black)),
          ),
        ],
      ),
      body: StreamBuilder<List<Lunch>>(
        stream: _firebaseService.getLunches(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final ideas = snapshot.data!;
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (ideas.isEmpty)
                const Text("Game over!", style: TextStyle(color: Colors.white)),
              if (ideas.isNotEmpty)
                SizedBox(
                  height: 300,
                  child: FortuneWheel(
                    selected: controller.stream,
                    onAnimationEnd: () {
                      if (selectedIndex != -1) {
                        onWheelStop(ideas);
                      }
                    },
                    items: [
                      for (var lunch in ideas)
                        FortuneItem(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(lunch.name,
                                  style: const TextStyle(
                                      color: Colors.white, fontSize: 16)),
                              const SizedBox(height: 8),
                              CircleAvatar(
                                radius: 30,
                                backgroundImage:
                                    (lunch.imagePath != null &&
                                            lunch.imagePath!.isNotEmpty)
                                        ? (lunch.imagePath!.startsWith('http')
                                            ? NetworkImage(lunch.imagePath!)
                                            : FileImage(File(lunch.imagePath!))
                                                as ImageProvider)
                                        : null,
                                child: (lunch.imagePath == null ||
                                        lunch.imagePath!.isEmpty)
                                    ? const Icon(Icons.fastfood, size: 24)
                                    : null,
                              ),
                            ],
                          ),
                          style: FortuneItemStyle(
                            color: Colors.primaries[
                                ideas.indexOf(lunch) % Colors.primaries.length],
                            borderColor: Colors.white,
                            borderWidth: 1,
                          ),
                        ),
                    ],
                  ),
                ),
              const SizedBox(height: 40),
              ElevatedButton(
                onPressed: () => spinWheel(ideas),
                child: const Text("Spin"),
              ),
            ],
          );
        },
      ),
    );
  }
}
