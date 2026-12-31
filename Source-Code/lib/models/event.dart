final class Event {
  Event({required String id, required String name})
    : id = id.trim(),
      name = name.trim() {
    if (this.id.isEmpty) {
      throw ArgumentError.value(id, 'id', 'must not be empty');
    }
    if (this.name.isEmpty) {
      throw ArgumentError.value(name, 'name', 'must not be empty');
    }
  }

  final String id;
  final String name;

  Map<String, Object?> toJson() => {'id': id, 'name': name};

  factory Event.fromJson(Map<String, Object?> json) {
    final id = json['id'];
    final name = json['name'];

    if (id is! String ||
        id.trim().isEmpty ||
        name is! String ||
        name.trim().isEmpty) {
      throw const FormatException(
        'Event data must include a non-empty id and name.',
      );
    }

    return Event(id: id, name: name);
  }
}
