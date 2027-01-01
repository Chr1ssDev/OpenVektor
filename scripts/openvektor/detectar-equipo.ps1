# detectar-equipo.ps1
# Lee el hardware y recomienda cómo correr el asistente. No instala ni cambia nada.

$ramGB   = [math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB, 1)
$cpu     = (Get-CimInstance Win32_Processor | Select-Object -First 1).Name
$gpus    = (Get-CimInstance Win32_VideoController).Name -join " | "
$discoGB = [math]::Round((Get-PSDrive ($env:SystemDrive.TrimEnd(':'))).Free / 1GB, 1)

# Memoria de video: solo se mide en tarjetas NVIDIA
$vramGB = 0
if (Get-Command nvidia-smi -ErrorAction SilentlyContinue) {
    $mib = nvidia-smi --query-gpu=memory.total --format=csv,noheader,nounits |
        ForEach-Object { [int]$_ } | Measure-Object -Maximum
    $vramGB = [math]::Round($mib.Maximum / 1024, 1)
}

# Reglas iniciales (ajústalas con tus mediciones)
if ($discoGB -lt 10) {
    $modo = "nube";  $modelo = $null
    $razon = "Hay poco espacio libre para modelos locales."
} elseif ($vramGB -ge 7.5) {
    $modo = "local"; $modelo = "qwen3.5:9b"
    $razon = "Tu GPU tiene memoria de sobra."
} elseif ($vramGB -ge 3.5) {
    $modo = "local"; $modelo = "qwen3.5:4b"
    $razon = "Tu GPU puede con un modelo mediano."
} elseif ($ramGB -ge 15) {
    $modo = "mixto"; $modelo = "qwen3.5:2b"
    $razon = "Sin GPU NVIDIA suficiente: nube como principal y modelo local de respaldo."
} elseif ($ramGB -ge 7) {
    $modo = "mixto"; $modelo = "qwen3.5:0.8b"
    $razon = "Poca RAM: nube como principal y un respaldo muy ligero."
} else {
    $modo = "nube";  $modelo = $null
    $razon = "La RAM no alcanza para un modelo local cómodo."
}

Write-Host ""
Write-Host "Tu equipo" -ForegroundColor Cyan
Write-Host "  CPU:          $cpu"
Write-Host "  RAM:          $ramGB GB"
Write-Host "  GPU:          $gpus"
Write-Host "  VRAM NVIDIA:  $vramGB GB"
Write-Host "  Disco libre:  $discoGB GB"
Write-Host ""
Write-Host "Recomendación: modo $modo" -ForegroundColor Green
Write-Host "  $razon"
if ($modelo) { Write-Host "  Modelo local: $modelo  (ollama pull $modelo)" }
