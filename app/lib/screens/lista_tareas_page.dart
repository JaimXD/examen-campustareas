import 'package:flutter/material.dart';

import '../models/tarea.dart';
import '../services/tareas_service.dart';
import 'nueva_tarea_page.dart';

class ListaTareasPage extends StatefulWidget {
  const ListaTareasPage({super.key});

  @override
  State<ListaTareasPage> createState() => _ListaTareasPageState();
}

class _ListaTareasPageState extends State<ListaTareasPage> {
  final _servicio = TareasService();
  late Future<List<Tarea>> _tareas;
  String _version = '';

  @override
  void initState() {
    super.initState();
    _tareas = _servicio.obtenerTareas();
    _cargarVersion();
  }

  void _recargar() {
    setState(() {
      _tareas = _servicio.obtenerTareas();
    });
  }

  Future<void> _cargarVersion() async {
    try {
      final info = await _servicio.obtenerInfo();
      if (!mounted) return;
      setState(() => _version = info.version);
    } catch (_) {
      // Si la API no responde, la versión simplemente no se muestra.
    }
  }

  Future<void> _abrirFormulario() async {
    final creada = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => NuevaTareaPage(servicio: _servicio)),
    );
    if (creada == true) _recargar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('CampusTareas'),
        actions: [
          IconButton(
            tooltip: 'Recargar',
            icon: const Icon(Icons.refresh),
            onPressed: _recargar,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _abrirFormulario,
        icon: const Icon(Icons.add),
        label: const Text('Nueva'),
      ),
      bottomNavigationBar: _version.isEmpty
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Text('API $_version', textAlign: TextAlign.center),
              ),
            ),
      body: FutureBuilder<List<Tarea>>(
        future: _tareas,
        builder: (context, snapshot) {
          // TODO 6 resuelto
          // Estado 1: cargando
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          // Estado 2: error
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline,
                        size: 48, color: Colors.red),
                    const SizedBox(height: 12),
                    Text(
                      'No se pudieron cargar las tareas:\n${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: _recargar,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Reintentar'),
                    ),
                  ],
                ),
              ),
            );
          }
          final tareas = snapshot.data ?? [];
          // Estado 3: lista vacía
          if (tareas.isEmpty) {
            return const Center(child: Text('No hay tareas'));
          }
          // Estado 4: con datos
          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 88),
            itemCount: tareas.length,
            itemBuilder: (context, i) => TareaTile(tarea: tareas[i]),
          );
        },
      ),
    );
  }
}

/// Fila de la lista.
/// VARIANTE: tarjetas con color según el estado de la tarea
/// (completada = tachada y gris; vencida = roja con ícono de alerta).
class TareaTile extends StatelessWidget {
  const TareaTile({super.key, required this.tarea});

  final Tarea tarea;

  static String formatoFecha(DateTime fecha) =>
      fecha.toIso8601String().substring(0, 10);

  bool get _vencida {
    final fecha = tarea.fechaEntrega;
    if (fecha == null || tarea.completada) return false;
    final hoy = DateTime.now();
    final soloHoy = DateTime(hoy.year, hoy.month, hoy.day);
    return fecha.isBefore(soloHoy);
  }

  @override
  Widget build(BuildContext context) {
    final fecha = tarea.fechaEntrega;
    final vencida = _vencida;
    final color = tarea.completada
        ? Colors.grey
        : vencida
            ? Colors.red
            : Theme.of(context).colorScheme.primary;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      color: vencida ? Colors.red.shade50 : null,
      child: ListTile(
        leading: Icon(
          tarea.completada
              ? Icons.check_circle
              : vencida
                  ? Icons.warning_amber_rounded
                  : Icons.radio_button_unchecked,
          color: color,
        ),
        title: Text(
          tarea.titulo,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: tarea.completada ? Colors.grey : null,
            decoration: tarea.completada ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: fecha == null
            ? const Text('Sin fecha de entrega')
            : Text(
                vencida
                    ? 'Vencida: ${formatoFecha(fecha)}'
                    : 'Entrega: ${formatoFecha(fecha)}',
                style: TextStyle(color: vencida ? Colors.red : null),
              ),
      ),
    );
  }
}
