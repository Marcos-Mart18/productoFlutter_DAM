import 'package:flutter/material.dart';
import '../models/producto.dart';

class ProductoFormDialog extends StatefulWidget {
  final Producto? initial;
  const ProductoFormDialog({super.key, this.initial});

  @override
  State<ProductoFormDialog> createState() => _ProductoFormDialogState();
}

class _ProductoFormDialogState extends State<ProductoFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nombreCtrl;
  late final TextEditingController _precioCtrl;
  late final TextEditingController _marcaCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _stockCtrl;
  bool _isActive = true;

  @override
  void initState() {
    super.initState();
    final p = widget.initial;
    _nombreCtrl = TextEditingController(text: p?.nombre ?? '');
    _precioCtrl = TextEditingController(text: p != null ? p.precio.toString() : '');
    _marcaCtrl  = TextEditingController(text: p?.marca ?? '');
    _descCtrl   = TextEditingController(text: p?.descripcion ?? '');
    _stockCtrl  = TextEditingController(text: p != null ? p.stock.toString() : '');
    _isActive   = p?.isActive ?? true;
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _precioCtrl.dispose();
    _marcaCtrl.dispose();
    _descCtrl.dispose();
    _stockCtrl.dispose();
    super.dispose();
  }

  String? _req(String? v) => (v == null || v.trim().isEmpty) ? 'Obligatorio' : null;

  String? _numPositivo(String? v) {
    if (v == null || v.trim().isEmpty) return 'Obligatorio';
    final n = double.tryParse(v.replaceAll(',', '.'));
    if (n == null) return 'Número inválido';
    if (n < 0) return 'Debe ser ≥ 0';
    return null;
  }

  String? _enteroNoNeg(String? v) {
    if (v == null || v.trim().isEmpty) return 'Obligatorio';
    final n = int.tryParse(v);
    if (n == null) return 'Entero inválido';
    if (n < 0) return 'Debe ser ≥ 0';
    return null;
  }

  void _guardar() {
    if (!_formKey.currentState!.validate()) return;

    final precio = double.parse(_precioCtrl.text.replaceAll(',', '.'));
    final stock  = int.parse(_stockCtrl.text);

    final producto = Producto(
      idProducto: widget.initial?.idProducto ?? 0,
      nombre: _nombreCtrl.text.trim(),
      precio: precio,
      marca: _marcaCtrl.text.trim(),
      descripcion: _descCtrl.text.trim(),
      stock: stock,
      isActive: _isActive,
    );

    Navigator.pop(context, producto);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.initial != null;

    return AlertDialog(
      title: Text(isEdit ? 'Editar producto' : 'Nuevo producto'),
      content: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _nombreCtrl,
                  decoration: const InputDecoration(labelText: 'Nombre'),
                  validator: _req,
                ),
                TextFormField(
                  controller: _marcaCtrl,
                  decoration: const InputDecoration(labelText: 'Marca'),
                  validator: _req,
                ),
                TextFormField(
                  controller: _precioCtrl,
                  decoration: const InputDecoration(labelText: 'Precio'),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  validator: _numPositivo,
                ),
                TextFormField(
                  controller: _stockCtrl,
                  decoration: const InputDecoration(labelText: 'Stock'),
                  keyboardType: TextInputType.number,
                  validator: _enteroNoNeg,
                ),
                TextFormField(
                  controller: _descCtrl,
                  decoration: const InputDecoration(labelText: 'Descripción'),
                  maxLines: 2,
                ),
                SwitchListTile(
                  value: _isActive,
                  onChanged: (v) => setState(() => _isActive = v),
                  title: const Text('Activo'),
                  contentPadding: EdgeInsets.zero,
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
        FilledButton(onPressed: _guardar, child: Text(isEdit ? 'Guardar' : 'Crear')),
      ],
    );
  }
}
