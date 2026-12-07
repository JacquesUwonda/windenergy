import "package:equatable/equatable.dart";

class Profile extends Equatable{
  final String id;
  final String email;
  final String fullName;
  final DateTime? createdAt;

  const Profile({this.id="", this.email = "", this.fullName = "", this.createdAt});

  String get initials{
    final parts = fullName.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  @override
  List<Object?> get props => [id];
}