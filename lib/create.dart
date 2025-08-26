import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class Create extends StatefulWidget {
  final Function(String name, File? image) onCreate;

  const Create({super.key, required this.onCreate});

  @override
  State<Create> createState() => _CreateState();
}

class _CreateState extends State<Create> {
  final TextEditingController _nameController = TextEditingController();
  File? _imageFile;
  final _picker = ImagePicker();

  Future<void> _pickImage(ImageSource source) async {
    final XFile? image = await _picker.pickImage(source: source, maxWidth: 800, imageQuality: 85);
    if (image != null) setState(() => _imageFile = File(image.path));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Lunch'),
        actions: [
          TextButton(
            onPressed: () {
              if (_nameController.text.trim().isNotEmpty) {
                widget.onCreate(_nameController.text.trim(), _imageFile);
                Navigator.pop(context);
              }
            },
            child: const Text('Create', style: TextStyle(color: Colors.black)),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Food Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(icon: const Icon(Icons.camera_alt, size: 30), onPressed: () => _pickImage(ImageSource.camera)),
                IconButton(icon: const Icon(Icons.photo, size: 30), onPressed: () => _pickImage(ImageSource.gallery)),
              ],
            ),
            const SizedBox(height: 10),
            if (_imageFile != null) Image.file(_imageFile!, height: 150),
          ],
        ),
      ),
    );
  }
}
