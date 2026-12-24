# Backs up the FLauncherPro project to Google Drive as a timestamped zip.
$ErrorActionPreference = "Stop"

$projectRoot = Split-Path -Parent $PSScriptRoot
$driveTarget = "G:\Mi unidad\PROYECTOS"
$stamp = Get-Date -Format "yyyyMMdd_HHmmss"
$zipName = "FLauncherPro_backup_$stamp.zip"
$zipPath = Join-Path $driveTarget $zipName

if (-not (Test-Path $driveTarget)) {
    throw "No se encuentra Google Drive en '$driveTarget'. Comprueba que Google Drive para escritorio esté abierto."
}

$exclude = @(".dart_tool", "build", ".gradle", "android\.gradle", "android\app\build")

$tempStage = Join-Path $env:TEMP "flauncherpro_stage_$stamp"
New-Item -ItemType Directory -Force -Path $tempStage | Out-Null

robocopy $projectRoot $tempStage /E /XD $exclude /NFL /NDL /NJH /NJS /NC /NS | Out-Null

Compress-Archive -Path "$tempStage\*" -DestinationPath $zipPath -Force
Remove-Item -Recurse -Force $tempStage

Write-Host "Backup creado: $zipPath"
