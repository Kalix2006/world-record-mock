final class Participant {
  Participant({
    required String id,
    required String name,
    this.isCheckedIn = false,
  }) : id = id.trim(),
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
  final bool isCheckedIn;

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'isCheckedIn': isCheckedIn,
  };

  factory Participant.fromJson(Map<String, Object?> json) {
    final id = json['id'];
    final name = json['name'];
    final isCheckedIn = json['isCheckedIn'];

    if (id is! String ||
        id.trim().isEmpty ||
        name is! String ||
        name.trim().isEmpty ||
        isCheckedIn is! bool) {
      throw const FormatException(
        'Participant data must include a non-empty id and name and a check-in state.',
      );
    }

    return Participant(id: id, name: name, isCheckedIn: isCheckedIn);
  }
}
