[🇬🇧 English](README.md) · [🇮🇹 Italiano](README.it.md) · 🇪🇸 **Español** · [🇫🇷 Français](README.fr.md) · [🇩🇪 Deutsch](README.de.md)

# TANIME

![Demostración de TANIME: escena de anime con subtítulos traducidos](docs/demo-tanime-es.gif)

Aplicación de escritorio local-first para generar subtítulos traducidos
de vídeos, con marcas de tiempo sincronizadas con los segmentos hablados.

![Vista previa de TANIME con subtítulos](docs/screenshot-tanime-es.png)

## Flujo previsto

1. Cargar un vídeo desde el dispositivo.
2. Detectar el idioma hablado o seleccionarlo manualmente.
3. Transcribir el audio con marcas de tiempo.
4. Traducir los segmentos manteniendo los mismos tiempos.
5. Revisar y editar subtítulos y sincronización.
6. Exportar un archivo SRT y/o una copia del vídeo con subtítulos incrustados.

_Las voces superpuestas (flashbacks, murmullos) se separan: protagonista
arriba, fondo abajo — los roles siguen siendo editables._

## Privacidad y límites

Procesamiento local por diseño. El vídeo, el audio y los textos nunca deben
enviarse a servicios en la nube. Los motores ASR y de traducción aún no están
integrados: el repositorio contiene interfaces y pipeline, no un traductor
funcional.

Verificar licencias, tamaños y rendimiento de los modelos antes de distribuir.
La calidad del reconocimiento puede disminuir con música, efectos de sonido,
diálogos superpuestos o audio muy comprimido.

## Dependencias externas

FFmpeg debe estar instalado; verificar su licencia según el modo de distribución.

## Inicio del desarrollo

    python -m venv .venv
    source .venv/bin/activate
    pip install -e ".[dev]"
    pytest
    tanime

## Primera plataforma

Prioridad inicial: macOS Intel. Medir tiempos, RAM y calidad con vídeos de
distinta duración antes de declarar el soporte completo.

## Variantes

- **Python** (esta carpeta, root): base de escritorio local-first, PySide6 + FFmpeg.
- **Swift** (`Swift/`): app nativa macOS 10.15+ (AppKit, Swift 5.3, Xcode 12.4),
  marcas de tiempo reales vía whisper.cpp, burn-in MP4, exportación `.srt`.
  Compilar con `Swift/Build/crea-app-tanime.sh`, CI en `.github/workflows/swift.yml`.

## Monterey en Mac Pro 2013 (Trashcan): TIPS y SOLUCIONES

Pensado para este Mac: **Mac Pro 2013 (MacPro6,1, Trashcan) — Xeon de 6 núcleos, 64 GB de RAM, doble AMD FirePro D500 — con macOS Monterey (12.x)**, el último macOS oficial para esta máquina. Catalina sigue siendo compatible: abajo hay notas adicionales para Monterey.

- **Xcode en Monterey**: el último instalable es **14.2** (14.3 exige Ventura). Compila Intel nativo: los scripts de `Build/` y `scripts/` funcionan tal cual.
- **Primer inicio**: clic derecho en la app → Abrir; luego permite **Micrófono** y **Accesibilidad** en Ajustes del Sistema → Privacidad y Seguridad.
- **CPU, no GPU**: whisper y los motores locales corren en la CPU de 6 núcleos — modelos `tiny/base` casi en tiempo real, los grandes más lentos pero bien con 64 GB.
- **WORKAROUND motores**: variante Python (`python -m venv .venv`, PySide6 + FFmpeg Intel con `brew install ffmpeg`) y variante **Swift/** 10.15+ que también compila con Xcode 14.2 (`Swift/Build/crea-app-tanime.sh`).

## Licencia

MIT — ver `LICENSE`.

<p align="center">BoduareLabs ©</p>
