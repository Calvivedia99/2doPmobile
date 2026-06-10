// C2 Guía 2F — Lista de Trámites Devueltos/Observados (CU-17 cliente)

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../models/tramite_resumen_model.dart';
import '../../services/tramites_seguimiento_service.dart';
import '../../utils/error_messages.dart';
import '../../theme/app_theme.dart';
import '../../widgets/ui_kit.dart';
import 'realizar_correccion_screen.dart';

class TramitesObservadosScreen extends StatefulWidget {
  const TramitesObservadosScreen({Key? key}) : super(key: key);

  @override
  State<TramitesObservadosScreen> createState() =>
      _TramitesObservadosScreenState();
}

class _TramitesObservadosScreenState extends State<TramitesObservadosScreen> {
  late TramitesSeguimientoService seguimientoService;
  List<TramiteResumen> _observados = [];
  bool _cargando = false;

  @override
  void initState() {
    super.initState();
    seguimientoService = Get.find<TramitesSeguimientoService>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _cargar();
    });
  }

  Future<void> _cargar() async {
    setState(() => _cargando = true);
    try {
      final todos = await seguimientoService.obtenerMisTramites();
      setState(() {
        // Filtrar SOLO por estado GLOBAL Observado/Devuelto (CASO B).
        // No incluye los de compuerta (CASO A: ver TramitesPendientesDocsScreen).
        _observados = todos.where((t) => t.esObservado).toList();
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(mensajeAmigable(e))),
        );
      }
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Trámites devueltos para corregir'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualizar',
            onPressed: _cargar,
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: _observados.isEmpty
                      ? const EmptyState(
                          icon: Icons.check_circle_outline,
                          titulo: 'No tienes trámites con observaciones.',
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0,
                              AppSpacing.md, AppSpacing.lg),
                          itemCount: _observados.length,
                          itemBuilder: (context, index) {
                            final t = _observados[index];
                            return _buildCard(t);
                          },
                        ),
                ),
              ],
            ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.sm),
      child: AppCard(
        background: AppColors.observado.withOpacity(0.08),
        child: Row(
          children: [
            const Icon(Icons.assignment_return, color: AppColors.observado),
            const SizedBox(width: AppSpacing.sm),
            const Expanded(
              child: Text(
                'Estos trámites fueron devueltos para corregir. Revisa el motivo y reenvía.',
                style: TextStyle(
                  color: AppColors.observado,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(TramiteResumen t) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.warning_amber_rounded,
                    color: AppColors.observado),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    t.codigo,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 16),
                  ),
                ),
                EstadoChip(
                  t.estado,
                  color: EstadoChip.colorDeEstado(t.estado),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(t.politicaNombre,
                style: const TextStyle(
                    color: AppColors.textoSuave, fontSize: 13)),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Etapa: ${t.nodoActualNombre}',
              style: const TextStyle(fontSize: 12, color: AppColors.textoSuave),
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.edit_note),
                label: const Text('Corregir y Reenviar'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.observado,
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  Get.to(
                    () => RealizarCorreccionScreen(tramite: t),
                  )?.then((_) => _cargar());
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
