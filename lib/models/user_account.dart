class UserAccount {
  UserAccount({
    required this.email,
    required this.name,
    required this.password,
  });

  final String email;
  final String name;
  String password;

  Map<String, dynamic> toJson() => {
        'email': email,
        'name': name,
        'password': password,
      };

  factory UserAccount.fromJson(Map<String, dynamic> json) {
    return UserAccount(
      email: json['email'] as String,
      name: json['name'] as String,
      password: json['password'] as String,
    );
  }
}
