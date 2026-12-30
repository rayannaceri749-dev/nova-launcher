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

import 'package:flauncher/database.dart';
import 'package:flauncher/flauncher.dart';
import 'package:flauncher/gradients.dart';
import 'package:flauncher/providers/apps_service.dart';
import 'package:flauncher/providers/settings_service.dart';
import 'package:flauncher/providers/wallpaper_service.dart';
import 'package:flauncher/widgets/add_to_category_dialog.dart';
import 'package:flauncher/widgets/application_info_panel.dart';
import 'package:flauncher/widgets/apps_grid.dart';
import 'package:flauncher/widgets/category_row.dart';
import 'package:flauncher/widgets/settings/settings_panel_page.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mockito/mockito.dart';
import 'package:provider/provider.dart';
import 'package:transparent_image/transparent_image.dart';

import 'helpers.dart';
import 'mocks.dart';
import 'mocks.mocks.dart';

void main() {
  setUpAll(() async {
    final binding = TestWidgetsFlutterBinding.ensureInitialized();
    binding.platformDispatcher.implicitView!.physicalSize = Size(1280, 720);
    binding.platformDispatcher.implicitView!.devicePixelRatio = 1.0;
    // Scale-down the font size because the font 'Ahem' used when running tests is much wider than Roboto
    binding.platformDispatcher.textScaleFactorTestValue = 0.8;
  });

  testWidgets("Home page shows categories with apps", (tester) async {
    final wallpaperService = MockWallpaperService();
    final appsService = MockAppsService();
    final settingsService = MockSettingsService();
    when(appsService.initialized).thenReturn(true);
    when(wallpaperService.wallpaperBytes).thenReturn(null);
    when(wallpaperService.gradient).thenReturn(FLauncherGradients.greatWhale);
    final favoritesCategory = fakeCategory(
      name: "Favorites",
      order: 0,
      type: CategoryType.row,
    );
    final applicationsCategory = fakeCategory(name: "Applications", order: 1);
    when(appsService.categoriesWithApps).thenReturn([
      CategoryWithApps(favoritesCategory, [
        fakeApp(
          packageName: "io.sifft.pitchforklauncher.1",
          name: "FLauncher 1",
          version: "1.0.0",
          banner: kTransparentImage,
          icon: null,
        ),
      ]),
      CategoryWithApps(applicationsCategory, [
        fakeApp(
          packageName: "io.sifft.pitchforklauncher.2",
          name: "FLauncher 2",
          version: "2.0.0",
          banner: kTransparentImage,
          icon: null,
        ),
      ]),
    ]);
    when(settingsService.use24HourTimeFormat).thenReturn(false);
    when(settingsService.appHighlightAnimationEnabled).thenReturn(true);

    await _pumpWidgetWithProviders(
      tester,
      wallpaperService,
      appsService,
      settingsService,
    );

    expect(find.text("Applications"), findsOneWidget);
    expect(find.text("Favorites"), findsOneWidget);
    expect(find.byType(AppsGrid), findsOneWidget);
    expect(
      find.byKey(
        Key("${applicationsCategory.id}-io.sifft.pitchforklauncher.2"),
      ),
      findsOneWidget,
    );
    expect(find.byType(CategoryRow), findsOneWidget);
    expect(
      find.byKey(Key("${favoritesCategory.id}-io.sifft.pitchforklauncher.1")),
      findsOneWidget,
    );
    expect(tester.widget(find.byKey(Key("background"))), isA<Container>());
  });

  testWidgets("Home page shows category empty-state", (tester) async {
    final wallpaperService = MockWallpaperService();
    final appsService = MockAppsService();
    final settingsService = MockSettingsService();
    when(appsService.initialized).thenReturn(true);
    when(wallpaperService.wallpaperBytes).thenReturn(null);
    when(wallpaperService.gradient).thenReturn(FLauncherGradients.greatWhale);
    final applicationsCategory = fakeCategory(
      name: "Applications",
      order: 0,
      type: CategoryType.grid,
    );
    final favoritesCategory = fakeCategory(
      name: "Favorites",
      order: 1,
      type: CategoryType.row,
    );
    when(appsService.categoriesWithApps).thenReturn([
      CategoryWithApps(applicationsCategory, []),
      CategoryWithApps(favoritesCategory, []),
    ]);
    when(settingsService.use24HourTimeFormat).thenReturn(false);

    await _pumpWidgetWithProviders(
      tester,
      wallpaperService,
      appsService,
      settingsService,
    );

    expect(find.text("Applications"), findsOneWidget);
    expect(find.text("Favorites"), findsOneWidget);
    expect(find.byType(CategoryRow), findsOneWidget);
    expect(find.byType(AppsGrid), findsOneWidget);
    expect(find.text("This category is empty."), findsNWidgets(2));
  });

  testWidgets("Home page displays background image", (tester) async {
    final wallpaperService = MockWallpaperService();
    final appsService = MockAppsService();
    final settingsService = MockSettingsService();
    when(appsService.initialized).thenReturn(true);
    when(appsService.categoriesWithApps).thenReturn([]);
    when(wallpaperService.wallpaperBytes).thenReturn(kTransparentImage);
    when(wallpaperService.gradient).thenReturn(FLauncherGradients.greatWhale);
    when(settingsService.use24HourTimeFormat).thenReturn(false);

    await _pumpWidgetWithProviders(
      tester,
      wallpaperService,
      appsService,
      settingsService,
    );

    expect(tester.widget(find.byKey(Key("background"))), isA<Image>());
  });

  testWidgets("Home page displays background gradient", (tester) async {
    final wallpaperService = MockWallpaperService();
    final appsService = MockAppsService();
    final settingsService = MockSettingsService();
    when(appsService.initialized).thenReturn(true);
    when(appsService.categoriesWithApps).thenReturn([]);
    when(wallpaperService.wallpaperBytes).thenReturn(null);
    when(wallpaperService.gradient).thenReturn(FLauncherGradients.greatWhale);
    when(settingsService.use24HourTimeFormat).thenReturn(false);

    await _pumpWidgetWithProviders(
      tester,
      wallpaperService,
      appsService,
      settingsService,
    );

    expect(tester.widget(find.byKey(Key("background"))), isA<Container>());
  });

  testWidgets("Pressing select on settings icon opens SettingsPanel", (
    tester,
  ) async {
    final wallpaperService = MockWallpaperService();
    final appsService = MockAppsService();
    final settingsService = MockSettingsService();
    when(appsService.initialized).thenReturn(true);
    when(wallpaperService.wallpaperBytes).thenReturn(null);
    when(wallpaperService.gradient).thenReturn(FLauncherGradients.greatWhale);
    when(appsService.categoriesWithApps).thenReturn([
      CategoryWithApps(fakeCategory(name: "Favorites", order: 0), []),
      CategoryWithApps(fakeCategory(name: "Applications", order: 1), []),
    ]);
    when(appsService.applications).thenReturn([]);
    when(settingsService.use24HourTimeFormat).thenReturn(false);
    when(settingsService.appHighlightAnimationEnabled).thenReturn(true);
    await _pumpWidgetWithProviders(
      tester,
      wallpaperService,
      appsService,
      settingsService,
    );

    // Focus the existing Nova settings action, then verify the TV remote's
    // OK/Select key opens the panel. D-pad traversal is covered separately below.
    final settingsIcon = find.byIcon(Icons.settings_outlined);
    final settingsButton = find.ancestor(
      of: settingsIcon,
      matching: find.byType(InkWell),
    );
    expect(settingsButton, findsOneWidget);
    final settingsFocusNode = tester
        .widget<InkWell>(settingsButton)
        .focusNode!;
    settingsFocusNode.requestFocus();
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pump();

    expect(find.byType(SettingsPanelPage), findsOneWidget);
  });

  testWidgets("Nova Apps opens a searchable alphabetical app drawer", (
    tester,
  ) async {
    final wallpaperService = MockWallpaperService();
    final appsService = MockAppsService();
    final settingsService = MockSettingsService();
    final alpha = fakeApp(
      packageName: "com.example.alpha",
      name: "Alpha",
    );
    final beta = fakeApp(
      packageName: "com.example.beta",
      name: "Beta",
    );
    final zeta = fakeApp(
      packageName: "com.example.zeta",
      name: "Zeta",
    );

    when(appsService.initialized).thenReturn(true);
    when(appsService.categoriesWithApps).thenReturn([]);
    when(appsService.applications).thenReturn([zeta, beta, alpha]);
    when(wallpaperService.wallpaperBytes).thenReturn(null);
    when(wallpaperService.gradient).thenReturn(FLauncherGradients.greatWhale);
    when(settingsService.use24HourTimeFormat).thenReturn(false);
    when(settingsService.appHighlightAnimationEnabled).thenReturn(true);
    when(appsService.launchApp(beta)).thenAnswer((_) async {});

    await _pumpWidgetWithProviders(
      tester,
      wallpaperService,
      appsService,
      settingsService,
    );

    await tester.tap(find.byTooltip("Nova Apps"));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text("Todas las aplicaciones"), findsOneWidget);
    expect(find.text("Alpha"), findsOneWidget);
    expect(find.text("Beta"), findsOneWidget);
    expect(find.text("Zeta"), findsOneWidget);
    expect(
      tester.getTopLeft(find.text("Alpha")).dx,
      lessThan(tester.getTopLeft(find.text("Beta")).dx),
    );
    expect(
      tester.getTopLeft(find.text("Beta")).dx,
      lessThan(tester.getTopLeft(find.text("Zeta")).dx),
    );

    await tester.enterText(find.byType(TextField), "bet");
    await tester.pump();
    expect(find.text("Alpha"), findsNothing);
    expect(find.text("Beta"), findsOneWidget);
    expect(find.text("Zeta"), findsNothing);

    await tester.tap(find.text("Beta"));
    await tester.pump(const Duration(milliseconds: 300));
    verify(appsService.launchApp(beta)).called(1);
    expect(find.text("Todas las aplicaciones"), findsNothing);
  });

  testWidgets("Pressing select on app opens ApplicationInfoPanel", (
    tester,
  ) async {
    final wallpaperService = MockWallpaperService();
    final appsService = MockAppsService();
    final settingsService = MockSettingsService();
    when(appsService.initialized).thenReturn(true);
    when(wallpaperService.wallpaperBytes).thenReturn(null);
    when(wallpaperService.gradient).thenReturn(FLauncherGradients.greatWhale);
    when(settingsService.use24HourTimeFormat).thenReturn(false);
    when(settingsService.appHighlightAnimationEnabled).thenReturn(true);
    final app = fakeApp(
      packageName: "io.sifft.pitchforklauncher",
      name: "FLauncher",
      version: "1.0.0",
      banner: kTransparentImage,
      icon: kTransparentImage,
    );
    when(appsService.categoriesWithApps).thenReturn([
      CategoryWithApps(fakeCategory(name: "Favorites", order: 0), []),
      CategoryWithApps(fakeCategory(name: "Applications", order: 1), [app]),
    ]);
    await _pumpWidgetWithProviders(
      tester,
      wallpaperService,
      appsService,
      settingsService,
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pump();

    verify(appsService.launchApp(app));
  });

  testWidgets("Long pressing on app opens ApplicationInfoPanel", (
    tester,
  ) async {
    final wallpaperService = MockWallpaperService();
    final appsService = MockAppsService();
    final settingsService = MockSettingsService();
    when(appsService.initialized).thenReturn(true);
    when(wallpaperService.wallpaperBytes).thenReturn(null);
    when(wallpaperService.gradient).thenReturn(FLauncherGradients.greatWhale);
    when(settingsService.use24HourTimeFormat).thenReturn(false);
    when(settingsService.appHighlightAnimationEnabled).thenReturn(true);
    final applicationsCategory = fakeCategory(name: "Applications", order: 1);
    when(appsService.categoriesWithApps).thenReturn([
      CategoryWithApps(fakeCategory(name: "Favorites", order: 0), []),
      CategoryWithApps(applicationsCategory, [
        fakeApp(
          packageName: "io.sifft.pitchforklauncher",
          name: "FLauncher",
          version: "1.0.0",
          banner: kTransparentImage,
          icon: kTransparentImage,
        ),
      ]),
    ]);
    await _pumpWidgetWithProviders(
      tester,
      wallpaperService,
      appsService,
      settingsService,
    );

    await tester.longPress(
      find.byKey(Key("${applicationsCategory.id}-io.sifft.pitchforklauncher")),
    );
    await tester.pump();

    expect(find.byType(ApplicationInfoPanel), findsOneWidget);
  });

  testWidgets(
    "'Move to...' opens AddToCategoryDialog and moves the app to the chosen category",
    (tester) async {
      final wallpaperService = MockWallpaperService();
      final appsService = MockAppsService();
      final settingsService = MockSettingsService();
      when(appsService.initialized).thenReturn(true);
      when(wallpaperService.wallpaperBytes).thenReturn(null);
      when(wallpaperService.gradient).thenReturn(FLauncherGradients.greatWhale);
      when(settingsService.use24HourTimeFormat).thenReturn(false);
      when(settingsService.appHighlightAnimationEnabled).thenReturn(true);
      final sourceCategory = fakeCategory(name: "Applications", order: 1);
      final targetCategory = fakeCategory(name: "Favorites", order: 0);
      final app = fakeApp(
        packageName: "io.sifft.pitchforklauncher",
        name: "FLauncher",
        version: "1.0.0",
        banner: kTransparentImage,
        icon: kTransparentImage,
      );
      when(appsService.categoriesWithApps).thenReturn([
        CategoryWithApps(targetCategory, []),
        CategoryWithApps(sourceCategory, [app]),
      ]);
      await _pumpWidgetWithProviders(
        tester,
        wallpaperService,
        appsService,
        settingsService,
      );

      await tester.longPress(
        find.byKey(Key("${sourceCategory.id}-io.sifft.pitchforklauncher")),
      );
      await tester.pump();
      // Open, Reorder (default fakeCategory sort is manual), Hide, Move to...
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();

      expect(find.byType(AddToCategoryDialog), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.byType(AddToCategoryDialog),
          matching: find.text("Favorites"),
        ),
      );
      await tester.pump();

      verify(appsService.moveToCategory(app, sourceCategory, targetCategory));
    },
  );

  testWidgets("AppCard moves in grid", (tester) async {
    final wallpaperService = MockWallpaperService();
    final appsService = MockAppsService();
    final settingsService = MockSettingsService();
    when(appsService.initialized).thenReturn(true);
    when(wallpaperService.wallpaperBytes).thenReturn(null);
    when(wallpaperService.gradient).thenReturn(FLauncherGradients.greatWhale);
    when(settingsService.use24HourTimeFormat).thenReturn(false);
    when(settingsService.appHighlightAnimationEnabled).thenReturn(true);
    final applicationsCategory = fakeCategory(
      name: "Applications",
      order: 1,
      type: CategoryType.grid,
    );
    when(appsService.categoriesWithApps).thenReturn([
      CategoryWithApps(fakeCategory(name: "Favorites", order: 0), []),
      CategoryWithApps(applicationsCategory, [
        fakeApp(
          packageName: "io.sifft.pitchforklauncher",
          name: "FLauncher",
          version: "1.0.0",
          banner: kTransparentImage,
          icon: kTransparentImage,
        ),
        fakeApp(
          packageName: "io.sifft.pitchforklauncher.2",
          name: "FLauncher 2",
          version: "1.0.0",
          banner: kTransparentImage,
          icon: kTransparentImage,
        ),
      ]),
    ]);
    await _pumpWidgetWithProviders(
      tester,
      wallpaperService,
      appsService,
      settingsService,
    );

    await tester.longPress(
      find.byKey(Key("${applicationsCategory.id}-io.sifft.pitchforklauncher")),
    );
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    verify(appsService.reorderApplication(applicationsCategory, 0, 1));
    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pump();
    verify(appsService.saveOrderInCategory(applicationsCategory));
  });

  testWidgets("AppCard moves in row", (tester) async {
    final wallpaperService = MockWallpaperService();
    final appsService = MockAppsService();
    final settingsService = MockSettingsService();
    when(appsService.initialized).thenReturn(true);
    when(wallpaperService.wallpaperBytes).thenReturn(null);
    when(wallpaperService.gradient).thenReturn(FLauncherGradients.greatWhale);
    when(settingsService.use24HourTimeFormat).thenReturn(false);
    when(settingsService.appHighlightAnimationEnabled).thenReturn(true);
    final applicationsCategory = fakeCategory(
      name: "Applications",
      order: 1,
      type: CategoryType.row,
    );
    when(appsService.categoriesWithApps).thenReturn([
      CategoryWithApps(fakeCategory(name: "Favorites", order: 0), []),
      CategoryWithApps(applicationsCategory, [
        fakeApp(
          packageName: "io.sifft.pitchforklauncher",
          name: "FLauncher",
          version: "1.0.0",
          banner: kTransparentImage,
          icon: kTransparentImage,
        ),
        fakeApp(
          packageName: "io.sifft.pitchforklauncher.2",
          name: "FLauncher 2",
          version: "1.0.0",
          banner: kTransparentImage,
          icon: kTransparentImage,
        ),
      ]),
    ]);
    await _pumpWidgetWithProviders(
      tester,
      wallpaperService,
      appsService,
      settingsService,
    );

    await tester.longPress(
      find.byKey(Key("${applicationsCategory.id}-io.sifft.pitchforklauncher")),
    );
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    verify(appsService.reorderApplication(applicationsCategory, 0, 1));
    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pump();
    verify(appsService.saveOrderInCategory(applicationsCategory));
  });

  testWidgets("Moving down does not skip row", (tester) async {
    // given
    final appsService = MockAppsService();
    final wallpaperService = MockWallpaperService();
    final settingsService = MockSettingsService();

    when(appsService.initialized).thenReturn(true);
    when(wallpaperService.wallpaperBytes).thenReturn(null);
    when(wallpaperService.gradient).thenReturn(FLauncherGradients.greatWhale);
    when(settingsService.use24HourTimeFormat).thenReturn(false);
    when(settingsService.appHighlightAnimationEnabled).thenReturn(true);

    /*
     * we are creating 3 rows like the following:
     * ▭ ▭ ▭
     * ▭ ▭
     * ▭ ▭ ▭
     */
    when(appsService.categoriesWithApps).thenReturn([
      CategoryWithApps(fakeCategory(name: "tv", order: 0), [
        fakeApp(
          packageName: "me.efesser.tv1",
          name: "tv 1",
          version: "1.0.0",
          banner: kTransparentImage,
          icon: kTransparentImage,
        ),
        fakeApp(
          packageName: "me.efesser.tv2",
          name: "tv 2",
          version: "1.0.0",
          banner: kTransparentImage,
          icon: kTransparentImage,
        ),
        fakeApp(
          packageName: "me.efesser.tv3",
          name: "tv 3",
          version: "1.0.0",
          banner: kTransparentImage,
          icon: kTransparentImage,
        ),
      ]),
      CategoryWithApps(fakeCategory(name: "music", order: 1), [
        fakeApp(
          packageName: "me.efesser.music1",
          name: "music 1",
          version: "1.0.0",
          banner: kTransparentImage,
          icon: kTransparentImage,
        ),
        fakeApp(
          packageName: "me.efesser.music2",
          name: "music 2",
          version: "1.0.0",
          banner: kTransparentImage,
          icon: kTransparentImage,
        ),
      ]),
      CategoryWithApps(fakeCategory(name: "games", order: 2), [
        fakeApp(
          packageName: "me.efesser.game1",
          name: "game 1",
          version: "1.0.0",
          banner: kTransparentImage,
          icon: kTransparentImage,
        ),
        fakeApp(
          packageName: "me.efesser.game2",
          name: "game 2",
          version: "1.0.0",
          banner: kTransparentImage,
          icon: kTransparentImage,
        ),
        fakeApp(
          packageName: "me.efesser.game3",
          name: "game 3",
          version: "1.0.0",
          banner: kTransparentImage,
          icon: kTransparentImage,
        ),
      ]),
    ]);

    await _pumpWidgetWithProviders(
      tester,
      wallpaperService,
      appsService,
      settingsService,
    );

    // when
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);

    // then
    Element? tv1 = findAppCardByPackageName(tester, "me.efesser.tv1");
    expect(tv1, isNotNull);
    Element? music2 = findAppCardByPackageName(tester, "me.efesser.music2");
    expect(music2, isNotNull);
    expect(Focus.of(tv1!).hasFocus, isFalse);
    expect(
      Focus.of(music2!).hasFocus,
      isTrue,
    ); // this is new, before it was going straight to the third row

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    Element? game2 = findAppCardByPackageName(tester, "me.efesser.game2");
    expect(game2, isNotNull);
    expect(Focus.of(tv1).hasFocus, isFalse);
    expect(Focus.of(music2).hasFocus, isFalse);
    expect(Focus.of(game2!).hasFocus, isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    expect(Focus.of(tv1).hasFocus, isFalse);
    expect(Focus.of(music2).hasFocus, isTrue);
    expect(Focus.of(game2).hasFocus, isFalse);
  });

  testWidgets("Moving left or right stays on the same row", (tester) async {
    // given
    final appsService = MockAppsService();
    final wallpaperService = MockWallpaperService();
    final settingsService = MockSettingsService();

    when(appsService.initialized).thenReturn(true);
    when(wallpaperService.wallpaperBytes).thenReturn(null);
    when(wallpaperService.gradient).thenReturn(FLauncherGradients.greatWhale);
    when(settingsService.use24HourTimeFormat).thenReturn(false);
    when(settingsService.appHighlightAnimationEnabled).thenReturn(true);

    /*
     * we are creating 2 rows like the following:
     * ▭ ▭
     * ▭ ▭ ▭ ▭ ▭
     */
    when(appsService.categoriesWithApps).thenReturn([
      CategoryWithApps(fakeCategory(name: "tv", order: 0), [
        fakeApp(
          packageName: "me.efesser.tv1",
          name: "tv 1",
          version: "1.0.0",
          banner: kTransparentImage,
          icon: kTransparentImage,
        ),
        fakeApp(
          packageName: "me.efesser.tv2",
          name: "tv 2",
          version: "1.0.0",
          banner: kTransparentImage,
          icon: kTransparentImage,
        ),
      ]),
      CategoryWithApps(fakeCategory(name: "music", order: 1, columnsCount: 5), [
        fakeApp(
          packageName: "me.efesser.music1",
          name: "music 1",
          version: "1.0.0",
          banner: kTransparentImage,
          icon: kTransparentImage,
        ),
        fakeApp(
          packageName: "me.efesser.music2",
          name: "music 2",
          version: "1.0.0",
          banner: kTransparentImage,
          icon: kTransparentImage,
        ),
        fakeApp(
          packageName: "me.efesser.music3",
          name: "music 3",
          version: "1.0.0",
          banner: kTransparentImage,
          icon: kTransparentImage,
        ),
        fakeApp(
          packageName: "me.efesser.music4",
          name: "music 4",
          version: "1.0.0",
          banner: kTransparentImage,
          icon: kTransparentImage,
        ),
        fakeApp(
          packageName: "me.efesser.music5",
          name: "music 5",
          version: "1.0.0",
          banner: kTransparentImage,
          icon: kTransparentImage,
        ),
      ]),
    ]);

    await _pumpWidgetWithProviders(
      tester,
      wallpaperService,
      appsService,
      settingsService,
    );

    // then
    Element? tv1 = findAppCardByPackageName(tester, "me.efesser.tv1");
    expect(tv1, isNotNull);
    expect(Focus.of(tv1!).hasFocus, isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    Element? music1 = findAppCardByPackageName(tester, "me.efesser.music1");
    expect(music1, isNotNull);
    expect(Focus.of(tv1).hasFocus, isFalse);
    expect(Focus.of(music1!).hasFocus, isTrue);

    // check right direction
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    Element? music2 = findAppCardByPackageName(tester, "me.efesser.music2");
    expect(music2, isNotNull);
    expect(Focus.of(tv1).hasFocus, isFalse);
    expect(Focus.of(music1).hasFocus, isFalse);
    expect(Focus.of(music2!).hasFocus, isTrue);

    // check if right on the last app stays on the same app
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    Element? music5 = findAppCardByPackageName(tester, "me.efesser.music5");
    expect(music5, isNotNull);
    // Element? settings = findSettingsIcon(tester);
    // expect(settings, isNotNull);
    expect(Focus.of(music5!).hasFocus, isTrue);
    // expect(Focus.of(settings!).hasFocus, isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    Element? tv2 = findAppCardByPackageName(tester, "me.efesser.tv2");
    expect(tv2, isNotNull);
    expect(Focus.of(tv2!).hasFocus, isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    expect(Focus.of(music2).hasFocus, isTrue);

    // check left direction
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    expect(Focus.of(music1).hasFocus, isTrue);

    // check if going left on the first app stays on the same app
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    expect(Focus.of(music1).hasFocus, isTrue);
  });

  testWidgets("Moving right or up can go the settings icon", (tester) async {
    // given
    final appsService = MockAppsService();
    final wallpaperService = MockWallpaperService();
    final settingsService = MockSettingsService();

    when(appsService.initialized).thenReturn(true);
    when(wallpaperService.wallpaperBytes).thenReturn(null);
    when(wallpaperService.gradient).thenReturn(FLauncherGradients.greatWhale);
    when(settingsService.use24HourTimeFormat).thenReturn(false);
    when(settingsService.appHighlightAnimationEnabled).thenReturn(true);

    /*
     * we are creating 2 rows like the following:
     * ▭ ▭
     * ▭ ▭ ▭
     */
    when(appsService.categoriesWithApps).thenReturn([
      CategoryWithApps(fakeCategory(name: "tv", order: 0), [
        fakeApp(
          packageName: "me.efesser.tv1",
          name: "tv 1",
          version: "1.0.0",
          banner: kTransparentImage,
          icon: kTransparentImage,
        ),
        fakeApp(
          packageName: "me.efesser.tv2",
          name: "tv 2",
          version: "1.0.0",
          banner: kTransparentImage,
          icon: kTransparentImage,
        ),
      ]),
      CategoryWithApps(fakeCategory(name: "music", order: 1), [
        fakeApp(
          packageName: "me.efesser.music1",
          name: "music 1",
          version: "1.0.0",
          banner: kTransparentImage,
          icon: kTransparentImage,
        ),
        fakeApp(
          packageName: "me.efesser.music2",
          name: "music 2",
          version: "1.0.0",
          banner: kTransparentImage,
          icon: kTransparentImage,
        ),
        fakeApp(
          packageName: "me.efesser.music3",
          name: "music 3",
          version: "1.0.0",
          banner: kTransparentImage,
          icon: kTransparentImage,
        ),
      ]),
    ]);

    await _pumpWidgetWithProviders(
      tester,
      wallpaperService,
      appsService,
      settingsService,
    );

    // then
    Element? tv1 = findAppCardByPackageName(tester, "me.efesser.tv1");
    expect(tv1, isNotNull);
    expect(Focus.of(tv1!).hasFocus, isTrue);

    // Traverse the page pill, Wi-Fi, and Android shortcuts before Nova settings.
    for (var i = 0; i < 6; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    }

    Element? settingsIcon = findSettingsIcon(tester);
    expect(settingsIcon, isNotNull);
    expect(Focus.of(tv1).hasFocus, isFalse);
    expect(Focus.of(settingsIcon!).hasFocus, isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    Element? tv2 = findAppCardByPackageName(tester, "me.efesser.tv2");
    expect(tv2, isNotNull);
    expect(Focus.of(settingsIcon).hasFocus, isFalse);
    expect(Focus.of(tv1).hasFocus, isFalse);
    expect(Focus.of(tv2!).hasFocus, isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    expect(Focus.of(settingsIcon).hasFocus, isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    expect(Focus.of(settingsIcon).hasFocus, isTrue);
  });
}

Future<void> _pumpWidgetWithProviders(
  WidgetTester tester,
  WallpaperService wallpaperService,
  AppsService appsService,
  SettingsService settingsService,
) async {
  when(wallpaperService.wallpaperVersion).thenReturn(0);
  when(settingsService.removeAppIconLiquidGlass).thenReturn(false);
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<WallpaperService>.value(value: wallpaperService),
        ChangeNotifierProvider<AppsService>.value(value: appsService),
        ChangeNotifierProvider<SettingsService>.value(value: settingsService),
      ],
      builder: (_, _) => MaterialApp(home: FLauncher()),
    ),
  );
  await tester.pump(Duration(seconds: 30), EnginePhase.sendSemanticsUpdate);
}
