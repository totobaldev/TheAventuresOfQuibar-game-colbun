import 'package:equatable/equatable.dart';

/// Entidad que representa un objeto físico del museo
class ObjetoMuseo extends Equatable {
  final int id;
  final String nombre;
  final String tipo; // vitrina, escultura, cuadro, artefacto, etc.
  final String descripcion;
  final String categoria; // arqueología, arte, historia natural, etc.
  final DateTime? fechaDeteccion;

  const ObjetoMuseo({
    required this.id,
    required this.nombre,
    required this.tipo,
    required this.descripcion,
    required this.categoria,
    this.fechaDeteccion,
  });

  ObjetoMuseo copyWith({
    int? id,
    String? nombre,
    String? tipo,
    String? descripcion,
    String? categoria,
    DateTime? fechaDeteccion,
  }) {
    return ObjetoMuseo(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      tipo: tipo ?? this.tipo,
      descripcion: descripcion ?? this.descripcion,
      categoria: categoria ?? this.categoria,
      fechaDeteccion: fechaDeteccion ?? this.fechaDeteccion,
    );
  }

  @override
  List<Object?> get props => [id, nombre, tipo, descripcion, categoria, fechaDeteccion];
}
