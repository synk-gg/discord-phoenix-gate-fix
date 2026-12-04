#Requires -Version 5.1
<#
.SYNOPSIS
   Instala Sunbird y abre Discord Phoenix sin la pantalla de access gate.

.DESCRIPTION
   Descarga el launcher oficial de Sunbird, verifica su CRC32 contra
   https://assets.sunbird.tools/version.json y lo ejecuta. El launcher instala
   phoenix.dll y arranca Discord Phoenix con el loader inyectado.

.EXAMPLE
   powershell -ExecutionPolicy Bypass -File .\install.ps1
#>
[CmdletBinding()]
param(
   [string]$Launcher = "sunbird-windows-x86_64.exe",
   [string]$VersionUrl = "https://assets.sunbird.tools/version.json",
   [string]$ReleaseUrl = "https://github.com/sunbird-tools/sunbird/releases/latest/download"
)

$ErrorActionPreference = "Stop"

function Get-Crc32 {
   param([byte[]]$Bytes)

   # Decimal literals: PowerShell 5.1 reads 0xEDB88320 as a negative Int32.
   $poly = [uint64]3988292384
   $mask = [uint64]4294967295

   $table = New-Object uint32[] 256
   for ($i = 0; $i -lt 256; $i++) {
      $c = [uint64]$i
      for ($k = 0; $k -lt 8; $k++) {
         if (($c -band 1) -ne 0) {
            $c = $poly -bxor ($c -shr 1)
         } else {
            $c = $c -shr 1
         }
         $c = $c -band $mask
      }
      $table[$i] = [uint32]$c
   }

   $crc = $mask
   foreach ($b in $Bytes) {
      $crc = [uint64]$table[[int](($crc -bxor $b) -band 255)] -bxor ($crc -shr 8)
      $crc = $crc -band $mask
   }
   return [uint32]($crc -bxor $mask)
}

Write-Host "Leyendo $VersionUrl ..."
$version = Invoke-RestMethod -Uri $VersionUrl -UseBasicParsing
$entry = $version.launcher_crcs.PSObject.Properties[$Launcher]
if ($null -eq $entry) {
   throw "version.json no lista $Launcher"
}
$expected = [uint32]$entry.Value

$tmp = Join-Path $env:TEMP $Launcher
$url = "$ReleaseUrl/$Launcher"

Write-Host "Descargando $url ..."
Invoke-WebRequest -Uri $url -OutFile $tmp -UseBasicParsing

$bytes = [System.IO.File]::ReadAllBytes($tmp)
if ($bytes.Length -lt 2 -or $bytes[0] -ne 0x4D -or $bytes[1] -ne 0x5A) {
   throw "El archivo descargado no es un ejecutable de Windows"
}

$crc = Get-Crc32 -Bytes $bytes
Write-Host "CRC32 $crc (esperado $expected)"
if ($crc -ne $expected) {
   Remove-Item $tmp -Force
   throw "El CRC32 no coincide. Descarga corrupta o modificada; se aborta."
}

Write-Host "Integridad OK. Instalando Sunbird y abriendo Discord Phoenix ..."
$proc = Start-Process -FilePath $tmp -Wait -PassThru
if ($proc.ExitCode -ne 0) {
   throw "El launcher terminó con código $($proc.ExitCode)"
}

Write-Host ""
Write-Host "Listo. De ahora en adelante abrí Discord desde el acceso directo de Sunbird,"
Write-Host "no desde el de Discord Phoenix."
