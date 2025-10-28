// ignore_for_file: depend_on_referenced_packages
import 'dart:async';
import 'package:battery_plus/battery_plus.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// -------------------- EVENTS --------------------
abstract class BatteryEvent extends Equatable {
  const BatteryEvent();
  @override
  List<Object?> get props => [];
}

/// Inicia la suscripción al stream y el sondeo periódico.
class BatteryStart extends BatteryEvent {
  const BatteryStart();
}

/// Fuerza un refresco manual del nivel.
class BatteryRefreshRequested extends BatteryEvent {
  const BatteryRefreshRequested();
}

class _BatteryLevelPolled extends BatteryEvent {
  final int level; // 0..100
  const _BatteryLevelPolled(this.level);
  @override
  List<Object?> get props => [level];
}

class _BatteryStateChanged extends BatteryEvent {
  final String stateText; // charging, full, discharging, unknown
  const _BatteryStateChanged(this.stateText);
  @override
  List<Object?> get props => [stateText];
}

class _BatteryError extends BatteryEvent {
  final String message;
  const _BatteryError(this.message);
  @override
  List<Object?> get props => [message];
}

// -------------------- STATE --------------------
class BatteryState extends Equatable {
  final int? level;        // 0..100
  final String statusText; // charging / full / discharging / unknown
  final bool loading;
  final String? error;

  const BatteryState({
    required this.level,
    required this.statusText,
    required this.loading,
    required this.error,
  });

  factory BatteryState.initial() =>
      const BatteryState(level: null, statusText: 'unknown', loading: true, error: null);

  BatteryState copyWith({
    int? level,
    String? statusText,
    bool? loading,
    String? error,
  }) =>
      BatteryState(
        level: level ?? this.level,
        statusText: statusText ?? this.statusText,
        loading: loading ?? this.loading,
        error: error,
      );

  @override
  List<Object?> get props => [level, statusText, loading, error];
}

// -------------------- BLOC --------------------
class BatteryBloc extends Bloc<BatteryEvent, BatteryState> {
  final Battery _battery;
  StreamSubscription<dynamic>? _batteryStateSub;
  Timer? _pollTimer;
  Timer? _timer;

  BatteryBloc({Battery? battery})
      : _battery = battery ?? Battery(),
        super(BatteryState.initial()) {
    on<BatteryStart>(_onStart);
    on<BatteryRefreshRequested>(_onRefresh);
    on<_BatteryLevelPolled>(_onLevelPolled);
    on<_BatteryStateChanged>(_onStateChanged);
    on<_BatteryError>(_onError);
  }

  Future<void> _onStart(BatteryStart event, Emitter<BatteryState> emit) async {
    // Nivel inicial
    try {
      final level = await _battery.batteryLevel;
      emit(state.copyWith(level: level, loading: false, error: null));
    } catch (e) {
      emit(state.copyWith(loading: false, error: e.toString()));
    }

    // Escuchar cambios de estado (charging/full/discharging)
    await _batteryStateSub?.cancel();
    _batteryStateSub = _battery.onBatteryStateChanged.listen((s) async {
      final text = _mapEnumToText(s);
      add(_BatteryStateChanged(text));
      // Cada cambio de estado: refrescar nivel
      try {
        final level = await _battery.batteryLevel;
        add(_BatteryLevelPolled(level));
      } catch (e) {
        add(_BatteryError(e.toString()));
      }
    });

    // Sondeo periódico del % (por si el OEM no emite cambios de nivel por stream)
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(seconds: 15), (_) async {
      try {
        final level = await _battery.batteryLevel;
        add(_BatteryLevelPolled(level));
      } catch (e) {
        add(_BatteryError(e.toString()));
      }
    });

    // Configurar actualización automática cada 30 segundos
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) async {
      // Aquí va la lógica para obtener el nivel de batería
      // y emitir el nuevo estado
    });
    
    // Realizar primera actualización inmediatamente
    // Lógica para obtener el nivel de batería inicial
  }

  Future<void> _onRefresh(BatteryRefreshRequested event, Emitter<BatteryState> emit) async {
    try {
      final level = await _battery.batteryLevel;
      add(_BatteryLevelPolled(level));
    } catch (e) {
      add(_BatteryError(e.toString()));
    }
  }

  void _onLevelPolled(_BatteryLevelPolled event, Emitter<BatteryState> emit) {
    emit(state.copyWith(level: event.level, loading: false, error: null));
  }

  void _onStateChanged(_BatteryStateChanged event, Emitter<BatteryState> emit) {
    emit(state.copyWith(statusText: event.stateText, error: null));
  }

  void _onError(_BatteryError event, Emitter<BatteryState> emit) {
    emit(state.copyWith(error: event.message));
  }

  String _mapEnumToText(dynamic s) {
    // battery_plus define BatteryState (Android/iOS). Algunas versiones usan BatteryState o BatteryStateEnum.
    try {
      final str = s.toString().toLowerCase();
      if (str.contains('charging')) return 'charging';
      if (str.contains('full')) return 'full';
      if (str.contains('discharging')) return 'discharging';
      return 'unknown';
    } catch (_) {
      return 'unknown';
    }
  }

  @override
  Future<void> close() {
    _batteryStateSub?.cancel();
    _pollTimer?.cancel();
    _timer?.cancel();
    return super.close();
  }
}
