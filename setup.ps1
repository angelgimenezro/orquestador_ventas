# Setup Script for Windows (PowerShell)
Write-Host "Iniciando configuración de estructura de directorios..." -ForegroundColor Cyan

# Define base directories
$directories = @(
    "config\nginx",
    "config\php",
    "config\n8n",
    "data\mariadb",
    "data\redis",
    "data\wordpress",
    "data\n8n",
    "data\postgres",
    "data\npm\data",
    "data\npm\letsencrypt",
    "data\uptime-kuma",
    "scripts",
    "workflows"
)

# Create directories
foreach ($dir in $directories) {
    if (-not (Test-Path -Path $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
        Write-Host "Directorio creado: $dir" -ForegroundColor Green
    } else {
        Write-Host "El directorio ya existe: $dir" -ForegroundColor Yellow
    }
}

Write-Host "`nEstructura creada correctamente." -ForegroundColor Cyan
Write-Host "Recuerda copiar .env.example a .env y configurar tus credenciales." -ForegroundColor White
