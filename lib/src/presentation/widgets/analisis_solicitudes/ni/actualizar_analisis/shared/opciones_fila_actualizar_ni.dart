import 'package:core_financiero_app/src/config/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

/// Opciones de una fila en los formularios de actualizar análisis NI. Igual
/// que `showHistorialCreditoOptionsBottomSheet`, pero "Eliminar" solo aparece
/// en filas nuevas ([esNueva]): el `PATCH` no borra filas del backend.
void mostrarOpcionesFilaActualizarNi({
  required BuildContext context,
  required bool esNueva,
  required VoidCallback onEdit,
  required VoidCallback onDelete,
}) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      return SafeArea(
        child: Container(
          margin: const EdgeInsets.all(8),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 15,
                offset: Offset(0, -5),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              const Gap(10),
              ListTile(
                leading: Icon(
                  Icons.edit_outlined,
                  color: AppColors.getPrimaryColor(),
                ),
                title: const Text('Editar'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  onEdit();
                },
              ),
              const Divider(height: 0),
              if (esNueva)
                ListTile(
                  leading: const Icon(
                    Icons.delete_outline,
                    color: Colors.redAccent,
                  ),
                  title: const Text('Eliminar'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    onDelete();
                  },
                )
              else
                const ListTile(
                  leading: Icon(Icons.lock_outline, color: Colors.grey),
                  title: Text(
                    'Esta fila ya está guardada en el sistema: se puede '
                    'editar, pero no eliminar.',
                    style: TextStyle(fontSize: 13, color: Colors.grey),
                  ),
                ),
              const SizedBox(height: 5),
            ],
          ),
        ),
      );
    },
  );
}
