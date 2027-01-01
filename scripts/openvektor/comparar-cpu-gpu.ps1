# comparar-cpu-gpu.ps1
# Compara CPU y GPU en una tarea corta y en una con mucho texto de entrada.
# Para probar la GPU integrada: OLLAMA_IGPU_ENABLE=1 y reiniciar Ollama.
param([string]$Modelo = "qwen3.5:2b")

$url = "http://127.0.0.1:11434/api"

function Pedir($texto, $capas) {
    $cuerpo = @{
        model = $Modelo; prompt = $texto; stream = $false; think = $false
        options = @{ num_gpu = $capas; num_predict = 150 }
    } | ConvertTo-Json
    Invoke-RestMethod -Uri "$url/generate" -Method Post -Body $cuerpo -ContentType "application/json" -ErrorAction Stop
}

$relleno = "El sensor mide la temperatura y envia el dato al microcontrolador cada segundo. " * 60
$tareas = [ordered]@{
    "Pregunta corta" = "Que es un microcontrolador?"
    "Texto largo"    = "$relleno Resume el texto anterior en una frase."
}

$resultados = foreach ($destino in @(@{ Nombre = "CPU"; Capas = 0 }, @{ Nombre = "GPU"; Capas = 99 })) {
    try {
        # Carga el modelo en este destino antes de medir
        $null = Pedir "Hola" $destino.Capas
        $cargado = (Invoke-RestMethod "$url/ps").models | Where-Object { $_.name -eq $Modelo }
        $enGPU = [math]::Round(100 * $cargado.size_vram / $cargado.size)

        foreach ($t in $tareas.GetEnumerator()) {
            $r = Pedir $t.Value $destino.Capas
            [pscustomobject]@{
                Tarea      = $t.Key
                Pedido     = $destino.Nombre
                "GPU %"    = $enGPU
                "Tokens/s" = [math]::Round($r.eval_count / ($r.eval_duration / 1e9), 1)
                "Segundos" = [math]::Round(($r.total_duration - $r.load_duration) / 1e9, 1)
            }
        }
    } catch {
        Write-Host "Fallo la prueba en $($destino.Nombre): $($_.Exception.Message)" -ForegroundColor Red
    }
}

$resultados | Sort-Object Tarea, Pedido | Format-Table -AutoSize
Write-Host "Si la fila GPU muestra 'GPU %' en 0, la grafica no se uso."
