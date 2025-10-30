// User model for Firestore user document
import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String name;
  final String email;
  final String? photoURL;
  final String? bio;
  final Timestamp joinedAt;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    this.photoURL,
    this.bio,
    required this.joinedAt,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) => UserModel(
        uid: map['uid'],
        name: map['name'],
        email: map['email'],
        photoURL: map['photoURL'],
        bio: map['bio'],
        joinedAt: map['joinedAt'],
      );

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'name': name,
        'email': email,
        'photoURL': photoURL,
        'bio': bio,
        'joinedAt': joinedAt,
      };
}
