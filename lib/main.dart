import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'battery_bloc.dart';

void main() {
  runApp(const BatteryApp());
}

class BatteryApp extends StatelessWidget {
  const BatteryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Battery BLoC',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.green),
      home: BlocProvider(
        create: (_) => BatteryBloc()..add(const BatteryStart()),
        child: const BatteryPage(),
      ),
    );
  }
}

class BatteryPage extends StatelessWidget {
  const BatteryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nivel de batería')),
      body: Center(
        child: BlocBuilder<BatteryBloc, BatteryState>(
          builder: (context, state) {
            if (state.loading) {
              return const CircularProgressIndicator();
            }
            if (state.error != null) {
              return Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text('Error: ${state.error}', style: const TextStyle(color: Colors.red)),
              );
            }
            final level = state.level ?? 0;
            final status = state.statusText;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('$level%', style: const TextStyle(fontSize: 64, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Text('Estado: $status', style: const TextStyle(fontSize: 18)),
                const SizedBox(height: 24),
                SizedBox(
                  width: 240,
                  child: LinearProgressIndicator(value: (level.clamp(0, 100)) / 100.0),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
