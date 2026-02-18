# Script para reemplazar variables de entorno en workflows de n8n
$workflowsPath = "c:\Antigravity\orquestador_ventas\workflows"
$workflows = Get-ChildItem -Path $workflowsPath -Filter "*.json"

Write-Host "Corrigiendo workflows..." -ForegroundColor Cyan

foreach ($workflow in $workflows) {
    Write-Host "`nProcesando: $($workflow.Name)" -ForegroundColor Yellow
    
    $content = Get-Content $workflow.FullName -Raw -Encoding UTF8
    $originalContent = $content
    
    # Reemplazos
    $content = $content -replace '\{\{ \$env\.FASTRAX_API_URL \}\}', 'https://sisfxapi.fastrax.com.py:60253/MarketPlace/production.php'
    $content = $content -replace '=\{\{ \$env\.FASTRAX_CLIENT_ID \}\}', '56137'
    $content = $content -replace '=\{\{ \$env\.FASTRAX_CLIENT_SECRET \}\}', '#,@BZ6*k<qB&GUeH.trWS)zE4=+dzM'
    $content = $content -replace 'https://\{\{ \$env\.DOMAIN_NAME \}\}', 'http://wp_webserver'
    $content = $content -replace '\{\{ \$env\.DOMAIN_NAME \}\}', 'wp_webserver'
    
    if ($content -ne $originalContent) {
        $content | Set-Content $workflow.FullName -Encoding UTF8 -NoNewline
        Write-Host "  Workflow actualizado" -ForegroundColor Green
    }
    else {
        Write-Host "  Sin cambios necesarios" -ForegroundColor Gray
    }
}

Write-Host "`nProceso completado" -ForegroundColor Green
