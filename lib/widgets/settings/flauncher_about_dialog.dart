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

import 'package:flauncher/widgets/settings/app_log_dialog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

class FLauncherAboutDialog extends StatelessWidget {
  final PackageInfo packageInfo;

  const FLauncherAboutDialog({super.key, required this.packageInfo});

  @override
  Widget build(BuildContext context) {
    final textStyle = Theme.of(context).textTheme.bodyMedium!;
    final underlined = textStyle.copyWith(decoration: TextDecoration.underline);
    final mutedStyle = Theme.of(context).textTheme.bodySmall?.copyWith(
      color: Theme.of(context).textTheme.bodySmall?.color?.withValues(alpha: 0.6),
    );
    return AboutDialog(
      applicationName: "Nova Launcher",
      applicationIcon: Image.asset("assets/logo.png", height: 72),
      children: [
        Text("${packageInfo.version} (${packageInfo.buildNumber})", style: mutedStyle),
        const SizedBox(height: 8),
        Text("Creado por Rayan Fetiti Naceri", style: textStyle.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Text("© 2021 Étienne Fesser\n© 2026 Yoram van de Velde", style: mutedStyle),
        const SizedBox(height: 24),
        RichText(text: TextSpan(style: textStyle, children: [
          const TextSpan(text: "Nova Launcher es un launcher de código abierto para Android TV.\nInformación del proyecto base y su código fuente: "),
          TextSpan(text: "https://github.com/yoramvandevelde/pitchforklauncher", style: underlined),
          const TextSpan(text: ".\n\nNova Launcher conserva las atribuciones del proyecto PitchforkLauncher y de FLauncher, creado por Étienne Fesser. Gracias a sus autores por el trabajo y la base del proyecto.\nProyecto original: "),
          TextSpan(text: "https://gitlab.com/flauncher/flauncher", style: underlined),
          const TextSpan(text: ".\n\n"),
          const TextSpan(text: "Licencia: GNU General Public License v3.0 (GPL-3.0)."),
        ])),
        const SizedBox(height: 8),
        Align(alignment: Alignment.centerLeft, child: TextButton(
          onPressed: () => showDialog<void>(context: context, builder: (_) => const AppLogDialog()),
          child: const Text("Ver registros"),
        )),
      ],
    );
  }
}
