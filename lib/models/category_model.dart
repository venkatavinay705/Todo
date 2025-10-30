// Category model for Firestore categories (custom per user)
class CategoryModel {
  final String id;
  final String name;
  final String userId;

  CategoryModel({required this.id, required this.name, required this.userId});

  factory CategoryModel.fromMap(Map<String, dynamic> map) => CategoryModel(
        id: map['id'],
        name: map['name'],
        userId: map['userId'],
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'userId': userId,
      };
}
