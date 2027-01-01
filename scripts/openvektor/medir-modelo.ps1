# medir-modelo.ps1
# Mide la velocidad de un modelo local de Ollama y sugiere cómo usarlo.
param([string]$Modelo = "qwen3.5:2b")

$cuerpo = @{
    model  = $Modelo
    prompt = "Explica en tres frases que es un microcontrolador."
    stream = $false
    think  = $false
} | ConvertTo-Json

try {
    # La primera llamada carga el modelo en memoria; se mide la segunda
    Write-Host "Cargando $Modelo..."
    $null = Invoke-RestMethod -Uri "http://127.0.0.1:11434/api/generate" -Method Post -Body $cuerpo -ContentType "application/json"
    Write-Host "Midiendo..."
    $r = Invoke-RestMethod -Uri "http://127.0.0.1:11434/api/generate" -Method Post -Body $cuerpo -ContentType "application/json"
} catch {
    Write-Host "No se pudo usar el modelo: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "Revisa que Ollama esté abierto y ejecuta: ollama pull $Modelo"
    exit 1
}

# Ollama entrega las duraciones en nanosegundos
$velocidad = [math]::Round($r.eval_count / ($r.eval_duration / 1e9), 1)
$total     = [math]::Round($r.total_duration / 1e9, 1)

Write-Host ""
Write-Host "Velocidad:       $velocidad tokens/s" -ForegroundColor Cyan
Write-Host "Respuesta total: $total s"
if ($velocidad -ge 8) {
    Write-Host "Sirve para conversar en local." -ForegroundColor Green
} else {
    Write-Host "Conviene usar la nube y dejar este modelo de respaldo." -ForegroundColor Yellow
}
Write-Host ""
ollama ps
