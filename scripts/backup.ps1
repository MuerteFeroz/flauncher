# Backs up the FLauncherPro project to Google Drive as a timestamped zip.
$ErrorActionPreference = "Stop"

$projectRoot = Split-Path -Parent $PSScriptRoot
$driveTarget = "G:\Mi unidad\PROYECTOS\F LAUNCHER PRO"
$stamp = Get-Date -Format "yyyyMMdd_HHmmss"
$zipName = "FLauncherPro_backup_$stamp.zip"
$zipPath = Join-Path $driveTarget $zipName

$driveRoot = "G:\Mi unidad\PROYECTOS"
if (-not (Test-Path $driveRoot)) {
    throw "No se encuentra Google Drive en '$driveRoot'. Comprueba que Google Drive para escritorio esté abierto."
}
New-Item -ItemType Directory -Force -Path $driveTarget | Out-Null

$exclude = @(".dart_tool", "build", ".gradle", "android\.gradle", "android\app\build")

$tempStage = Join-Path $env:TEMP "flauncherpro_stage_$stamp"
New-Item -ItemType Directory -Force -Path $tempStage | Out-Null

robocopy $projectRoot $tempStage /E /XD $exclude /NFL /NDL /NJH /NJS /NC /NS | Out-Null

Compress-Archive -Path "$tempStage\*" -DestinationPath $zipPath -Force
Remove-Item -Recurse -Force $tempStage

Write-Host "Backup creado: $zipPath"
