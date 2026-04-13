import 'package:equatable/equatable.dart';
import 'objeto_museo.dart';

/// Entidad que representa una tarjeta AR capturada y procesada
class TarjetaAR extends Equatable {
  final int id;
  final String titulo;
  final String descripcionIA; // Descripción generada o enriquecida
  final DateTime fechaCaptura;
  final String rutaImagen; // PNG transparente procesado
  final String rutaImagenOriginal; // Imagen capturada original
  final ObjetoMuseo? objetoRelacionado;
  final double rotacion; // Rotación actual en grados (0-360)
  final bool estaCapturada;
  final Map<String, dynamic>? metadatos; // Info adicional (GPS, luz, etc.)

  const TarjetaAR({
    required this.id,
    required this.titulo,
    required this.descripcionIA,
    required this.fechaCaptura,
    required this.rutaImagen,
    required this.rutaImagenOriginal,
    this.objetoRelacionado,
    this.rotacion = 0.0,
    this.estaCapturada = false,
    this.metadatos,
  });

  TarjetaAR copyWith({
    int? id,
    String? titulo,
    String? descripcionIA,
    DateTime? fechaCaptura,
    String? rutaImagen,
    String? rutaImagenOriginal,
    ObjetoMuseo? objetoRelacionado,
    double? rotacion,
    bool? estaCapturada,
    Map<String, dynamic>? metadatos,
  }) {
    return TarjetaAR(
      id: id ?? this.id,
      titulo: titulo ?? this.titulo,
      descripcionIA: descripcionIA ?? this.descripcionIA,
      fechaCaptura: fechaCaptura ?? this.fechaCaptura,
      rutaImagen: rutaImagen ?? this.rutaImagen,
      rutaImagenOriginal: rutaImagenOriginal ?? this.rutaImagenOriginal,
      objetoRelacionado: objetoRelacionado ?? this.objetoRelacionado,
      rotacion: rotacion ?? this.rotacion,
      estaCapturada: estaCapturada ?? this.estaCapturada,
      metadatos: metadatos ?? this.metadatos,
    );
  }

  @override
  List<Object?> get props => [
        id,
        titulo,
        descripcionIA,
        fechaCaptura,
        rutaImagen,
        rutaImagenOriginal,
        objetoRelacionado,
        rotacion,
        estaCapturada,
        metadatos,
      ];
}
