#Requires -Version 5.1
<#
.SYNOPSIS
   Instala Discord Phoenix si falta y lo abre con Sunbird, sin el access gate.

.DESCRIPTION
   Si Discord Phoenix no está en %LOCALAPPDATA%\DiscordPhoenix\app, baja el
   build que Sunbird soporta (update.sunbird.tools/discord.json), verifica su
   tamaño y SHA-256, lo descomprime y lo deja listo. Después descarga el
   launcher de Sunbird, verifica su CRC32 y lo ejecuta, que inyecta phoenix.dll
   y abre el gate.

   Necesita unos 1.6 GB libres en %TEMP% durante la instalación de Discord.

.EXAMPLE
   powershell -ExecutionPolicy Bypass -File .\install.ps1
#>
[CmdletBinding()]
param(
   [string]$Launcher = "sunbird-windows-x86_64.exe",
   [string]$VersionUrl = "https://assets.sunbird.tools/version.json",
   [string]$ReleaseUrl = "https://github.com/sunbird-tools/sunbird/releases/latest/download",
   [string]$BuildsUrl = "https://update.sunbird.tools/discord.json",
   [string]$BrotliZipUrl = "https://github.com/google/brotli/releases/download/v1.2.1/brotli-x64-windows-static.zip",
   [string]$BrotliZipSha256 = "9556acc3223662402cbc5b1a3fa3c4328badf231a7ed1be7128fc6750207188e"
)

$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"

$PhoenixHome = Join-Path $env:LOCALAPPDATA "DiscordPhoenix"
$AppDir = Join-Path $PhoenixHome "app"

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

function Get-FileSha256 {
   param([string]$Path)
   return (Get-FileHash -Path $Path -Algorithm SHA256).Hash.ToLower()
}

function Get-DiscordClient {
   param([string]$App)

   $packaging = Join-Path $App "discord-packaging.json"
   if (Test-Path $packaging) {
      try {
         $json = Get-Content $packaging -Raw | ConvertFrom-Json
         $name = $json.runtime_executable
         if ($name -and (Split-Path $name -Leaf) -eq $name) {
            $exe = Join-Path $App $name
            if (Test-Path $exe) { return $exe }
         }
      } catch {
         # Un packaging ilegible cae a los nombres conocidos.
      }
   }
   foreach ($name in @("Discord.exe", "DiscordDevelopment.exe")) {
      $exe = Join-Path $App $name
      if (Test-Path $exe) { return $exe }
   }
   return $null
}

function Install-DiscordPhoenix {
   if (-not (Get-Command tar.exe -ErrorAction SilentlyContinue)) {
      throw "Windows no tiene tar.exe. Actualizá Windows 10 u 11 y volvé a intentar."
   }

   Write-Host "Discord Phoenix no está instalado. Buscando el build que Sunbird soporta..."
   $builds = Invoke-RestMethod -Uri $BuildsUrl -UseBasicParsing
   $entry = $builds.distros.PSObject.Properties["windows-x86_64"]
   if ($null -eq $entry) {
      throw "discord.json no lista un build para windows-x86_64"
   }
   $distro = $entry.Value

   $tmp = Join-Path $env:TEMP "sunbird-discord-install"
   if (Test-Path $tmp) { Remove-Item $tmp -Recurse -Force }
   New-Item -ItemType Directory -Force -Path $tmp | Out-Null

   $package = Join-Path $tmp "discord.distro"
   Write-Host "Descargando Discord Phoenix $($distro.version) ($([math]::Round($distro.size / 1MB)) MB)..."
   Invoke-WebRequest -Uri $distro.url -OutFile $package -UseBasicParsing

   $size = (Get-Item $package).Length
   if ($size -ne [int64]$distro.size) {
      throw "El paquete de Discord mide $size bytes y discord.json espera $($distro.size)"
   }
   $hash = Get-FileSha256 -Path $package
   if ($hash -ne $distro.sha256) {
      throw "El SHA-256 del paquete de Discord no coincide. Se aborta."
   }

   $zip = Join-Path $tmp "brotli.zip"
   Write-Host "Descargando el descompresor brotli..."
   Invoke-WebRequest -Uri $BrotliZipUrl -OutFile $zip -UseBasicParsing
   if ((Get-FileSha256 -Path $zip) -ne $BrotliZipSha256) {
      throw "El SHA-256 de brotli no coincide. Se aborta."
   }
   Expand-Archive -Path $zip -DestinationPath (Join-Path $tmp "brotli") -Force
   $brotli = Join-Path $tmp "brotli\brotli.exe"
   if (-not (Test-Path $brotli)) {
      throw "El zip de brotli no trae brotli.exe"
   }

   $archive = Join-Path $tmp "discord.tar"
   Write-Host "Descomprimiendo..."
   & $brotli -d -f -o $archive $package
   if ($LASTEXITCODE -ne 0) {
      throw "brotli terminó con código $LASTEXITCODE"
   }
   Remove-Item $package -Force

   $staging = Join-Path $tmp "staging"
   New-Item -ItemType Directory -Force -Path $staging | Out-Null
   tar -xf $archive -C $staging
   if ($LASTEXITCODE -ne 0) {
      throw "tar terminó con código $LASTEXITCODE"
   }
   Remove-Item $archive -Force

   $files = Join-Path $staging "files"
   if (-not (Test-Path $files)) {
      throw "El paquete de Discord no trae la carpeta files"
   }

   Write-Host "Instalando en $AppDir ..."
   New-Item -ItemType Directory -Force -Path $AppDir | Out-Null
   Copy-Item -Path (Join-Path $files "*") -Destination $AppDir -Recurse -Force
   Remove-Item $tmp -Recurse -Force

   if ($null -eq (Get-DiscordClient -App $AppDir)) {
      throw "La instalación terminó pero no encuentro el ejecutable de Discord Phoenix"
   }
   Write-Host "Discord Phoenix $($distro.version) instalado."
}

# 1. Discord Phoenix: instalarlo si falta.
$client = Get-DiscordClient -App $AppDir
if ($null -eq $client) {
   Install-DiscordPhoenix
   $client = Get-DiscordClient -App $AppDir
} else {
   Write-Host "Discord Phoenix encontrado: $client"
}

# 2. Sunbird: descargar, verificar y abrir Discord con el loader.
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

Write-Host "Integridad OK. Abriendo Discord Phoenix con Sunbird ..."
$proc = Start-Process -FilePath $tmp -Wait -PassThru
if ($proc.ExitCode -ne 0) {
   throw "El launcher terminó con código $($proc.ExitCode)"
}

Write-Host ""
Write-Host "Listo. De ahora en adelante abrí Discord desde el acceso directo de Sunbird,"
Write-Host "no desde el de Discord Phoenix."
