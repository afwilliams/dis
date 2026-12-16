# DIS — Dynamic Island Shell

**DIS (Dynamic Island Shell)** es una shell para Hyprland que reúne el estado del
escritorio y los controles del día a día en una isla compacta. Desde ahí puedes
buscar aplicaciones, consultar notificaciones y abrir el calendario o los
controles de audio sin depender del ratón.

Está construida con **QML y Quickshell**. La isla se expande cuando necesitas un
panel y vuelve a su tamaño compacto cuando terminas.

> **Nota:** DIS es un proyecto personal para mi escritorio en **Arch Linux con
> Hyprland**. Si lo usas y tienes alguna idea o mejora, puedes compartirla en
> **GitHub Discussions** o abrir una **pull request** si ya tienes un cambio listo.

## DIS en funcionamiento

![Demostración de DIS: el lanzador busca Firefox y Dolphin; después se abre el centro de notificaciones y la isla regresa a su estado compacto](docs/screenshots/dis-in-action.gif)

### Bluetooth y batería

![El icono Bluetooth destella al conectar los auriculares. La isla muestra la batería cargando, cargada y en nivel crítico](docs/screenshots/demo-hardware.gif)

### Avisos y controles rápidos

![La isla se sacude con No molestar, indica cambios de volumen, micrófono, brillo y espacio de trabajo, y muestra la vista previa de un aviso](docs/screenshots/demo-feedback.gif)

### Paneles

![La isla abre el calendario, las redes Wi-Fi, el selector de audio, el menú de sesión, los atajos y los controles del reproductor](docs/screenshots/demo-panels.gif)

Las demos usan dispositivos, redes y avisos de ejemplo.

## Requisitos

- Arch Linux con Hyprland.
- Quickshell.
- Para buscar dispositivos Bluetooth: BlueZ y Python 3 con PyGObject.
- Para reproducir los sonidos de DIS: Qt Multimedia (`qt6-multimedia` en Arch).

Las notificaciones nuevas suenan incluso con **No molestar** activado o con un
panel abierto. Las conexiones y desconexiones Bluetooth tienen tonos distintos
y no añaden notificaciones al historial. La desconexión no produce un destello.
Los efectos **Notification**, **Connect** y **Disconnect** del pack **Minimal**
de [UI SFX](https://uisfx.com/docs/agent-guide.md) se distribuyen bajo CC0.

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
    hl.dsp.exec_cmd("quickshell ipc --path /ruta/a/dis call keyboardShortcuts toggle")
)
```

Sustituye `/ruta/a/dis` por la ruta absoluta del repositorio.

## Estructura

- `app/`: composición, coordinación y selección de la isla activa.
- `features/`: funcionalidades, cada una con su lógica y su interfaz.
- `ui/island/`: ventana y superficie visual compartidas por las islas.
- `assets/`: iconos, sonidos y otros recursos estáticos.
- `config/`: futura configuración declarativa de DIS.
- `shell.qml`: punto de entrada de Quickshell.
