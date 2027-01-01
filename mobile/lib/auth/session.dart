/// The parent's account, as the API returns it.
class Parent {
  const Parent({required this.id, required this.name, required this.email});

  /// Throws when [json] isn't an account.
  factory Parent.fromJson(Map<String, Object?> json) {
    return Parent(
      id: json['id']! as int,
      name: json['name']! as String,
      email: json['email']! as String,
    );
  }

  final int id;
  final String name;
  final String email;

  Map<String, Object?> toJson() => {'id': id, 'name': name, 'email': email};
}

/// A log-in: the Sanctum token and the account it belongs to.
class Session {
  const Session({required this.token, required this.parent});

  /// Throws when [json] isn't a log-in answer.
  factory Session.fromJson(Map<String, Object?> json) {
    return Session(
      token: json['token']! as String,
      parent: Parent.fromJson(json['user']! as Map<String, Object?>),
    );
  }

  final String token;
  final Parent parent;

  Map<String, Object?> toJson() => {'token': token, 'user': parent.toJson()};
}
