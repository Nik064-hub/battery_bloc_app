
# battery_bloc_app

App Flutter que usa **BLoC** y **battery_plus** para monitorear el nivel de batería en tiempo real.

## Uso rápido

1. Crea un proyecto Flutter vacío o usa este esqueleto:
   ```bash
   flutter create battery_bloc_app
   ```

2. Reemplaza los archivos con los de esta carpeta (o descomprime el ZIP en la raíz).

3. Instala dependencias:
   ```bash
   flutter pub get
   ```

4. Ejecuta:
   ```bash
   flutter run
   ```

## Notas
- Se escucha `onBatteryStateChanged` (cambios de charging/full/discharging) **y** se hace *polling* del porcentaje cada 15s, porque no todas las plataformas emiten variaciones finas del % por stream.
- Toda la lógica (eventos, estado y bloc) está en **`lib/battery_bloc.dart`** (un solo archivo).
