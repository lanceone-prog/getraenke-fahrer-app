import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
class FirebaseProvider {
  Future<void> login(String email, String pass) async { await FirebaseAuth.instance.signInWithEmailAndPassword(email: email, password: pass); }
  Future<void> register(String email, String pass) async { await FirebaseAuth.instance.createUserWithEmailAndPassword(email: email, password: pass); }
  Future<void> upload(File encFile, String fileName) async { final uid = FirebaseAuth.instance.currentUser!.uid; await FirebaseStorage.instance.ref('private/$uid/$fileName').putFile(encFile); }
  Future<List<String>> list() async { final uid = FirebaseAuth.instance.currentUser!.uid; final res = await FirebaseStorage.instance.ref('private/$uid').listAll(); return res.items.map((e) => e.name).toList(); }
  Future<File> download(String fileName, String savePath) async { final uid = FirebaseAuth.instance.currentUser!.uid; final file = File(savePath); await FirebaseStorage.instance.ref('private/$uid/$fileName').writeToFile(file); return file; }
}
