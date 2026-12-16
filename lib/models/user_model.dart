class UserModel {
  final int? id;
  final String name;
  final String email;
  final String course;

  const UserModel({
    this.id,
    required this.name,
    required this.email,
    required this.course,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}'),
    name: '${json['name'] ?? ''}',
    email: '${json['email'] ?? ''}',
    course: '${json['course'] ?? ''}',
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'email': email,
    'course': course,
  };
}
