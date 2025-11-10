import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:connectivity_plus/connectivity_plus.dart';

class AppClima extends StatefulWidget {
  const AppClima({Key? key}) : super(key: key);
  @override
  State<AppClima> createState() => _AppClimaState();
}

class _AppClimaState extends State<AppClima> {
  final lat = TextEditingController();
  final lon = TextEditingController();
  String mensaje = '';
  double? temperatura;

  Future<void> obtenerGPS() async {
    LocationPermission permiso = await Geolocator.requestPermission();
    if (permiso == LocationPermission.denied || permiso == LocationPermission.deniedForever) {
      setState(() => mensaje = 'Permiso denegado, ingrese coordenadas manualmente');
      return;
    }
    Position pos = await Geolocator.getCurrentPosition();
    setState(() {
      lat.text = pos.latitude.toString();
      lon.text = pos.longitude.toString();
      mensaje = 'Ubicación obtenida';
    });
  }

  Future<void> consultarClima() async {
    final conn = await Connectivity().checkConnectivity();
    if (conn == ConnectivityResult.none) {
      setState(() {
        temperatura = 17;
        mensaje = 'Sin conexión, temperatura promedio: 17°C';
      });
      return;
    }
    final url = 'https://api.open-meteo.com/v1/forecast?latitude=${lat.text}&longitude=${lon.text}&current=temperature';
    final resp = await http.get(Uri.parse(url));
    if (resp.statusCode == 200) {
      final data = json.decode(resp.body);
      final temp = data['current']['temperature'];
      setState(() {
        temperatura = temp.toDouble();
        mensaje = 'Temperatura obtenida';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('Clima Flutter')),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextField(controller: lat, decoration: const InputDecoration(labelText: 'Latitud')),
              TextField(controller: lon, decoration: const InputDecoration(labelText: 'Longitud')),
              ElevatedButton(onPressed: obtenerGPS, child: const Text('Usar GPS')),
              ElevatedButton(onPressed: consultarClima, child: const Text('Consultar temperatura')),
              const SizedBox(height: 20),
              Text(mensaje),
              if (temperatura != null)
                Text('Temperatura: ${temperatura!.toStringAsFixed(1)} °C', style: const TextStyle(fontSize: 20))
            ],
          ),
        ),
      ),
    );
  }
}
