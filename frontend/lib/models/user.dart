class User  {
  String email;
  String username;
  DateTime birthdate;

  User({required this.email, required this.username, required this.birthdate});

  @override
  String toString() {
    return 'User(email: $email, username: $username, birthdate: $birthdate)';
  }


}