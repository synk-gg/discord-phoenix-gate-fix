# Discord Phoenix sin bloqueo de acceso

**Quita la pantalla "This app isn't available for your account" de Discord Phoenix en Windows usando Sunbird.**

[![Windows](https://img.shields.io/badge/Windows-10%20%2F%2011-0078D6?logo=windows&logoColor=white)](#requisitos)
[![PowerShell](https://img.shields.io/badge/PowerShell-5.1%2B-5391FE?logo=powershell&logoColor=white)](#instalacion)
[![Licencia](https://img.shields.io/badge/licencia-MIT-green)](LICENSE)

Si instalaste el cliente nuevo de Discord (Discord Phoenix, `0.1.0.x`) y al iniciar sesión te aparece:

> This app isn't available for your account
> This client is only available for select users. Log out to use another account.

esta guía lo resuelve. No es un mod del cliente ni un parche manual del `.exe`: se usa **Sunbird**, el loader que ya trae el bypass del *access gate* de Discord Phoenix, y un script que lo instala y verifica en un paso.

---

## Qué hace

- Instala el launcher oficial de Sunbird y deja `phoenix.dll` listo.
- Arranca Discord Phoenix con el loader inyectado, que abre el *access gate*.
- Verifica el CRC32 del launcher contra `assets.sunbird.tools/version.json` antes de ejecutarlo.
- No pide tu token, no toca tu cuenta y no modifica los archivos de Discord.

## Requisitos

- Windows 10 u 11, x86-64.
- Discord Phoenix instalado en `%LOCALAPPDATA%\DiscordPhoenix\app`.
- PowerShell 5.1 o superior (viene con Windows).
- Conexión a internet la primera vez (el loader se descarga solo).

## Instalación

### Opción A: script (recomendada)

Descargá `install.ps1` de este repo y ejecutalo:

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

O en una sola línea, sin descargar nada a mano:

```powershell
irm https://raw.githubusercontent.com/<tu-usuario>/<tu-repo>/main/install.ps1 | iex
```

El script:

1. Lee `version.json` y obtiene el CRC32 esperado del launcher.
2. Descarga `sunbird-windows-x86_64.exe` desde el último release oficial.
3. Compara el CRC32; si no coincide, aborta.
4. Ejecuta el launcher, que instala Sunbird y abre Discord Phoenix con el loader.

### Opción B: manual

1. Descargá `sunbird-windows-x86_64.exe` desde [el último release](https://github.com/sunbird-tools/sunbird/releases/latest).
2. Verificá el CRC32 contra `launcher_crcs` en <https://assets.sunbird.tools/version.json>.
3. Ejecutalo. Instala Sunbird en `%LOCALAPPDATA%\Sunbird` y arranca Discord.

## Uso diario

Abrí Discord **desde el acceso directo de Sunbird**, no desde el de Discord Phoenix.

- Acceso directo en el menú Inicio: `Sunbird`
- O directamente: `%LOCALAPPDATA%\Sunbird\sunbird.exe`

Si abrís `Discord Phoenix` por su cuenta, el loader no se inyecta y la pantalla vuelve.

## Verificar que funcionó

El cliente tiene que abrir directo en tu lista de amigos, sin el cartel. En la barra de título aparece el nombre del canal o `Amigos - Discord`.

Si querés confirmar por dentro, el loader escribe en stderr del proceso. Abriendo `sunbird.exe` desde una consola aparece:

```
[phoenix INFO] access gate: open
```

## Desinstalar

```powershell
& "$env:LOCALAPPDATA\Sunbird\sunbird.exe" --uninstall
```

Eso borra los accesos directos, la entrada de inicio automático y `%LOCALAPPDATA%\Sunbird`. No toca Discord ni tu sesión.

## Cómo funciona

Discord Phoenix decide si muestra la pantalla con `client_access::ClientAccessGate`. Sunbird inyecta `phoenix.dll` al arrancar el proceso y, antes de que Discord ejecute su propio código, reescribe la lectura del gate:

- `open_access_gate` en `crates/runtime-desktop/src/lib.rs` escribe `mov al, 2; ret` (x86-64) o `NO_GATE` (arm64), que significa "sin gate".
- El locator vive en `crates/sigs/src/locate.rs` y se ancla al literal `desktop_access_gate_blocked`.
- En arm64 también desactiva `client_access::enforced` para que lleguen las notificaciones.

Todo ocurre en el proceso local. El loader no manda credenciales a ningún lado y la sesión la sigue manejando Discord.

## Solución de problemas

**Sigue apareciendo la pantalla.**
Estás abriendo el acceso directo de Discord Phoenix. Cerrá Discord y abrí `Sunbird`.

**"Discord Phoenix is not installed in ...\DiscordPhoenix\app".**
Falta el cliente nuevo. Instalalo primero y volvé a abrir Sunbird.

**El antivirus bloquea el launcher.**
Es un ejecutable sin firma. Agregá una exclusión para `%LOCALAPPDATA%\Sunbird` y volvé a intentar.

**Discord se actualizó y volvió el cartel.**
El loader se actualiza solo en cada arranque. Abrí Sunbird de nuevo.

**Quiero volver atrás.**
Corré el comando de desinstalación de arriba.

## Aviso

Este repo no es de Discord ni de Sunbird. Es una guía de instalación del loader de Sunbird, que es software de terceros. Saltarse el *access gate* puede ir contra los Términos de Servicio de Discord y el acceso anticipado puede cambiar o cerrarse en cualquier momento. Usalo bajo tu responsabilidad y solo en tu propia cuenta.

## Créditos

- [Sunbird](https://sunbird.tools) y su código en [sunbird-tools/sunbird](https://github.com/sunbird-tools/sunbird): el loader y el bypass del gate.
- Discord, por el cliente.

## Licencia

Los scripts de este repo son MIT. Sunbird y Discord mantienen sus propias licencias.
