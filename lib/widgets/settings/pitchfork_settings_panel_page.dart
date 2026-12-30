/*
 * PitchforkLauncher
 * Copyright (C) 2021  Étienne Fesser
 * Copyright (C) 2026  Yoram van de Velde
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <https://www.gnu.org/licenses/>.
 */

import 'package:flauncher/providers/apps_service.dart';
import 'package:flauncher/providers/settings_backup_service.dart';
import 'package:flauncher/providers/settings_service.dart';
import 'package:flauncher/widgets/settings/button_mapping_panel_page.dart';
import 'package:flauncher/widgets/settings/tv_inputs_panel_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class PitchforkSettingsPanelPage extends StatefulWidget {
  static const String routeName = "pitchfork_settings_panel";

  @override
  State<PitchforkSettingsPanelPage> createState() => _PitchforkSettingsPanelPageState();
}

class _PitchforkSettingsPanelPageState extends State<PitchforkSettingsPanelPage> {
  String _searchQuery = "";
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _matches(String title, String subtitle, [List<String> englishTerms = const []]) {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) {
      return true;
    }
    final searchableText = <String>[title, subtitle, ...englishTerms]
        .join(" ")
        .toLowerCase();
    return searchableText.contains(query);
  }

  Future<void> _openSearchDialog() async {
    final previousQuery = _searchQuery;
    _searchController.value = TextEditingValue(
      text: previousQuery,
      selection: TextSelection.collapsed(offset: previousQuery.length),
    );
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Buscar ajustes"),
        content: TextField(
          controller: _searchController,
          autofocus: true,
          textInputAction: TextInputAction.search,
          onSubmitted: (value) => Navigator.of(dialogContext).pop(value),
          decoration: const InputDecoration(
            hintText: "Buscar ajustes…",
            prefixIcon: Icon(Icons.search),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text("Cancelar"),
          ),
          TextButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(_searchController.text),
            child: const Text("Buscar"),
          ),
        ],
      ),
    );
    if (!mounted) {
      return;
    }
    setState(() => _searchQuery = result ?? previousQuery);
  }

  Widget _heading(BuildContext context, String title) => Padding(
    padding: const EdgeInsets.fromLTRB(10, 12, 10, 5),
    child: Align(alignment: Alignment.centerLeft, child: Text(title.toUpperCase(),
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
        letterSpacing: 1.0, fontWeight: FontWeight.w700,
        color: Theme.of(context).colorScheme.primary,
      ))),
  );

  Widget _action(BuildContext context, IconData icon, String title,
      String subtitle, VoidCallback onPressed) => Card(
    margin: const EdgeInsets.symmetric(vertical: 3),
    clipBehavior: Clip.antiAlias,
    child: ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: Text(title, style: Theme.of(context).textTheme.bodyMedium),
      subtitle: Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
      trailing: const Icon(Icons.chevron_right),
      onTap: onPressed,
    ),
  );

  @override
  Widget build(BuildContext context) => Consumer<SettingsService>(
    builder: (context, settingsService, _) => SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 18),
      child: Column(
        children: [
          Text("Ajustes de Nova Launcher",
            style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Material(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest
                      .withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(18),
                  child: InkWell(
                    key: const Key("novaSettingsSearch"),
                    autofocus: true,
                    borderRadius: BorderRadius.circular(18),
                    onTap: _openSearchDialog,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 13,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.search,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _searchQuery.isEmpty
                                  ? "Buscar ajustes…"
                                  : _searchQuery,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                          if (_searchQuery.isEmpty)
                            const Icon(Icons.keyboard_return, size: 18),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              if (_searchQuery.isNotEmpty)
                IconButton(
                  tooltip: "Borrar búsqueda",
                  onPressed: () => setState(() => _searchQuery = ""),
                  icon: const Icon(Icons.close),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (_searchQuery.isEmpty ||
              _matches("Entradas de TV", "Configura los accesos a HDMI y otras entradas", ["tv inputs", "hdmi inputs", "inputs"]) ||
              _matches("Botón Inicio", "Configura Nova como destino del botón Inicio", ["home button", "home key", "launcher button"]) ||
              _matches("Botones del mando", "Asigna botones del mando a tus aplicaciones", ["remote buttons", "remote control", "controller", "gamepad", "remote"]))
            _heading(context, "Dispositivo y mando"),
          if (_matches("Entradas de TV", "Configura los accesos a HDMI y otras entradas", ["tv inputs", "hdmi inputs", "inputs"]))
            _action(context, Icons.settings_input_hdmi, "Entradas de TV",
              "Configura los accesos a HDMI y otras entradas",
              () => Navigator.of(context).pushNamed(TvInputsPanelPage.routeName)),
          if (_matches("Botón Inicio", "Configura Nova como destino del botón Inicio", ["home button", "home key", "launcher button"]))
            _action(context, Icons.home_outlined, "Botón Inicio",
              "Configura Nova como destino del botón Inicio",
              () => context.read<AppsService>().openAccessibilitySettings()),
          if (_matches("Botones del mando", "Asigna botones del mando a tus aplicaciones", ["remote buttons", "remote control", "controller", "gamepad", "remote"]))
            _action(context, Icons.gamepad_outlined, "Botones del mando",
              "Asigna botones del mando a tus aplicaciones",
              () => Navigator.of(context).pushNamed(ButtonMappingPanelPage.routeName)),
          if (_searchQuery.isEmpty ||
              _matches("Formato de 24 horas", "Muestra la hora en formato 00:00", ["24 hour format", "time format", "clock"]) ||
              _matches("Animación de selección", "Anima el resaltado de las tarjetas de aplicaciones", ["selection animation", "highlight animation", "focus animation"]) ||
              _matches("Desactivar Liquid Glass en iconos", "Activa esta opción para volver a los iconos originales", ["disable liquid glass", "app icons", "glass icons", "original icons"]))
            _heading(context, "Apariencia"),
          if (_matches("Formato de 24 horas", "Muestra la hora en formato 00:00", ["24 hour format", "time format", "clock"]))
            Card(
            child: SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
              secondary: const Icon(Icons.schedule),
              value: settingsService.use24HourTimeFormat,
              onChanged: settingsService.setUse24HourTimeFormat,
              title: const Text("Formato de 24 horas"),
              subtitle: const Text("Muestra la hora en formato 00:00"),
              dense: true,
            ),
          ),
          if (_matches("Animación de selección", "Anima el resaltado de las tarjetas de aplicaciones", ["selection animation", "highlight animation", "focus animation"]))
            Card(
            child: SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
              secondary: const Icon(Icons.auto_awesome),
              value: settingsService.appHighlightAnimationEnabled,
              onChanged: settingsService.setAppHighlightAnimationEnabled,
              title: const Text("Animación de selección"),
              subtitle: const Text("Anima el resaltado de las tarjetas de aplicaciones"),
              dense: true,
            ),
          ),
          if (_matches("Desactivar Liquid Glass en iconos", "Activa esta opción para volver a los iconos originales", ["disable liquid glass", "app icons", "glass icons", "original icons"]))
            Card(
            child: SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
              secondary: const Icon(Icons.blur_off),
              value: settingsService.removeAppIconLiquidGlass,
              onChanged: settingsService.setRemoveAppIconLiquidGlass,
              title: const Text("Desactivar Liquid Glass en iconos"),
              subtitle: const Text("Activa esta opción para volver a los iconos originales"),
              dense: true,
            ),
          ),
          if (_searchQuery.isEmpty ||
              _matches("Guardar ajustes", "Guarda tus preferencias y categorías en Descargas", ["backup", "back up", "save settings", "export settings"]) ||
              _matches("Restaurar ajustes", "Recupera una copia de seguridad anterior", ["restore", "restore settings", "import settings"]))
            _heading(context, "Copia de seguridad"),
          if (_matches("Guardar ajustes", "Guarda tus preferencias y categorías en Descargas", ["backup", "back up", "save settings", "export settings"]))
            _action(context, Icons.backup_outlined, "Guardar ajustes",
              "Guarda tus preferencias y categorías en Descargas",
              () => _backup(context)),
          if (_matches("Restaurar ajustes", "Recupera una copia de seguridad anterior", ["restore", "restore settings", "import settings"]))
            _action(context, Icons.restore_outlined, "Restaurar ajustes",
              "Recupera una copia de seguridad anterior",
              () => _restore(context)),
          if (_searchQuery.isNotEmpty &&
              ![
                _matches("Entradas de TV", "Configura los accesos a HDMI y otras entradas", ["tv inputs", "hdmi inputs", "inputs"]),
                _matches("Botón Inicio", "Configura Nova como destino del botón Inicio", ["home button", "home key", "launcher button"]),
                _matches("Botones del mando", "Asigna botones del mando a tus aplicaciones", ["remote buttons", "remote control", "controller", "gamepad", "remote"]),
                _matches("Formato de 24 horas", "Muestra la hora en formato 00:00", ["24 hour format", "time format", "clock"]),
                _matches("Animación de selección", "Anima el resaltado de las tarjetas de aplicaciones", ["selection animation", "highlight animation", "focus animation"]),
                _matches("Desactivar Liquid Glass en iconos", "Activa esta opción para volver a los iconos originales", ["disable liquid glass", "app icons", "glass icons", "original icons"]),
                _matches("Guardar ajustes", "Guarda tus preferencias y categorías en Descargas", ["backup", "back up", "save settings", "export settings"]),
                _matches("Restaurar ajustes", "Recupera una copia de seguridad anterior", ["restore", "restore settings", "import settings"]),
              ].any((matches) => matches))
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Text("No se encontraron ajustes"),
            ),
        ],
      ),
    ),
  );

  Future<void> _backup(BuildContext context) async {
    final backupService = context.read<SettingsBackupService>();
    if (!await _ensureStorageAvailable(context, backupService)) { return; }
    if (!context.mounted) { return; }
    final confirmed = await _showBackupConfirmationDialog(context);
    if (confirmed != true || !context.mounted) { return; }
    try {
      await backupService.exportSettings();
      if (context.mounted) { await _showResultDialog(context, "Copia guardada",
        "Los ajustes se han guardado en Descargas/${SettingsBackupService.backupFileName}."); }
    } on BackupException catch (e) {
      if (context.mounted) { await _showResultDialog(context, "Error al guardar", e.toString()); }
    }
  }

  Future<bool?> _showBackupConfirmationDialog(BuildContext context) =>
    showDialog<bool>(context: context, builder: (context) => AlertDialog(
      title: const Text("¿Guardar una copia?"),
      content: Text("Se sobrescribirá la copia anterior en Descargas/${SettingsBackupService.backupFileName}."),
      actions: [
        TextButton(autofocus: true, onPressed: () => Navigator.of(context).pop(false), child: const Text("Cancelar")),
        TextButton(onPressed: () => Navigator.of(context).pop(true), child: const Text("Guardar")),
      ],
    ));

  Future<void> _restore(BuildContext context) async {
    final backupService = context.read<SettingsBackupService>();
    if (!await _ensureStorageAvailable(context, backupService)) { return; }
    if (!context.mounted) { return; }
    final confirmed = await showDialog<bool>(context: context, builder: (context) => AlertDialog(
      title: const Text("¿Restaurar los ajustes?"),
      content: Text("Se reemplazarán los ajustes, categorías, asignaciones del mando y fondo por la copia de Descargas/${SettingsBackupService.backupFileName}."),
      actions: [
        TextButton(autofocus: true, onPressed: () => Navigator.of(context).pop(false), child: const Text("Cancelar")),
        TextButton(onPressed: () => Navigator.of(context).pop(true), child: const Text("Restaurar")),
      ],
    ));
    if (confirmed != true || !context.mounted) { return; }
    try {
      await backupService.importSettings();
      if (context.mounted) { await _showResultDialog(context, "Restauración completada", "Se han recuperado tus ajustes."); }
    } on BackupException catch (e) {
      if (context.mounted) { await _showResultDialog(context, "Error al restaurar", e.toString()); }
    }
  }

  Future<bool> _ensureStorageAvailable(BuildContext context, SettingsBackupService service) async {
    if (await service.isStorageAvailable()) { return true; }
    if (!context.mounted) { return false; }
    final storageSupported = await service.isStorageSupported();
    if (!context.mounted) {
      return false;
    }
    if (!storageSupported) {
      await _showResultDialog(
        context,
        "Función no compatible",
        "Las copias de seguridad necesitan Android 11 o posterior.",
      );
      return false;
    }
    final opened = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Permiso de almacenamiento necesario"),
        content: const Text("Nova necesita permiso para leer y guardar la copia en Descargas."),
        actions: [
          TextButton(
            autofocus: true,
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text("Cancelar"),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text("Abrir ajustes"),
          ),
        ],
      ),
    );
    if (opened == true) {
      final permissionSettingsOpened =
          await service.openStoragePermissionSettings();
      if (!context.mounted) {
        return false;
      }
      if (!permissionSettingsOpened) {
        await _showResultDialog(
          context,
          "No se pudieron abrir los ajustes",
          "Concede el permiso de acceso a todos los archivos desde los ajustes de Android.",
        );
      }
    }
    return false;
  }

  Future<void> _showResultDialog(BuildContext context, String title, String message) =>
    showDialog<void>(context: context, builder: (context) => AlertDialog(
      title: Text(title), content: Text(message),
      actions: [TextButton(autofocus: true, onPressed: () => Navigator.of(context).pop(), child: const Text("Aceptar"))],
    ));
}
