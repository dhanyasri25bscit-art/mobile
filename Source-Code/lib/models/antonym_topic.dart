import 'package:flutter/foundation.dart';

@immutable
class AntonymTopic {
  const AntonymTopic({
    required this.id,
    required this.name,
    required this.icon,
    required this.description,
    required this.colorToken,
  });

  final String id;
  final String name;
  final String icon;
  final String description;
  final String colorToken;

  AntonymTopic copyWith({
    String? id,
    String? name,
    String? icon,
    String? description,
    String? colorToken,
  }) {
    return AntonymTopic(
      id: id ?? this.id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      description: description ?? this.description,
      colorToken: colorToken ?? this.colorToken,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'icon': icon,
      'description': description,
      'colorToken': colorToken,
    };
  }

  factory AntonymTopic.fromJson(Map<String, dynamic> json) {
    return AntonymTopic(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      icon: json['icon'] as String? ?? 'category',
      description: json['description'] as String? ?? '',
      colorToken: json['colorToken'] as String? ?? 'primary',
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AntonymTopic &&
        other.id == id &&
        other.name == name &&
        other.icon == icon &&
        other.description == description &&
        other.colorToken == colorToken;
  }

  @override
  int get hashCode => Object.hash(id, name, icon, description, colorToken);

  @override
  String toString() => 'AntonymTopic($id: $name)';
}
