import 'package:firebase_database/firebase_database.dart';

class Lunch {
  final String id;
  final String name;
  final String? imagePath;

  Lunch({required this.id, required this.name, this.imagePath});

  Map<String, dynamic> toJson() {
    return {"id": id, "name": name, "imagePath": imagePath ?? ""};
  }

  factory Lunch.fromJson(Map<dynamic, dynamic> json) {
    return Lunch(
      id: json["id"] ?? "",
      name: json["name"] ?? "",
      imagePath: json["imagePath"] ?? "",
    );
  }
}

class FirebaseService {
  final DatabaseReference _db = FirebaseDatabase.instance.ref("database");

  /// CREATE
  Future<void> addLunch(Lunch lunch) async {
    await _db.child(lunch.id).set(lunch.toJson());
  }

  /// READ
  Stream<List<Lunch>> getLunches() {
    return _db.onValue.map((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>? ?? {};
      return data.values
          .map((value) => Lunch.fromJson(value as Map<dynamic, dynamic>))
          .toList();
    });
  }

  /// DELETE
  Future<void> deleteLunch(String id) async {
    await _db.child(id).remove();
  }
}
