import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/storage_service.dart';
import '../services/firestore_service.dart';
import '../models/user_model.dart';
import 'home_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});
  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final nameCtrl = TextEditingController();
  final bioCtrl = TextEditingController();
  File? _photo;
  bool loading = false;

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) setState(() => _photo = File(picked.path));
  }

  Future<void> _submit(BuildContext ctx, AuthProvider auth) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => loading = true);
    try {
      String? photoURL;
      if (_photo != null && auth.user != null) {
        photoURL = await StorageService().uploadProfileImage(auth.user!.uid, _photo!);
      }
      await auth.updateProfile(name: nameCtrl.text.trim(), photoURL: photoURL);
      // Also create/update Firestore user doc
      final userModel = UserModel(
        uid: auth.user!.uid,
        name: nameCtrl.text.trim(),
        email: auth.user!.email!,
        photoURL: photoURL,
        bio: bioCtrl.text.trim().isEmpty ? null : bioCtrl.text.trim(),
        joinedAt: Timestamp.now(),
      );
      await FirestoreService().addUser(userModel);
      Navigator.of(ctx).pushReplacement(MaterialPageRoute(builder: (_) => const HomeScreen()));
    } catch (e) {
      ScaffoldMessenger.of(ctx).showSnackBar(
        SnackBar(content: Text('Profile setup failed: $e')),
      );
    }
    setState(() => loading = false);
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    bioCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Complete Profile'), automaticallyImplyLeading: false),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Stack(children: [
                    CircleAvatar(
                      radius: 44,
                      backgroundImage: _photo != null ? FileImage(_photo!) : null,
                      child: _photo == null ? const Icon(Icons.person, size: 48) : null,
                    ),
                    Positioned(
                      bottom: 0, right: 0,
                      child: CircleAvatar(
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        child: IconButton(
                          icon: const Icon(Icons.camera_alt, color: Colors.white),
                          onPressed: loading ? null : _pickImage,
                        ),
                      ),
                    ),
                  ]),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Display Name'),
                  validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: bioCtrl,
                  minLines: 1,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Bio'),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: loading ? null : () => _submit(context, auth),
                  child: loading ? const CircularProgressIndicator() : const Text('Continue'),
                  style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 15)),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
