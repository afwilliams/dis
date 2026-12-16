# DIS — Dynamic Island Shell

DIS es una shell gráfica modular construida con QML y Quickshell para entornos
Wayland, inicialmente orientada a Hyprland.

El proyecto se encuentra en desarrollo incremental. Incluye una isla de
estado y paneles para notificaciones, Wi-Fi, Bluetooth, sesión y atajos de teclado.

## Estructura

- `app/`: composición, coordinación y selección de la isla activa.
- `features/`: funcionalidades organizadas como slices verticales.
- `ui/island/`: ventana y superficie visual compartidas por las islas.
- `assets/`: iconos, sonidos y otros recursos estáticos.
- `config/`: futura configuración declarativa de DIS.
- `shell.qml`: punto de entrada de Quickshell.

## Requisitos

- Linux con Wayland.
- Quickshell.
- Para buscar dispositivos Bluetooth: BlueZ y Python 3 con PyGObject.
- Para reproducir los sonidos de DIS: Qt Multimedia (`qt6-multimedia` en Arch).

Las notificaciones nuevas suenan incluso con **No molestar** activado o con un
panel abierto. Al conectar un dispositivo Bluetooth, suena un tono distinto
sin añadir una notificación al historial. Los efectos **Notification** y
**Connect** del pack **Minimal** de [UI SFX](https://uisfx.com/docs/agent-guide.md)
se distribuyen bajo CC0.

## Ejecución

Desde la raíz del repositorio:

```sh
quickshell -p .
```

## Control IPC

Para abrir o cerrar la isla de atajos de teclado:

```sh
quickshell ipc --path . call keyboardShortcuts toggle
```

Con una configuración Lua de Hyprland, el comando puede asociarse así:

```lua
hl.bind(
    mainMod .. " + H",
    hl.dsp.exec_cmd("quickshell ipc --path /home/neo/zion/dis call keyboardShortcuts toggle")
)
```
