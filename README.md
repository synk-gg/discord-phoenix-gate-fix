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

- Si falta, instala Discord Phoenix desde el build que Sunbird soporta (`0.1.0.2498`), verificando tamaño y SHA-256.
- Si ya está, lo detecta y lo usa tal cual.
- Instala el launcher oficial de Sunbird y deja `phoenix.dll` listo.
- Arranca Discord Phoenix con el loader inyectado, que abre el *access gate*.
- Verifica el CRC32 del launcher contra `assets.sunbird.tools/version.json` antes de ejecutarlo.
- No pide tu token, no toca tu cuenta y no modifica los archivos de Discord más allá de instalar el cliente si falta.

## Requisitos

- Windows 10 u 11, x86-64.
- PowerShell 5.1 o superior (viene con Windows).
- Conexión a internet la primera vez.
- Si Discord Phoenix falta: unos 1.6 GB libres en `%TEMP%` durante la instalación y unos 700 MB en disco para el cliente.
- `tar.exe`, que viene con Windows 10 y 11.

## Instalación

### Opción A: script (recomendada)

Descargá `install.ps1` de este repo y ejecutalo:

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

O en una sola línea, sin descargar nada a mano:

```powershell
irm https://raw.githubusercontent.com/synk-gg/discord-phoenix-gate-fix/main/install.ps1 | iex
```

El script:

1. Busca `%LOCALAPPDATA%\DiscordPhoenix\app`. Si no hay cliente, lee `update.sunbird.tools/discord.json`, baja el build que Sunbird soporta, verifica tamaño y SHA-256, lo descomprime con brotli y lo instala en esa carpeta.
2. Lee `assets.sunbird.tools/version.json` y obtiene el CRC32 esperado del launcher.
3. Descarga `sunbird-windows-x86_64.exe` desde el último release oficial.
4. Compara el CRC32; si no coincide, aborta.
5. Ejecuta el launcher, que instala Sunbird y abre Discord Phoenix con el loader.

Si Discord Phoenix ya está instalado, se salta el paso 1 y solo hace el bypass.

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

**La instalación de Discord Phoenix falla.**
Revisá el espacio libre en `%TEMP%` (1.6 GB) y que `tar.exe` exista. Si el SHA-256 no coincide, el paquete cambió: volvé a correr el script, que lee el pin actual de `discord.json`.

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
