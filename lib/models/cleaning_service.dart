class Servicio {
  final String imagen;
  final String titulo;
  final String descripcion;
  //bool seleccionado;
  final int? id;

  Servicio({
    required this.imagen,
    required this.titulo,
    required this.descripcion,
    //this.seleccionado = false,
    required this.id,
  });

  factory Servicio.fromJson(Map<String, dynamic> json) {
    return Servicio(
      imagen: json['imagen'] ?? 'assets/image/default.png',
      titulo: json['titulo'] ?? 'Sin título',
      descripcion: json['descripcion'] ?? 'Sin Descripción',
      //seleccionado: json['seleccionado'] ?? false,
      id: json['id'],
    );
  }
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      // 'id' Se genera automáticamente.
      'imagen': imagen,
      'titulo': titulo,
      'descripcion': descripcion,
    };
    if (id != null) {
      data['id'] = id;
    }
    return data;
  }
}

class ServiceRequest {
  final String name;
  final String lastName;
  final String phone;
  final String email;
  final List<String> selectedServices;
  final Map<String, String> serviceDetails;
  final DateTime createdAt;

  const ServiceRequest({
    required this.name,
    required this.lastName,
    required this.phone,
    required this.email,
    required this.selectedServices,
    required this.serviceDetails,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'lastName': lastName,
      'phone': phone,
      'email': email,
      'selectedServices': selectedServices,
      'serviceDetails': serviceDetails,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
