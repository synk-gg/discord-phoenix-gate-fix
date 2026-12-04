#Requires -Version 5.1
<#
.SYNOPSIS
   Desinstala Sunbird y deja Discord Phoenix como estaba.

.DESCRIPTION
   Ejecuta el launcher instalado con --uninstall. Borra los accesos directos,
   la entrada de inicio automático y %LOCALAPPDATA%\Sunbird. No toca Discord ni
   la sesión.

.EXAMPLE
   powershell -ExecutionPolicy Bypass -File .\uninstall.ps1
#>
[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"

$exe = Join-Path $env:LOCALAPPDATA "Sunbird\sunbird.exe"
if (-not (Test-Path $exe)) {
   Write-Host "Sunbird no está instalado en $exe"
   exit 0
}

Write-Host "Desinstalando Sunbird ..."
$proc = Start-Process -FilePath $exe -ArgumentList "--uninstall" -Wait -PassThru
if ($proc.ExitCode -ne 0) {
   throw "La desinstalación terminó con código $($proc.ExitCode)"
}

Write-Host "Listo. Discord Phoenix quedó sin el loader."
