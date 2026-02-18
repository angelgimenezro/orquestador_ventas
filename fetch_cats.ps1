[System.Net.ServicePointManager]::ServerCertificateValidationCallback = { $true }
$body = @{
    cod = '56137'
    pas = '#,@BZ6*k<qB&GUeH.trWS)zE4=+dzM'
    ope = '91'
    dat = '2000-01-01 00:00:00'
}
$url = "https://sisfxapi.fastrax.com.py:60253/MarketPlace/production.php"
try {
    $response = Invoke-RestMethod -Uri $url -Method Post -Body $body
    Write-Output "Total Categories: $($response.Count)"
    
    $cat24 = $response | Where-Object { $_.sku -eq 24 -or $_.sku -eq "24" }
    
    if ($cat24) {
        Write-Output "Found Category 24:"
        $cat24 | ConvertTo-Json -Depth 2
    }
    else {
        Write-Output "Category 24 NOT FOUND in API response."
        # Dump first 5 cats to verify structure
        $response | Select-Object -First 5 | ConvertTo-Json -Depth 2
    }
}
catch {
    Write-Error $_.Exception.Message
}
