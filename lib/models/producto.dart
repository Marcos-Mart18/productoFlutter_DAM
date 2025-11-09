class Producto {
  int idProducto;
  String nombre;
  double precio;
  String marca;
  String descripcion;
  int stock;
  bool isActive;

  Producto({
    required this.idProducto,
    required this.nombre,
    required this.precio,
    required this.marca,
    required this.descripcion,
    required this.stock,
    required this.isActive,
  });

  factory Producto.fromJson(Map<String, dynamic> json) {
    final dynamic _precio = json['precio'];
    final dynamic _stock  = json['stock'];
    final dynamic _activo = json['isActive'] ?? json['activo'] ?? json['estado'];

    return Producto(
      idProducto: _toInt(json['idProducto'] ?? json['id'] ?? 0),
      nombre: (json['nombre'] ?? '').toString(),
      precio: _toDouble(_precio),
      marca: (json['marca'] ?? '').toString(),
      descripcion: (json['descripcion'] ?? '').toString(),
      stock: _toInt(_stock),
      isActive: _toBool(_activo),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'idProducto': idProducto,
      'nombre': nombre,
      'precio': precio,
      'marca': marca,
      'descripcion': descripcion,
      'stock': stock,
      'isActive': isActive,
    };
  }

  // Helpers robustos
  static double _toDouble(dynamic v) {
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v.replaceAll(',', '.')) ?? 0.0;
    return 0.0;
  }

  static int _toInt(dynamic v) {
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v) ?? 0;
    return 0;
  }

  static bool _toBool(dynamic v) {
    if (v is bool) return v;
    if (v is num) return v != 0;
    if (v is String) {
      final s = v.toLowerCase().trim();
      return s == 'true' || s == '1' || s == 'yes' || s == 'si' || s == 's';
    }
    return false; // default si viene null
  }
}
