# Recalcula manifest.json (SHA-256, tamaño y versión) después de editar un JSON. No necesita Python.
# Uso, desde la carpeta de formu:  .\herramientas\manifest.ps1
$ErrorActionPreference = "Stop"
$raiz = Split-Path -Parent $PSScriptRoot
$manifiesto = Join-Path $raiz "manifest.json"
$utf8 = New-Object System.Text.UTF8Encoding($false)
$sha = [System.Security.Cryptography.SHA256]::Create()

$archivos = @()
foreach ($carpeta in @("", "formulas", "guides")) {
    $dir = if ($carpeta) { Join-Path $raiz $carpeta } else { $raiz }
    foreach ($f in Get-ChildItem -Path $dir -Filter *.json -File) {
        if ($f.FullName -eq $manifiesto) { continue }
        $ruta = if ($carpeta) { "$carpeta/$($f.Name)" } else { $f.Name }
        # Siempre con LF y sin BOM: así el SHA-256 coincide con lo que se descarga de GitHub
        $texto = [System.IO.File]::ReadAllText($f.FullName, $utf8).TrimStart([char]0xFEFF).Replace("`r`n", "`n")
        try { $null = $texto | ConvertFrom-Json } catch { Write-Host "$ruta está mal escrito: $_"; exit 1 }
        $datos = $utf8.GetBytes($texto)
        $hash = -join ($sha.ComputeHash($datos) | ForEach-Object { $_.ToString("x2") })
        $archivos += [pscustomobject]@{ path = $ruta; sha256 = $hash; bytes = $datos.Length }
    }
}
$rutas = [string[]]($archivos | ForEach-Object { $_.path })
[Array]::Sort($rutas, [System.StringComparer]::Ordinal)
$archivos = foreach ($r in $rutas) { $archivos | Where-Object { $_.path -eq $r } }

$min = 1
$anterior = ""
if (Test-Path $manifiesto) {
    $viejo = [System.IO.File]::ReadAllText($manifiesto, $utf8) | ConvertFrom-Json
    $min = $viejo.minAppVersion
    $anterior = $viejo.version
    $a = ($viejo.files | ForEach-Object { "$($_.path) $($_.sha256)" }) -join "|"
    $b = ($archivos | ForEach-Object { "$($_.path) $($_.sha256)" }) -join "|"
    if ($a -eq $b) { Write-Host "Sin cambios: sigue la versión $anterior"; exit 0 }
}
$hoy = Get-Date
$version = "$($hoy.Year).$($hoy.Month).$($hoy.Day)"
if ($anterior -eq $version) { $version = "$version.1" }
elseif ($anterior.StartsWith("$version.")) { $version = "$version.$([int]$anterior.Substring($version.Length + 1) + 1)" }

$lineas = @("{", '  "schema": 1,', "  `"version`": `"$version`",", "  `"minAppVersion`": $min,", '  "files": [')
$i = 0
foreach ($x in $archivos) {
    $i++
    $coma = if ($i -lt @($archivos).Count) { "," } else { "" }
    $lineas += @("    {", "      `"path`": `"$($x.path)`",", "      `"sha256`": `"$($x.sha256)`",", "      `"bytes`": $($x.bytes)", "    }$coma")
}
$lineas += @("  ]", "}", "")
[System.IO.File]::WriteAllText($manifiesto, ($lineas -join "`n"), $utf8)
Write-Host "manifest.json: versión $version, $(@($archivos).Count) archivos"
