import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../models/evento.dart';
import '../services/database_service.dart';

class RegistrarEvento extends StatefulWidget {
  const RegistrarEvento({super.key});

  @override
  State<RegistrarEvento> createState() => _RegistrarEventoState();
}

class _RegistrarEventoState extends State<RegistrarEvento> {
  final _formKey = GlobalKey<FormState>();
  final _tituloCtrl = TextEditingController();
  final _descripcionCtrl = TextEditingController();

  DateTime _fechaSeleccionada = DateTime.now();
  File? _imagenSeleccionada;
  bool _guardando = false;

  @override
  void dispose() {
    _tituloCtrl.dispose();
    _descripcionCtrl.dispose();
    super.dispose();
  }

  Future<void> _seleccionarFecha() async {
    final fecha = await showDatePicker(
      context: context,
      initialDate: _fechaSeleccionada,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: Color(0xFFE63946),
            surface: Color(0xFF1A1A2E),
          ),
        ),
        child: child!,
      ),
    );
    if (fecha != null) {
      final hora = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_fechaSeleccionada),
        builder: (ctx, child) => Theme(
          data: Theme.of(ctx).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFFE63946),
              surface: Color(0xFF1A1A2E),
            ),
          ),
          child: child!,
        ),
      );
      setState(() {
        _fechaSeleccionada = DateTime(
          fecha.year,
          fecha.month,
          fecha.day,
          hora?.hour ?? _fechaSeleccionada.hour,
          hora?.minute ?? _fechaSeleccionada.minute,
        );
      });
    }
  }

  Future<void> _seleccionarFoto() async {
    final opcion = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: const Color(0xFF1A1A2E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Seleccionar Foto',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildOpcionFoto(
                  ctx,
                  icon: Icons.camera_alt,
                  label: 'Cámara',
                  source: ImageSource.camera,
                ),
                _buildOpcionFoto(
                  ctx,
                  icon: Icons.photo_library,
                  label: 'Galería',
                  source: ImageSource.gallery,
                ),
              ],
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );

    if (opcion != null) {
      final picker = ImagePicker();
      final imagen = await picker.pickImage(
        source: opcion,
        imageQuality: 80,
        maxWidth: 1200,
      );
      if (imagen != null) {
        setState(() => _imagenSeleccionada = File(imagen.path));
      }
    }
  }

  Widget _buildOpcionFoto(BuildContext ctx,
      {required IconData icon,
      required String label,
      required ImageSource source}) {
    return GestureDetector(
      onTap: () => Navigator.of(ctx).pop(source),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 16),
        decoration: BoxDecoration(
          color: const Color(0xFFE63946).withOpacity(0.15),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE63946).withOpacity(0.4)),
        ),
        child: Column(
          children: [
            Icon(icon, color: const Color(0xFFE63946), size: 32),
            const SizedBox(height: 8),
            Text(label, style: const TextStyle(color: Colors.white70)),
          ],
        ),
      ),
    );
  }

  Future<void> _guardarEvento() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _guardando = true);

    final nuevoEvento = Evento(
      id: const Uuid().v4(), // ID único
      fecha: _fechaSeleccionada,
      titulo: _tituloCtrl.text.trim(),
      descripcion: _descripcionCtrl.text.trim(),
      fotoPath: _imagenSeleccionada?.path,
    );

    await DatabaseService.insertarEvento(nuevoEvento);

    setState(() => _guardando = false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Evento registrado exitosamente'),
          backgroundColor: Color(0xFF2D6A4F),
        ),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final fechaFormato =
        DateFormat('EEEE, dd MMMM yyyy • HH:mm', 'es').format(_fechaSeleccionada);

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1A2E),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white70),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Registrar Evento',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSeccionLabel('📅 Fecha y Hora del Evento'),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: _seleccionarFecha,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1A2E),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFFE63946).withOpacity(0.5),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today,
                          color: Color(0xFFE63946), size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          fechaFormato,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      const Icon(Icons.edit, color: Colors.white38, size: 16),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              _buildSeccionLabel('📝 Título del Evento'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _tituloCtrl,
                style: const TextStyle(color: Colors.white),
                decoration: _buildInputDecoration(
                  hint: 'Ej: Accidente vehicular Av. Principal',
                  icon: Icons.title,
                ),
                validator: (val) =>
                    val == null || val.isEmpty ? 'El título es obligatorio' : null,
              ),
              const SizedBox(height: 20),

              _buildSeccionLabel('🗒️ Descripción del Evento'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _descripcionCtrl,
                style: const TextStyle(color: Colors.white),
                maxLines: 5,
                decoration: _buildInputDecoration(
                  hint:
                      'Describe detalladamente lo ocurrido, recursos utilizados, personal involucrado...',
                  icon: Icons.description,
                ),
                validator: (val) => val == null || val.isEmpty
                    ? 'La descripción es obligatoria'
                    : null,
              ),
              const SizedBox(height: 20),

              _buildSeccionLabel('📸 Fotografía del Evento'),
              const SizedBox(height: 8),
              _buildSelectorFoto(),
              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _guardando ? null : _guardarEvento,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE63946),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _guardando
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.save, color: Colors.white),
                            SizedBox(width: 8),
                            Text(
                              'Guardar Evento',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSeccionLabel(String texto) {
    return Text(
      texto,
      style: const TextStyle(
        color: Colors.white70,
        fontSize: 13,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
      ),
    );
  }

  InputDecoration _buildInputDecoration(
      {required String hint, required IconData icon}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.white24),
      prefixIcon: Icon(icon, color: const Color(0xFFE63946), size: 20),
      filled: true,
      fillColor: const Color(0xFF1A1A2E),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: Colors.white.withOpacity(0.08),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE63946), width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red),
      ),
      errorStyle: const TextStyle(color: Colors.redAccent),
    );
  }

  Widget _buildSelectorFoto() {
    if (_imagenSeleccionada != null) {
      return Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.file(
              _imagenSeleccionada!,
              height: 180,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: GestureDetector(
              onTap: () => setState(() => _imagenSeleccionada = null),
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.7),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close, color: Colors.white, size: 18),
              ),
            ),
          ),
          Positioned(
            bottom: 8,
            right: 8,
            child: GestureDetector(
              onTap: _seleccionarFoto,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFE63946),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Cambiar',
                  style: TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
            ),
          ),
        ],
      );
    }

    return GestureDetector(
      onTap: _seleccionarFoto,
      child: Container(
        height: 120,
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A2E),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color(0xFFE63946).withOpacity(0.3),
            style: BorderStyle.solid,
          ),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_a_photo, color: Color(0xFFE63946), size: 36),
            SizedBox(height: 8),
            Text(
              'Toca para agregar una foto',
              style: TextStyle(color: Colors.white54, fontSize: 13),
            ),
            Text(
              'Cámara o galería',
              style: TextStyle(color: Colors.white24, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}

