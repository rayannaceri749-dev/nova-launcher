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
import 'package:flauncher/widgets/settings/applications_panel_page.dart';
import 'package:flauncher/widgets/settings/categories_panel_page.dart';
import 'package:flauncher/widgets/settings/flauncher_about_dialog.dart';
import 'package:flauncher/widgets/settings/pitchfork_settings_panel_page.dart';
import 'package:flauncher/widgets/settings/wallpaper_panel_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

class SettingsPanelPage extends StatelessWidget {
  static const String routeName = "settings_panel";

  Widget _section(BuildContext context, String title, IconData icon) => Padding(
    padding: const EdgeInsets.only(left: 12, top: 14, bottom: 6),
    child: Row(
      children: [
        Icon(icon, size: 16, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 8),
        Text(title.toUpperCase(),
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            letterSpacing: 1.1, fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );

  Widget _entry(BuildContext context, IconData icon, String title,
      String subtitle, VoidCallback onTap) => Card(
    margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
    clipBehavior: Clip.antiAlias,
    child: ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
      leading: Container(
        width: 38, height: 38,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: Theme.of(context).colorScheme.primary),
      ),
      title: Text(title, style: Theme.of(context).textTheme.bodyMedium),
      subtitle: Text(subtitle, style: Theme.of(context).textTheme.bodySmall,
        maxLines: 2, overflow: TextOverflow.ellipsis),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    ),
  );

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(10, 8, 10, 18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Theme.of(context).colorScheme.primary.withValues(alpha: 0.30),
                Theme.of(context).colorScheme.secondary.withValues(alpha: 0.12),
              ],
              begin: Alignment.topLeft, end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.28),
            ),
          ),
          child: Row(
            children: [
              Image.asset("assets/logo.png", width: 44, height: 44),
              const SizedBox(width: 12),
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Nova Launcher",
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    )),
                  Text("Personaliza tu experiencia en Android TV",
                    style: Theme.of(context).textTheme.bodySmall),
                ],
              )),
            ],
          ),
        ),
        _section(context, "Personalización", Icons.palette_outlined),
        _entry(context, Icons.apps, "Aplicaciones",
          "Gestiona las aplicaciones visibles y ocultas",
          () => Navigator.of(context).pushNamed(ApplicationsPanelPage.routeName)),
        _entry(context, Icons.category_outlined, "Categorías",
          "Organiza tus aplicaciones por secciones",
          () => Navigator.of(context).pushNamed(CategoriesPanelPage.routeName)),
        _entry(context, Icons.wallpaper_outlined, "Fondo de pantalla",
          "Elige una fotografía, un color o un gradiente",
          () => Navigator.of(context).pushNamed(WallpaperPanelPage.routeName)),
        _section(context, "Sistema", Icons.settings_outlined),
        _entry(context, Icons.android, "Ajustes de Android",
          "Abre la configuración del dispositivo",
          () => context.read<AppsService>().openSettings()),
        _entry(context, Icons.tune, "Ajustes de Nova",
          "Mando, entradas de TV, apariencia y copias de seguridad",
          () => Navigator.of(context).pushNamed(PitchforkSettingsPanelPage.routeName)),
        _section(context, "Información", Icons.info_outline),
        _entry(context, Icons.info_outline, "Acerca de Nova Launcher",
          "Versión, créditos y licencia de código abierto",
          () => showDialog(
            context: context,
            builder: (_) => FutureBuilder<PackageInfo>(
              future: PackageInfo.fromPlatform(),
              builder: (context, snapshot) =>
                snapshot.connectionState == ConnectionState.done && snapshot.hasData
                  ? FLauncherAboutDialog(packageInfo: snapshot.data!)
                  : const Center(child: CircularProgressIndicator()),
            ),
          )),
      ],
    ),
  );
}
