# DIS — Dynamic Island Shell

DIS es una shell gráfica modular construida con QML y Quickshell para entornos
Wayland, inicialmente orientada a Hyprland.

El proyecto se encuentra en desarrollo incremental. Actualmente incluye una
isla de estado y una isla temporal activable mediante IPC.

## Estructura

- `app/`: composición, coordinación y selección de la isla activa.
- `features/`: funcionalidades organizadas como slices verticales.
- `ui/island/`: ventana y superficie visual compartidas por las islas.
- `assets/`: iconos y otros recursos estáticos cuando sean necesarios.
- `config/`: futura configuración declarativa de DIS.
- `shell.qml`: punto de entrada de Quickshell.

## Requisitos

- Linux con Wayland.
- Quickshell.
- Para buscar dispositivos Bluetooth: BlueZ y Python 3 con PyGObject.

## Ejecución

Desde la raíz del repositorio:

```sh
quickshell -p .
```

## Control IPC

Para alternar entre la isla predeterminada y la isla ampliada:

```sh
quickshell ipc --path . call island toggle
```

Con una configuración Lua de Hyprland, el comando puede asociarse así:

```lua
hl.bind(
    mainMod .. " + I",
    hl.dsp.exec_cmd("quickshell ipc --path /home/neo/zion/dis call island toggle")
)
```
