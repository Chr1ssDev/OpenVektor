# instalar.ps1
# Revisa lo necesario para OpenVektor e instala solo lo que falte.
# Se puede ejecutar varias veces sin problema.

function Actualizar-Path {
    $env:Path = [Environment]::GetEnvironmentVariable("Path", "Machine") + ";" +
                [Environment]::GetEnvironmentVariable("Path", "User")
}

function Revisar($paso) {
    if ($LASTEXITCODE -ne 0) {
        Write-Host "Fallo: $paso. Copia el mensaje de arriba y mandalo." -ForegroundColor Red
        exit 1
    }
}

$programas = [ordered]@{
    git    = "Git.Git"
    node   = "OpenJS.NodeJS.LTS"
    uv     = "astral-sh.uv"
    ollama = "Ollama.Ollama"
}

if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    Write-Host "No se encontro winget. Instala 'Instalador de aplicacion' desde Microsoft Store." -ForegroundColor Red
    exit 1
}

Actualizar-Path
foreach ($p in $programas.GetEnumerator()) {
    if (Get-Command $p.Key -ErrorAction SilentlyContinue) {
        Write-Host "$($p.Key): ya instalado" -ForegroundColor Green
    } else {
        Write-Host "$($p.Key): instalando..." -ForegroundColor Yellow
        winget install --id $p.Value -e
        Revisar "instalar $($p.Key)"
        Actualizar-Path
    }
}

if ([int](((node --version) -replace '^v', '') -split '\.')[0] -lt 22) {
    Write-Host "Se necesita Node.js 22 o superior: winget upgrade OpenJS.NodeJS.LTS" -ForegroundColor Red
    exit 1
}

# Usa esta copia del proyecto si el script esta dentro de ella; si no, la descarga
$carpeta = $null
if ($PSScriptRoot) { $carpeta = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent }
if (-not $carpeta -or -not (Test-Path (Join-Path $carpeta "pyproject.toml"))) {
    $carpeta = Join-Path ([Environment]::GetFolderPath("MyDocuments")) "OpenVektorApp"
    if (-not (Test-Path (Join-Path $carpeta "pyproject.toml"))) {
        git clone https://github.com/Chr1ssDev/OpenVektor.git $carpeta
        Revisar "descargar OpenVektor"
    }
}
Set-Location $carpeta

uv python install 3.13
Revisar "instalar Python 3.13"
uv sync --python 3.13 --extra desktop --extra voice --extra ultron-desktop --extra browser
Revisar "instalar dependencias de Python"

Set-Location (Join-Path $carpeta "frontend")
npm.cmd install
Revisar "instalar la interfaz"
Set-Location $carpeta

# Con poca RAM se usa el modelo mas pequeno (mismo corte que detectar-equipo.ps1)
$ramGB = (Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB
$modelo = "qwen3.5:2b"
if ($ramGB -lt 15) {
    $modelo = "qwen3.5:0.8b"
    [Environment]::SetEnvironmentVariable("OMNIROUTE_LOCAL_FALLBACK", $modelo, "User")
}
ollama pull $modelo
Revisar "descargar el modelo (revisa que Ollama este abierto)"

Write-Host ""
Write-Host "Listo. El proyecto esta en $carpeta" -ForegroundColor Green
