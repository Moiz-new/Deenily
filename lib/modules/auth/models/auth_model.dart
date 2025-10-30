enum UserRole { admin, user }

class User {
  final int? id;
  final String? name;
  final UserRole? role;
  final String? email;
  final String? phoneNumber;

  User({
    this.id,
    this.name,
    this.role,
    this.email,
    this.phoneNumber,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: int.tryParse(json['id']?.toString() ?? ''), // safely parse int
      name: json['name'],
      role: _roleFromString(json['role']),
      email: json['email'],
      phoneNumber: json['phoneNumber'], // optional
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'role': role?.name, // converts enum back to string
      'email': email,
      'phoneNumber': phoneNumber,
    };
  }

  // Helper to convert string role to enum
  static UserRole? _roleFromString(String? role) {
    if (role == null) return null;
    switch (role.toLowerCase()) {
      case 'admin':
        return UserRole.admin;
      case 'user':
        return UserRole.user;
      default:
        return null;
    }
  }
}


class LoginResponse {
  final bool? success;
  final String? message;
  final String? token;
  final User? admin;

  LoginResponse({
    this.success,
    this.message,
    this.token,
    this.admin,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      success: json['success'],
      message: json['message'],
      token: json['token'],
      admin: json['admin'] != null ? User.fromJson(json['admin']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'token': token,
      'admin': admin?.toJson(),
    };
  }
}
