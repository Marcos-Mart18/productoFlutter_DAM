// lib/pages/producto_home_page.dart
import 'package:flutter/material.dart';
import '../models/producto.dart';
import '../services/producto_api.dart';
import 'producto_detail_page.dart';
import 'producto_form_dialog.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _ProductoHomePageState();
}

class _ProductoHomePageState extends State<HomePage> {
  final ProductoApi api = ProductoApi();
  late Future<List<Producto>> _productosF;

  @override
  void initState() {
    super.initState();
    // No uses setState aquí
    _productosF = api.fetchProductos();
  }

  void _reload() {
    final f = api.fetchProductos();
    // No retornes nada desde el callback
    setState(() {
      _productosF = f;
    });
  }

  void _snack(String m) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  String _money(double v) => 'S/. ${v.toStringAsFixed(2)}';

  Future<void> _crear() async {
    final nuevo = await showDialog<Producto>(
      context: context,
      builder: (_) => const ProductoFormDialog(),
    );
    if (nuevo == null) return;
    try {
      await api.createProducto(nuevo);
      _snack('Producto creado');
      _reload();
    } catch (e) {
      _snack('Error al crear: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Productos')),
      body: FutureBuilder<List<Producto>>(
        future: _productosF,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Error: ${snapshot.error}', textAlign: TextAlign.center),
                  const SizedBox(height: 8),
                  FilledButton(onPressed: _reload, child: const Text('Reintentar')),
                ],
              ),
            );
          }
          final productos = snapshot.data ?? [];
          if (productos.isEmpty) {
            return const Center(child: Text('No hay productos.'));
          }

          return RefreshIndicator(
            onRefresh: () async {
              final f = api.fetchProductos();
              setState(() { _productosF = f; });
              await f; // espera la recarga real
            },
            child: ListView.builder(
              itemCount: productos.length,
              itemBuilder: (context, index) {
                final p = productos[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: ListTile(
                    title: Text('${p.nombre} — ${p.marca}'),
                    subtitle: Text(
                      '${_money(p.precio)} • Stock: ${p.stock} • ${p.isActive ? "Activo" : "Inactivo"}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProductoDetailPage(productoId: p.idProducto),
                      ),
                    ).then((_) => _reload()),
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _crear,
        child: const Icon(Icons.add),
      ),
    );
  }
}
