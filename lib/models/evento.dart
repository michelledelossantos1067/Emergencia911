// Dianny Michelle De los santos De los santos
// Matricula: 2024-0213

class Evento {
  final String id;
  final DateTime fecha;
  final String titulo;
  final String descripcion;
  final String? fotoPath;

  Evento({
    required this.id,
    required this.fecha,
    required this.titulo,
    required this.descripcion,
    this.fotoPath,
  });

  factory Evento.fromMap(Map<String, dynamic> map) {
    return Evento(
      id: map['id'],
      fecha: DateTime.parse(map['fecha']),
      titulo: map['titulo'],
      descripcion: map['descripcion'],
      fotoPath: map['fotoPath'],
    );
  }
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'fecha': fecha.toIso8601String(),
      'titulo': titulo,
      'descripcion': descripcion,
      'fotoPath': fotoPath,
    };
  }
}