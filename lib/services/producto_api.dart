import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:movil_producto/models/producto.dart';

class ProductoApi {
  static const baseUrl = 'http://192.168.18.97:9095/api/v1/productos';

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  Future<List<Producto>> fetchProductos() async {
    try {
      final response = await http.get(Uri.parse(baseUrl), headers: _headers);
      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body) as List;
        return data
            .map((e) => Producto.fromJson(e as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception('GET $baseUrl → ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  Future<Producto> fetchProductoById(int id) async {
    try {
      final response =
          await http.get(Uri.parse('$baseUrl/$id'), headers: _headers);
      if (response.statusCode == 200) {
        return Producto.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
      } else {
        throw Exception('GET $baseUrl/$id → ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  Future<Producto> createProducto(Producto producto) async {
    try {
      final body = Map<String, dynamic>.from(producto.toJson());
      // Si el backend genera el ID, no lo mandes
      if ((body['idProducto'] ?? 0) == 0) body.remove('idProducto');

      final response = await http.post(
        Uri.parse(baseUrl),
        headers: _headers,
        body: jsonEncode(body),
      );
      if (response.statusCode == 201 || response.statusCode == 200) {
        return Producto.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
      } else {
        throw Exception('POST $baseUrl → ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  // ⬇️ LO QUE PEDISTE: UPDATE (PUT)
  Future<Producto> updateProducto(Producto producto) async {
    if (producto.idProducto <= 0) {
      throw Exception('Id inválido para actualizar');
    }
    final url = '$baseUrl/${producto.idProducto}';
    try {
      final response = await http.put(
        Uri.parse(url),
        headers: _headers,
        body: jsonEncode(producto.toJson()),
      );
      if (response.statusCode == 200) {
        return Producto.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
      } else {
        throw Exception('PUT $url → ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  Future<void> deleteProducto(int id) async {
    final url = '$baseUrl/$id';
    try {
      final response = await http.delete(Uri.parse(url), headers: _headers);
      if (response.statusCode == 204 || response.statusCode == 200) {
        return;
      } else {
        throw Exception('DELETE $url → ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }
}
