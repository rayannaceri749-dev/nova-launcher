/*
 * Nova Launcher additions for PitchforkLauncher.
 * Licensed under the GNU General Public License, version 3 or later.
 */

import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

class NovaDashboardPage extends StatefulWidget {
  const NovaDashboardPage({super.key});

  @override
  State<NovaDashboardPage> createState() => _NovaDashboardPageState();
}

class _NovaDashboardPageState extends State<NovaDashboardPage> {
  static const _channel = MethodChannel('io.sifft.pitchforklauncher/method');
  static const _barcelonaLatitude = '41.3874';
  static const _barcelonaLongitude = '2.1687';

  Timer? _refreshTimer;
  Timer? _weatherRetryTimer;
  double? _temperature;
  int? _weatherCode;
  bool _weatherLoading = true;
  String? _weatherError;
  Map<String, int>? _storage;

  @override
  void initState() {
    super.initState();
    _refreshWeather();
    _refreshStorage();
    _refreshTimer = Timer.periodic(
      const Duration(minutes: 20),
      (_) => _refreshWeather(),
    );
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _weatherRetryTimer?.cancel();
    super.dispose();
  }

  Future<void> _refreshWeather() async {
    _weatherRetryTimer?.cancel();
    for (var attempt = 0; attempt < 3; attempt++) {
      try {
        final uri = Uri.https(
          'api.open-meteo.com',
          '/v1/forecast',
          {
            'latitude': _barcelonaLatitude,
            'longitude': _barcelonaLongitude,
            'current': 'temperature_2m,weather_code',
            'timezone': 'Europe/Madrid',
            'forecast_days': '1',
          },
        );
        final response = await http
            .get(uri, headers: const {'Accept': 'application/json'})
            .timeout(const Duration(seconds: 20));
        if (response.statusCode != 200) {
          throw Exception('HTTP ${response.statusCode}');
        }

        final data = jsonDecode(utf8.decode(response.bodyBytes))
            as Map<String, dynamic>;
        // Open-Meteo's current conditions are returned under "current".
        // Accept "current_weather" as a compatibility fallback as well.
        final current = (data['current'] ?? data['current_weather'])
            as Map<String, dynamic>?;
        final temperature = current?['temperature_2m'] ??
            current?['temperature'];
        final weatherCode = current?['weather_code'] ??
            current?['weathercode'];
        if (temperature is! num || weatherCode is! num) {
          throw const FormatException('Weather response is missing current values');
        }

        if (!mounted) return;
        setState(() {
          _temperature = temperature.toDouble();
          _weatherCode = weatherCode.toInt();
          _weatherLoading = false;
          _weatherError = null;
        });
        return;
      } catch (error) {
        if (attempt == 2) {
          if (!mounted) return;
          setState(() {
            _weatherLoading = false;
            _weatherError = 'Sin conexión · Reintentar';
          });
          // Retry in the background so a temporary Wi-Fi/API outage does not
          // leave the dashboard without weather until the next 20-minute poll.
          _weatherRetryTimer = Timer(
            const Duration(seconds: 30),
            _refreshWeather,
          );
        } else {
          await Future<void>.delayed(
            Duration(seconds: attempt + 1),
          );
        }
      }
    }
  }

  Future<void> _refreshStorage() async {
    try {
      final info = await _channel.invokeMapMethod<String, int>('getStorageInfo');
      if (!mounted) return;
      setState(() => _storage = info);
    } catch (_) {
      if (!mounted) return;
      setState(() => _storage = null);
    }
  }

  String get _weatherDescription {
    final code = _weatherCode;
    if (code == null) return _weatherError ?? 'Consultando el tiempo…';
    if (code == 0) return 'Despejado';
    if (code <= 3) return 'Parcialmente nublado';
    if (code == 45 || code == 48) return 'Niebla';
    if (code >= 51 && code <= 57) return 'Llovizna';
    if (code >= 61 && code <= 67) return 'Lluvia';
    if (code >= 71 && code <= 77) return 'Nieve';
    if (code >= 80 && code <= 82) return 'Chubascos';
    if (code == 85 || code == 86) return 'Chubascos de nieve';
    return 'Tormenta';
  }

  IconData get _weatherIcon {
    final code = _weatherCode;
    if (code == null) return Icons.cloud_outlined;
    if (code == 0) return Icons.wb_sunny_rounded;
    if (code <= 3) return Icons.cloud_queue_rounded;
    if (code == 45 || code == 48) return Icons.cloud_rounded;
    if ((code >= 51 && code <= 67) || (code >= 80 && code <= 82)) {
      return Icons.water_drop_rounded;
    }
    if ((code >= 71 && code <= 77) || code == 85 || code == 86) {
      return Icons.ac_unit_rounded;
    }
    return Icons.thunderstorm_rounded;
  }

  String _gigabytes(int bytes) =>
      '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF07182B),
    appBar: AppBar(
      automaticallyImplyLeading: false,
      titleSpacing: 4,
      leading: IconButton(
        autofocus: true,
        tooltip: 'Volver al inicio',
        onPressed: () => Navigator.of(context).pop(),
        icon: const Icon(Icons.arrow_back_rounded),
      ),
      title: const Text('Nova Dashboard'),
      actions: const [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 24),
          child: Center(
            child: Text(
              'Pag 2 de 2',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ),
        ),
      ],
    ),
    body: Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0A2B50), Color(0xFF07182B), Color(0xFF102E56)],
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(28, 12, 28, 28),
          child: Column(
            children: [
              _weatherCard(),
              const SizedBox(height: 16),
              Expanded(
                child: Row(
                  children: [
                    Expanded(child: _wifiCard()),
                    const SizedBox(width: 16),
                    Expanded(child: _storageCard()),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _weatherCard() => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 22),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xCC247BCB), Color(0xAA174A83), Color(0x99203A68)],
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.18),
          blurRadius: 18,
          offset: const Offset(0, 7),
        ),
      ],
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'CLIMA · BARCELONA',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                _weatherLoading
                    ? '…'
                    : _temperature == null
                        ? '--°'
                        : '${_temperature!.round()}°',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 48,
                  height: 1,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                _weatherDescription,
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
              if (_weatherError != null)
                TextButton.icon(
                  onPressed: _refreshWeather,
                  icon: const Icon(Icons.refresh_rounded, size: 17),
                  label: const Text('Reintentar'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 4),
                  ),
                ),
            ],
          ),
        ),
        Icon(_weatherIcon, size: 74, color: const Color(0xFFFFE7A8)),
      ],
    ),
  );

  Widget _wifiCard() => Material(
    color: Colors.transparent,
    child: InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: () => _channel.invokeMethod<bool>('openWifiSettings'),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xAA1C5CA4), Color(0x662B70AF)],
          ),
        ),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.wifi_rounded, color: Colors.white, size: 42),
            SizedBox(height: 14),
            Text(
              'Wi-Fi',
              style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 6),
            Text(
              'Pulsa OK para gestionar la conexión',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _storageCard() {
    final total = _storage?['total'] ?? 0;
    final used = _storage?['used'] ?? 0;
    final free = _storage?['free'] ?? 0;
    final progress = total > 0 ? (used / total).clamp(0.0, 1.0) : 0.0;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xAA164D83), Color(0x662B5E8B)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.storage_rounded, color: Colors.white, size: 42),
          const SizedBox(height: 14),
          const Text(
            'Almacenamiento',
            style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          Text(
            total > 0
                ? '${_gigabytes(used)} ocupados de ${_gigabytes(total)}'
                : 'Información no disponible',
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: total > 0 ? progress : null,
              minHeight: 9,
              backgroundColor: Colors.white24,
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF8DC9FF)),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            total > 0 ? '${_gigabytes(free)} libres' : 'Esperando datos del dispositivo',
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
