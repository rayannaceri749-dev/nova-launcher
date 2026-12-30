/*
 * Nova Launcher
 * Copyright (C) 2021  Étienne Fesser
 * Copyright (C) 2026  Yoram van de Velde
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 */

import 'package:flauncher/database.dart';
import 'package:flauncher/providers/apps_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// A translucent, searchable view of every installed application known to
/// AppsService. The service notifies listeners when Android reports package
/// additions, removals, or updates, so the grid stays current while it is open.
class NovaAppDrawer extends StatefulWidget {
  const NovaAppDrawer({super.key});

  @override
  State<NovaAppDrawer> createState() => _NovaAppDrawerState();
}

class _NovaAppDrawerState extends State<NovaAppDrawer> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Consumer<AppsService>(
    builder: (context, appsService, _) {
      final applications = appsService.applications.toList()
        ..sort((first, second) {
          final nameOrder = first.name.toLowerCase().compareTo(
            second.name.toLowerCase(),
          );
          return nameOrder != 0
              ? nameOrder
              : first.packageName.compareTo(second.packageName);
        });

      final query = _searchController.text.trim().toLowerCase();
      final filteredApplications = applications.where((application) {
        if (query.isEmpty) {
          return true;
        }
        return application.name.toLowerCase().contains(query) ||
            application.packageName.toLowerCase().contains(query);
      }).toList(growable: false);

      return SafeArea(
        child: Center(
          child: FractionallySizedBox(
            widthFactor: 0.94,
            heightFactor: 0.90,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xE51A4566), Color(0xDE071B2E)],
                ),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.32),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.34),
                    blurRadius: 28,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(27),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 18, 24, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Todas las aplicaciones',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  [
                                    'ORDENADAS DE A A Z',
                                    filteredApplications.length.toString(),
                                    'apps',
                                  ].join(' · '),
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelSmall
                                      ?.copyWith(
                                        color: Colors.white.withValues(
                                          alpha: 0.72,
                                        ),
                                        letterSpacing: 1.1,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Cerrar Nova Apps',
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(
                              Icons.close_rounded,
                              color: Colors.white,
                              size: 26,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _searchController,
                        textInputAction: TextInputAction.search,
                        onChanged: (_) => setState(() {}),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Buscar aplicaciones...',
                          hintStyle: TextStyle(
                            color: Colors.white.withValues(alpha: 0.62),
                          ),
                          prefixIcon: Icon(
                            Icons.search_rounded,
                            color: Colors.white.withValues(alpha: 0.86),
                          ),
                          suffixIcon: _searchController.text.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: 'Borrar búsqueda',
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() {});
                                  },
                                  icon: const Icon(
                                    Icons.close_rounded,
                                    color: Colors.white70,
                                  ),
                                ),
                          filled: true,
                          fillColor: Colors.black.withValues(alpha: 0.20),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 16,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: BorderSide(
                              color: Colors.white.withValues(alpha: 0.18),
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: BorderSide(
                              color: Colors.white.withValues(alpha: 0.18),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: const BorderSide(
                              color: Colors.white,
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: filteredApplications.isEmpty
                            ? Center(
                                child: Text(
                                  query.isEmpty
                                      ? 'No hay aplicaciones instaladas'
                                      : 'No se encontraron aplicaciones',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.82),
                                    fontSize: 16,
                                  ),
                                ),
                              )
                            : LayoutBuilder(
                                builder: (context, constraints) {
                                  final columns = (constraints.maxWidth / 138)
                                      .floor()
                                      .clamp(4, 8)
                                      .toInt();
                                  return FocusTraversalGroup(
                                    policy: ReadingOrderTraversalPolicy(),
                                    child: GridView.builder(
                                      primary: false,
                                      padding: const EdgeInsets.fromLTRB(
                                        2,
                                        10,
                                        2,
                                        18,
                                      ),
                                      gridDelegate:
                                          SliverGridDelegateWithFixedCrossAxisCount(
                                            crossAxisCount: columns,
                                            childAspectRatio: 0.96,
                                            crossAxisSpacing: 12,
                                            mainAxisSpacing: 12,
                                          ),
                                      itemCount: filteredApplications.length,
                                      itemBuilder: (context, index) =>
                                          _NovaAppDrawerTile(
                                            key: ValueKey(
                                              'nova-app-' +
                                                  filteredApplications[index]
                                                      .packageName,
                                            ),
                                            application:
                                                filteredApplications[index],
                                            autofocus: index == 0,
                                          ),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _NovaAppDrawerTile extends StatefulWidget {
  final App application;
  final bool autofocus;

  const _NovaAppDrawerTile({
    super.key,
    required this.application,
    required this.autofocus,
  });

  @override
  State<_NovaAppDrawerTile> createState() => _NovaAppDrawerTileState();
}

class _NovaAppDrawerTileState extends State<_NovaAppDrawerTile> {
  late final FocusNode _focusNode;
  bool _hasFocus = false;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode(
      debugLabel: 'nova-app-' + widget.application.packageName,
    );
    _focusNode.addListener(_handleFocusChange);
  }

  void _handleFocusChange() {
    if (mounted && _hasFocus != _focusNode.hasFocus) {
      setState(() => _hasFocus = _focusNode.hasFocus);
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChange);
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _launch(BuildContext context) async {
    final appsService = context.read<AppsService>();
    Navigator.of(context).pop();
    await appsService.launchApp(widget.application);
  }

  @override
  Widget build(BuildContext context) => Tooltip(
    message: widget.application.name,
    child: Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        key: ValueKey('nova-app-' + widget.application.packageName),
        focusNode: _focusNode,
        autofocus: widget.autofocus,
        canRequestFocus: true,
        borderRadius: BorderRadius.circular(18),
        focusColor: Colors.transparent,
        onTap: () => _launch(context),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 130),
          curve: Curves.easeOut,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            color: _hasFocus
                ? const Color(0x664A9DDF)
                : const Color(0x241B5A87),
            border: Border.all(
              color: _hasFocus
                  ? Colors.white
                  : Colors.white.withValues(alpha: 0.14),
              width: _hasFocus ? 2.5 : 1,
            ),
            boxShadow: _hasFocus
                ? [
                    BoxShadow(
                      color: const Color(0x884A9DDF),
                      blurRadius: 16,
                      spreadRadius: 1,
                    ),
                  ]
                : const [],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 72,
                height: 72,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(17),
                  color: const Color(0x552B83C6),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.18),
                  ),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0x663B91D1), Color(0x22245A87)],
                  ),
                ),
                child: widget.application.icon == null
                    ? const Icon(
                        Icons.apps_rounded,
                        color: Colors.white,
                        size: 42,
                      )
                    : Image.memory(
                        widget.application.icon!,
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.low,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(
                              Icons.apps_rounded,
                              color: Colors.white,
                              size: 42,
                            ),
                      ),
              ),
              const SizedBox(height: 9),
              Expanded(
                child: Center(
                  child: Text(
                    widget.application.name,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
