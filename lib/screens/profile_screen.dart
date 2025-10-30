import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/storage_service.dart';
import '../services/firestore_service.dart';
import '../models/user_model.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final nameCtrl = TextEditingController();
  final bioCtrl = TextEditingController();
  File? _photo;
  bool loading = false;

  @override
  void initState() {
    super.initState();
    final user = Provider.of<AuthProvider>(context, listen: false).user;
    nameCtrl.text = user?.displayName ?? '';
    // bio is loaded from Firestore (could be null initially)
    _loadBio(user?.uid);
  }

  Future<void> _loadBio(String? uid) async {
    if (uid == null) return;
    final doc = await FirestoreService().streamUser(uid).first;
    if (mounted) setState(() => bioCtrl.text = doc.bio ?? '');
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) setState(() => _photo = File(picked.path));
  }

  Future<void> _save(BuildContext ctx, AuthProvider auth) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => loading = true);
    try {
      String? photoURL = auth.user?.photoURL;
      if (_photo != null && auth.user != null) {
        photoURL = await StorageService().uploadProfileImage(auth.user!.uid, _photo!);
      }
      await auth.updateProfile(name: nameCtrl.text.trim(), photoURL: photoURL);
      final userModel = UserModel(
        uid: auth.user!.uid,
        name: nameCtrl.text.trim(),
        email: auth.user!.email!,
        photoURL: photoURL,
        bio: bioCtrl.text.trim().isEmpty ? null : bioCtrl.text.trim(),
        joinedAt: (await FirestoreService().streamUser(auth.user!.uid).first).joinedAt,
      );
      await FirestoreService().addUser(userModel);
      if (mounted) {
        ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(content: Text('Profile updated!')));
      }
    } catch (e) {
      ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text('Failed: $e')));
    }
    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final user = auth.user;
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: user == null
          ? const Center(child: Text('Not signed in'))
          : Padding(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    Center(
                      child: Stack(children: [
                        CircleAvatar(
                          radius: 44,
                          backgroundImage: _photo != null
                              ? FileImage(_photo!)
                              : (user.photoURL != null ? NetworkImage(user.photoURL!) : null) as ImageProvider?,
                          child: (user.photoURL == null && _photo == null) ? const Icon(Icons.person, size: 48) : null,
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
                    const SizedBox(height: 10),
                    Text('Email: ${user.email}', style: Theme.of(context).textTheme.titleSmall),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: loading ? null : () => _save(context, auth),
                      child: loading ? const CircularProgressIndicator() : const Text('Save Changes'),
                      style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 15)),
                    ),
                    const SizedBox(height: 15),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.logout),
                      label: const Text('Logout'),
                      onPressed: loading
                          ? null
                          : () async {
                              await auth.signOut();
                              if (context.mounted) Navigator.of(context).pop();
                            },
                    )
                  ],
                ),
              ),
            ),
    );
  }
}
