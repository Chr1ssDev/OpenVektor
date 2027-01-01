# OpenVektor: herramientas (Windows 10 y 11)

Fork de [OpenUltron](https://github.com/codeWithNitish01/OpenUltron), basado en OpenJarvis. En desarrollo.

Desde la carpeta del proyecto, en PowerShell:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\openvektor\instalar.ps1
& ".\Start Ultron.cmd"
```

| Script | Qué hace |
|---|---|
| `instalar.ps1` | Instala lo que falte, los componentes y el modelo local |
| `detectar-equipo.ps1` | Recomienda modo local, mixto o nube |
| `medir-modelo.ps1` | Mide la velocidad del modelo |
| `comparar-cpu-gpu.ps1` | Compara CPU y GPU |

Ajustes opcionales (variables de entorno):

- `ULTRON_KEEP_ALIVE`: cuánto queda cargado el modelo local (por defecto `30m`).
- `ULTRON_LOCAL_LIGHT=0`: usa las instrucciones originales en vez del prompt corto.
- `OLLAMA_IGPU_ENABLE=1`: permite que Ollama use la gráfica integrada (mide si conviene).

Límites: la memoria de video solo se detecta en tarjetas NVIDIA. No se ha probado en Linux ni en Mac.
Los tiempos del modelo local se guardan en `.openjarvis\openvektor_tiempos.log` (solo números).
