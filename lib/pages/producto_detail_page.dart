// lib/pages/producto_detail_page.dart
import 'package:flutter/material.dart';
import '../models/producto.dart';
import '../services/producto_api.dart';
import 'producto_form_dialog.dart';

class ProductoDetailPage extends StatefulWidget {
  final int productoId;
  const ProductoDetailPage({super.key, required this.productoId});

  @override
  State<ProductoDetailPage> createState() => _ProductoDetailPageState();
}

class _ProductoDetailPageState extends State<ProductoDetailPage> {
  final api = ProductoApi();
  late Future<Producto> _productoF;

  @override
  void initState() {
    super.initState();
    // NADA de setState aquí
    _productoF = api.fetchProductoById(widget.productoId);
  }

  void _reload() {
    final f = api.fetchProductoById(widget.productoId);
    setState(() {
      _productoF = f; // callback sin returns
    });
  }

  void _snack(String m) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  Future<void> _editar(Producto p) async {
    final editado = await showDialog<Producto>(
      context: context,
      builder: (_) => ProductoFormDialog(initial: p),
    );
    if (editado == null) return;
    try {
      await api.updateProducto(editado);
      _snack('Producto actualizado');
      _reload();
    } catch (e) {
      _snack('Error al actualizar: $e');
    }
  }

  Future<void> _eliminar(Producto p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Eliminar producto'),
        content: Text('¿Seguro que deseas eliminar "${p.nombre}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Eliminar')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await api.deleteProducto(p.idProducto);
      _snack('Producto eliminado');
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      _snack('Error al eliminar: $e');
    }
  }

  Future<void> _toggleActivo(Producto p) async {
    try {
      final actualizado = Producto(
        idProducto: p.idProducto,
        nombre: p.nombre,
        precio: p.precio,
        marca: p.marca,
        descripcion: p.descripcion,
        stock: p.stock,
        isActive: !p.isActive,
      );
      await api.updateProducto(actualizado);
      _snack(p.isActive ? 'Producto desactivado' : 'Producto activado');
      _reload();
    } catch (e) {
      _snack('No se pudo cambiar estado: $e');
    }
  }

  String _money(double v) => 'S/. ${v.toStringAsFixed(2)}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle de Producto'),
        actions: [
          IconButton(onPressed: _reload, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: FutureBuilder<Producto>(
        future: _productoF,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Error: ${snap.error}', textAlign: TextAlign.center),
                  const SizedBox(height: 8),
                  FilledButton(onPressed: _reload, child: const Text('Reintentar')),
                ],
              ),
            );
          }
          final p = snap.data;
          if (p == null) return const Center(child: Text('Producto no encontrado'));

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Expanded(child: Text(p.nombre, style: Theme.of(context).textTheme.headlineSmall)),
                  Icon(p.isActive ? Icons.check_circle : Icons.cancel,
                      color: p.isActive ? Colors.green : Colors.red),
                ]),
                const SizedBox(height: 4),
                Text(p.marca, style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(children: [
                      _Row(k: 'Precio', v: _money(p.precio)),
                      const Divider(),
                      _Row(k: 'Stock', v: '${p.stock}'),
                      const Divider(),
                      _Row(k: 'Estado', v: p.isActive ? 'Activo' : 'Inactivo'),
                      const Divider(),
                      _Row(k: 'ID', v: '${p.idProducto}'),
                    ]),
                  ),
                ),
                const SizedBox(height: 12),
                Text('Descripción', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 6),
                Text(p.descripcion.isEmpty ? '—' : p.descripcion, style: const TextStyle(fontSize: 16, height: 1.4)),
                const SizedBox(height: 24),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  FilledButton.icon(onPressed: () => _editar(p), icon: const Icon(Icons.edit), label: const Text('Editar')),
                  OutlinedButton.icon(onPressed: () => _toggleActivo(p), icon: const Icon(Icons.toggle_on),
                      label: Text(p.isActive ? 'Desactivar' : 'Activar')),
                  TextButton.icon(onPressed: () => _eliminar(p), icon: const Icon(Icons.delete), label: const Text('Eliminar')),
                ]),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String k;
  final String v;
  const _Row({required this.k, required this.v});
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(k, style: const TextStyle(fontWeight: FontWeight.w600))),
        Text(v),
      ],
    );
  }
}
