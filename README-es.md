# Guía de CozyLife Command Line Interface

[English](./README.md) · [简体中文](./README.zh-CN.md)

Este repositorio contiene los ejecutables de CozyLife Command Line Interface para Linux, macOS y Windows. Descarga el archivo que corresponda a tu sistema y ejecútalo directamente. No necesitas instalar Go ni compilar el código fuente.

[Configuración de la conexión](#agentes-y-home-assistant) · [Hermes Agent](#hermes-agent) · [OpenClaw](#openclaw) · [n8n](#n8n) · [Claude Code](#claude-code) · [Codex](#codex) · [OpenAI Responses API](#openai-responses-api) · [Claude Messages API](#claude-messages-api) · [Home Assistant](#home-assistant)

**Aplicaciones web** · [ChatGPT en la web](#chatgpt-en-la-web) · [Google Gemini](#google-gemini) · [Claude.ai](#claudeai) · [Perplexity](#perplexity) · [Mistral Vibe Work](#mistral-vibe-work) · [Open WebUI](#open-webui)

## Funciones

- Obtener un token de cuenta con el código de verificación de identidad de la aplicación CozyLife y guardarlo en el equipo.
- Ver la lista de dispositivos y grupos, consultar los datos y el estado de cada dispositivo y revisar el historial de sus propiedades.
- Controlar dispositivos con un objeto en formato JavaScript Object Notation (JSON) o con el alias de una acción predefinida.
- Comprobar la configuración y la conexión a la nube con `doctor` y consultar los datos de compilación con `version`.
- Leer los resultados como texto o usar la salida estructurada en scripts.
- Ejecutar un servidor de Model Context Protocol (MCP) para que los clientes compatibles puedan realizar estas operaciones. El modo opcional `localnet` permite además detectar dispositivos en la red local y recibir actualizaciones de su estado.

Los comandos `device` usan el servicio en la nube de CozyLife y requieren un token de cuenta guardado en el equipo. Para detectar dispositivos en la red local, ejecuta `mcp localnet serve`. Los comandos `device` que ejecutes por separado seguirán usando la nube mientras el servidor esté en marcha.

## Selección del ejecutable

Ejecuta los comandos desde el directorio que contiene los ejecutables. Si tienes una copia del código fuente, usa `dist/`. Si has descargado este repositorio de distribución, usa el directorio raíz.

- Linux, x86-64 — `linux-amd64_cli`
- Linux, ARM64 — `linux-arm64_cli`
- Linux, x86 de 32 bits — `linux-386_cli`
- Linux, ARM de 32 bits — `linux-arm_cli`
- macOS, Intel — `darwin-amd64_cli`
- macOS, Apple Silicon — `darwin-arm64_cli`
- Windows, x86-64 — `windows-amd64_cli.exe`
- Windows, ARM64 — `windows-arm64_cli.exe`
- Windows, x86 de 32 bits — `windows-386_cli.exe`

Elige el archivo según tu sistema operativo y la arquitectura del procesador. Los nombres siguen el formato `<goos>-<goarch>_cli` y en Windows llevan la extensión `.exe`.

## Instalación mediante un script

### Descarga e instalación en una sola línea

Instala Git y ejecuta el comando correspondiente en un directorio que aún no contenga una carpeta llamada `CozyLife-cli`. El comando descarga el repositorio de distribución y ejecuta el instalador de tu sistema.

**Disponibilidad de los instaladores.** Los comandos de descarga requieren que `install.sh` e `install.ps1` estén publicados en la rama `main` de este repositorio. Si los enlaces a los scripts devuelven el código `404`, sigue las instrucciones de instalación desde archivos locales.

**Linux y macOS (Bash)**

```bash
git clone --depth 1 https://github.com/cozylife/CozyLife-cli.git CozyLife-cli && bash ./CozyLife-cli/install.sh
```

**Windows (Windows PowerShell 5.1 o PowerShell 7)**

```powershell
git clone --depth 1 https://github.com/cozylife/CozyLife-cli.git CozyLife-cli; if ($LASTEXITCODE -eq 0) { powershell -NoProfile -ExecutionPolicy Bypass -File .\CozyLife-cli\install.ps1 }
```

Al terminar la instalación, sigue las instrucciones que aparecen en pantalla para añadir el directorio de instalación a `PATH`. Más adelante se explica cómo inicializar la cuenta.

### Instalación desde archivos locales

Descarga [install.sh](./install.sh) (Linux y macOS) o [install.ps1](./install.ps1) (Windows) y el ejecutable de tu sistema en el mismo directorio. También puedes clonar este repositorio. Los scripts seleccionan automáticamente el ejecutable adecuado y ejecutan `version` antes de reemplazar una instalación existente. No descargan archivos, no inicializan la cuenta ni inician servicios. Tampoco modifican `PATH` ni los archivos de inicio del intérprete de comandos.

**Linux y macOS (Bash)**

```bash
bash ./install.sh && export PATH="$HOME/.local/bin:$PATH" && cozylife version
```

La ruta predeterminada del ejecutable es `~/.local/bin/cozylife`. Para que el comando esté disponible al abrir una nueva terminal, añade la línea `export PATH=...` que muestra el instalador a `~/.bashrc` (Bash), `~/.bash_profile` (sesiones de inicio de Bash) o `~/.zshrc` (Zsh). Para elegir otro directorio, ejecuta `bash ./install.sh --install-dir "$HOME/tools/cozylife/bin"` y añade ese directorio a `PATH`. Si instalas el programa para tu usuario, ejecuta el script sin `sudo`.

**Windows (Windows PowerShell 5.1 o PowerShell 7)**

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1; if ($LASTEXITCODE -eq 0) { $env:Path = "$env:LOCALAPPDATA\CozyLife\bin;$env:Path"; cozylife version }
```

La ruta predeterminada del ejecutable es `%LOCALAPPDATA%\CozyLife\bin\cozylife.exe`. Para que el comando esté disponible en nuevas terminales, añade el directorio del ejecutable a la variable `Path` de tu usuario en las variables de entorno de Windows. Para elegir otro directorio, usa `.\install.ps1 -InstallDir "$HOME\tools\cozylife\bin"`. Si la directiva de ejecución local bloquea el script, revisa su contenido y ejecuta `powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1`. El cambio solo afecta a ese proceso y la directiva de tu organización aún puede impedir la ejecución. El directorio predeterminado no requiere permisos de administrador.

Consulta las opciones con `bash ./install.sh --help` o `.\install.ps1 -Help`. Para actualizar el ejecutable, vuelve a ejecutar el script con el mismo directorio de instalación. En Windows, cierra primero todas las instancias del programa. La configuración de la cuenta se conserva en las rutas que se indican más adelante. Una vez instalado el programa, sustituye el nombre del ejecutable de cada plataforma en los ejemplos por `cozylife` o por su ruta completa. Ejecuta `init` con el programa instalado para que el campo `bin` guarde la ruta de instalación. Si ya has configurado la cuenta, solo necesitas repetir `init` para actualizar esa ruta.

## Inicialización de la cuenta

Abre la información de tu cuenta en la aplicación CozyLife y copia el código de verificación de identidad. Si ha caducado, solicita uno nuevo. Antes de ejecutar `init`, sustituye `your_auth_code` por el código en la variable `CL_AUTH_CODE`. Esta versión solo admite inglés y chino. Los ejemplos usan inglés (`CL_LOCALE=en`).

### Linux

Usa estos comandos para x86-64. Si tu procesador tiene otra arquitectura, cambia el nombre del ejecutable.

```bash
chmod +x ./linux-amd64_cli
./linux-amd64_cli version
export CL_AUTH_CODE='your_auth_code'
export CL_LOCALE=en
./linux-amd64_cli init
unset CL_AUTH_CODE
./linux-amd64_cli doctor
./linux-amd64_cli device ls
```

### macOS

Usa estos comandos para Apple Silicon. Si tu Mac tiene un procesador Intel, usa `./darwin-amd64_cli`.

```bash
chmod +x ./darwin-arm64_cli
./darwin-arm64_cli version
export CL_AUTH_CODE='your_auth_code'
export CL_LOCALE=en
./darwin-arm64_cli init
unset CL_AUTH_CODE
./darwin-arm64_cli doctor
./darwin-arm64_cli device ls
```

### Windows PowerShell

Usa estos comandos para x86-64. Si tu procesador tiene otra arquitectura, cambia el nombre del ejecutable.

```powershell
.\windows-amd64_cli.exe version
$env:CL_AUTH_CODE = "your_auth_code"
$env:CL_LOCALE = "en"
.\windows-amd64_cli.exe init
Remove-Item Env:CL_AUTH_CODE
.\windows-amd64_cli.exe doctor
.\windows-amd64_cli.exe device ls
```

En el símbolo del sistema de Windows (Command Prompt), configura las variables con `set CL_AUTH_CODE=your_auth_code` y `set CL_LOCALE=en`. Después de inicializar la cuenta, borra el código de verificación con `set CL_AUTH_CODE=`.

Cuando `init` finaliza correctamente, guarda el token de la cuenta en el archivo de configuración y la ruta absoluta del ejecutable en el campo `bin`. Los comandos posteriores reutilizan el token. También puedes ejecutar `version` y `doctor` antes de inicializar la cuenta. En ese caso, `doctor` te indicará que falta el token.

## Comandos para dispositivos

Los ejemplos usan el ejecutable de Linux para x86-64. En macOS o Windows, sustitúyelo por el archivo que corresponda a tu sistema. Sustituye `DEVICE_ID` por un identificador de dispositivo de la lista que devuelve `device ls`.

Con estos comandos puedes ver los dispositivos y grupos, consultar un dispositivo y revisar el historial de sus propiedades.

```bash
./linux-amd64_cli device ls --page 1 --count 50 --output json
./linux-amd64_cli device get DEVICE_ID --output json
./linux-amd64_cli device log DEVICE_ID --dpid 1 --dpid 2 --page 1 --page-count 20
```

En `device log` debes indicar al menos una vez la opción `--dpid`. Repítela para consultar varias propiedades. También puedes delimitar el intervalo con `--start-timestamp` y `--end-timestamp`.

Cada propiedad tiene un identificador de punto de datos (Data Point Identifier). Su significado, los valores que admite y los permisos de lectura y escritura dependen del tipo de dispositivo y del modelo del producto. Comprueba estos datos antes de enviar un comando de control.

Los siguientes comandos de Bash **cambian el estado del dispositivo**. El objeto `{"1":1}` ilustra la sintaxis. Que encienda el dispositivo depende de cómo estén definidas sus propiedades. Usa `switch_on_all` solo si el dispositivo admite los valores predefinidos de esa acción.

```bash
./linux-amd64_cli device set DEVICE_ID '{"1":1}'
./linux-amd64_cli device set-alias DEVICE_ID switch_on_all
```

Las claves del objeto deben ser cadenas de dígitos. Los intérpretes de comandos de Windows procesan las comillas de otra forma, por lo que quizá debas adaptar la sintaxis de Bash. Si el dispositivo admite el alias, puedes usarlo en PowerShell para evitar tener que escribir el objeto entre comillas.

```powershell
.\windows-amd64_cli.exe device set-alias DEVICE_ID switch_on_all
```

Los comandos de lectura `device ls`, `device get` y `device log` permiten configurar el tiempo de espera y los reintentos.

```bash
./linux-amd64_cli device get DEVICE_ID --timeout 15s --retry 0
```

La opción `--retry` indica el número de intentos adicionales. Para permitir reintentos con `device set`, añade `--retry-write`. Ninguna de estas opciones de reintento está disponible en `device set-alias`. Usa `--help` para consultar las opciones de cada comando.

## Configuración y formato de salida

El archivo de configuración se guarda de forma predeterminada en estas rutas.

- Linux y macOS — `~/.config/cli/config.json`
- Windows — `%USERPROFILE%\.config\cli\config.json` (en PowerShell, `$HOME\.config\cli\config.json`)

Para usar otro archivo de configuración, indica su ruta con `--config <path>`. Usa la misma ruta al inicializar la cuenta, ejecutar comandos e iniciar el servidor.

```bash
./linux-amd64_cli --config ./cozylife-config.json init
./linux-amd64_cli --config ./cozylife-config.json device ls
```

Vuelve a definir `CL_AUTH_CODE` antes de inicializar esta configuración. Mantén el archivo en privado porque contiene el token de tu cuenta.

**Opciones globales de esta versión**

- `--config <path>` selecciona el archivo de configuración.
- `--output text|json` permite elegir entre texto y salida estructurada.
- `--verbose` activa los registros detallados.
- `--help` muestra las instrucciones de uso.

Esta versión no admite `--debug`. Usa `--verbose` para obtener registros detallados.

**Variables de entorno**

- `CL_AUTH_CODE` contiene el código de verificación de identidad que usa `init`.
- `CL_OUTPUT` define el formato de salida (`text` o `json`).
- `CL_LOCALE` define el idioma de la ayuda y de las solicitudes (`en` o `zh`).
- `CL_HTTP_TIMEOUT_SECONDS` indica el tiempo de espera en segundos para las solicitudes a la nube.
- `CL_DEFAULT_PLATFORM` y `CL_DEFAULT_VERSION` indican la plataforma y la versión que se envían en las solicitudes a la nube.
- `CL_MCP_LISTEN` define la dirección de escucha en ambos modos del servidor.
- `CL_MCP_AUTH_TOKEN` contiene el token de acceso de los clientes en ambos modos del servidor.

Si el comando se ejecuta correctamente, la salida estructurada contiene `"result": 1` y un campo `data`. En caso de error, el comando devuelve `"result": 0` y `data.error`, y termina con un código de salida distinto de cero. Los comandos de dispositivo también pueden incluir un campo `meta` con códigos de error y datos sobre los intentos realizados.

Comprueba el código de salida antes de procesar la respuesta. Los errores de interpretación de los argumentos pueden aparecer como texto sin formato.

## Servidor de Model Context Protocol

Inicia este servicio opcional cuando un cliente compatible necesite usar las herramientas de CozyLife. Las demás operaciones de línea de comandos no requieren un servicio en segundo plano.

Ambos modos usan el mismo puerto, por lo que debes iniciar solo uno a la vez. Antes de iniciar el servidor, asigna tu propio token de acceso a `CL_MCP_AUTH_TOKEN`.

**Modo de servicio en la nube**

```bash
export CL_MCP_AUTH_TOKEN='replace-with-your-access-token'
./linux-amd64_cli mcp serve --listen 127.0.0.1:8787
```

**Modo de red local**

```bash
export CL_MCP_AUTH_TOKEN='replace-with-your-access-token'
./linux-amd64_cli mcp localnet serve --listen 127.0.0.1:8787
```

El modo de red local permite detectar dispositivos, usar la herramienta `cozylife_localnet_list` y recibir actualizaciones de estado. Ejecuta el servidor en la misma red local que los dispositivos. Las consultas y los comandos de control pueden usar una conexión local y recurrir a la nube cuando esté disponible. Para consultar la lista de dispositivos de la cuenta y el historial sigue siendo necesario acceder a la nube.

**Ejemplo de PowerShell para el modo de servicio en la nube**

```powershell
$env:CL_MCP_AUTH_TOKEN = "replace-with-your-access-token"
.\windows-amd64_cli.exe mcp serve --listen 127.0.0.1:8787
```

**Configuración del cliente**

- Usa el transporte Streamable Hypertext Transfer Protocol (HTTP).
- Conéctate a `http://127.0.0.1:8787/mcp`.
- Incluye la cabecera de solicitud `Authorization: Bearer <your-access-token>`.
- Para los clientes que aún usan el transporte Server-Sent Events, las rutas son `/sse` y `/sse/message`.

El token de acceso del cliente es distinto del código `CL_AUTH_CODE` y del token de cuenta de CozyLife guardado en el equipo. Define el token de acceso al iniciar el servidor y configura los clientes para que envíen el mismo valor. Aunque el servidor se haya iniciado correctamente, las operaciones en la nube que requieren autorización de la cuenta siguen necesitando las credenciales guardadas por `init`.

En los ejemplos, el servidor solo acepta conexiones del propio equipo. Para conectarte desde otro equipo, inicia el servidor con `--listen 0.0.0.0:8787` y usa la dirección real del servidor en el cliente. Si no configuras `--listen` ni `CL_MCP_LISTEN`, el servidor escucha en `0.0.0.0:8787`.

El servidor no incorpora Transport Layer Security. Si accedes desde una red que no es de confianza, usa un proxy inverso que cifre la conexión.

Abre otra terminal de Bash, asigna el mismo valor a `CL_MCP_AUTH_TOKEN` y consulta la lista de herramientas.

```bash
export CL_MCP_AUTH_TOKEN='replace-with-your-access-token'
curl --fail-with-body --silent --show-error \
  http://127.0.0.1:8787/mcp \
  -H "Authorization: Bearer $CL_MCP_AUTH_TOKEN" \
  -H 'Accept: application/json, text/event-stream' \
  -H 'Content-Type: application/json' \
  -d '{"jsonrpc":"2.0","id":1,"method":"tools/list"}'
```

En el modo de servicio en la nube, la lista incluye ocho herramientas (`cozylife_init`, `cozylife_doctor`, `cozylife_device_list`, `cozylife_device_get`, `cozylife_device_log`, `cozylife_device_set`, `cozylife_device_set_alias` y `cozylife_dpid_lookup`).

Si faltan las credenciales o son incorrectas, el servidor devuelve el código de estado `401`. Pulsa `Ctrl+C` para detener el servidor cuando se ejecute en primer plano.

## Agentes y Home Assistant

Ejecuta `init` con tu código de verificación de identidad de CozyLife. Asigna a `CL_MCP_AUTH_TOKEN` un secreto independiente que compartirás con el cliente. Inicia el servidor y déjalo en ejecución. En Linux x86-64, usa `./linux-amd64_cli mcp serve --listen 127.0.0.1:8787` para acceder a los dispositivos a través de la nube. Para detectarlos en la red local, sustituye `mcp serve` por `mcp localnet serve`.

- **Mismo equipo y mismo espacio de nombres de red.** Usa `http://127.0.0.1:8787/mcp`.
- **Otro equipo o contenedor.** Configura el servidor para que escuche en una dirección privada accesible desde el cliente y usa `http://<server-private-address>:8787/mcp`. Dentro de un contenedor, `127.0.0.1` suele apuntar al propio contenedor.
- **Despliegue en la nube.** Si solo accedes a los dispositivos a través de la nube, puedes ejecutar el servidor y el agente en el mismo equipo en la nube. Para detectar dispositivos en la red local, ejecuta `mcp localnet serve` en la red de los dispositivos y conéctate mediante una red privada o un proxy inverso con cifrado. No expongas el puerto `8787` a Internet.

Para probar la conexión por primera vez, pide al agente que llame a `cozylife_dpid_lookup` con `{"pid":"0GaoKo"}`. Si la llamada se completa correctamente, devuelve los campos `pid` y `dpids` del modelo sin modificar el estado de los dispositivos.

**Comparte el token solo con clientes de confianza.** Los filtros del cliente no limitan los permisos que el token concede en el servidor.

- Para consultar dispositivos, añade `cozylife_device_list` o `cozylife_device_get` solo si confías en el agente y en el proveedor del modelo para manejar las claves de los dispositivos (`device_key`) y sus direcciones de red. Ambas herramientas pueden devolver estos datos.
- Para controlar dispositivos, añade `cozylife_device_set` o `cozylife_device_set_alias` según lo necesites. Confirma el dispositivo y la acción antes de ejecutar el comando.

### Hermes Agent

En el entorno de Hermes Agent o en `~/.hermes/.env`, asigna a `CL_MCP_AUTH_TOKEN` el mismo valor que en el servidor. Incorpora la siguiente configuración a [`~/.hermes/config.yaml`](https://hermesagent.com/docs/user-guide/features/mcp) y ajusta `url` según tu instalación.

```yaml
mcp_servers:
  cozylife:
    url: "http://127.0.0.1:8787/mcp"
    headers:
      Authorization: "Bearer ${CL_MCP_AUTH_TOKEN}"
    tools:
      include: [cozylife_dpid_lookup]
      resources: false
```

Ejecuta `hermes mcp test cozylife` para comprobar la conexión. Este comando puede mostrar todas las herramientas que ofrece el servidor. Antes de comprobar cuáles puede usar el agente, inicia una sesión nueva o ejecuta `/reload mcp`.

### OpenClaw

En el entorno del proceso de OpenClaw Gateway, asigna a `CL_MCP_AUTH_TOKEN` el mismo valor que en el servidor. Incorpora la siguiente configuración a [`~/.openclaw/openclaw.json`](https://docs.openclaw.ai/gateway/config-extensions#mcp). Asegúrate de que OpenClaw Gateway pueda acceder a la dirección indicada en `url`.

```json
{
  "mcp": {
    "servers": {
      "cozylife": {
        "url": "http://127.0.0.1:8787/mcp",
        "transport": "streamable-http",
        "headers": { "Authorization": "Bearer ${CL_MCP_AUTH_TOKEN}" },
        "toolFilter": {
          "include": ["cozylife_dpid_lookup"]
        }
      }
    }
  }
}
```

Ejecuta `openclaw mcp doctor cozylife` para comprobar la configuración. Si OpenClaw Gateway está en marcha, prueba la consulta del modelo de dispositivo en una sesión nueva. Si está detenido, ejecuta [`openclaw mcp probe cozylife --json`](https://docs.openclaw.ai/cli/mcp/registry) en una terminal con la misma variable de entorno. Con esta configuración, la lista `tools` solo debería contener `cozylife__cozylife_dpid_lookup`.

### n8n

Ambos nodos se probaron en una instalación propia de n8n 2.50.16. En **Server Transport**, elige **HTTP Streamable** y en **Authentication**, selecciona **Bearer Auth**. En el campo **Bearer Token** de la credencial, introduce el valor de `CL_MCP_AUTH_TOKEN` sin el prefijo `Bearer `.

- **Flujo de trabajo.** Añade [MCP Client](https://docs.n8n.io/integrations/builtin/core-nodes/n8n-nodes-langchain.mcpclient/) después de un disparador. En **MCP Endpoint URL**, introduce `http://127.0.0.1:8787/mcp`. Selecciona `cozylife_dpid_lookup` en **Tool**, elige **JSON** en **Input Mode** e introduce `{"pid":"0GaoKo"}`. Ejecuta el nodo y comprueba los campos `structuredContent.pid` y `structuredContent.dpids` de la salida.
- **Agente.** Conecta [MCP Client Tool](https://docs.n8n.io/integrations/builtin/cluster-nodes/sub-nodes/n8n-nodes-langchain.toolmcp/) al puerto **Tool** de **AI Agent**. Introduce la misma dirección en **Endpoint**. En **Tools to Include**, elige **Selected** y selecciona expresamente `cozylife_dpid_lookup`. Pide al agente que consulte el modelo `0GaoKo` y comprueba el resultado de la herramienta en el registro de ejecución.

Si ejecutas n8n en Docker, usa una dirección accesible desde el contenedor. Para n8n Cloud, usa una dirección accesible desde la nube, como `https://<domain>/mcp`.

### Claude Code

En la terminal desde la que inicias Claude Code, asigna a `CL_MCP_AUTH_TOKEN` el mismo valor que en el servidor. Incorpora la siguiente configuración al archivo [`.mcp.json`](https://code.claude.com/docs/en/mcp) de la raíz del proyecto. Conserva la referencia a la variable de entorno.

```json
{
  "mcpServers": {
    "cozylife": {
      "type": "http",
      "url": "http://127.0.0.1:8787/mcp",
      "headers": { "Authorization": "Bearer ${CL_MCP_AUTH_TOKEN}" }
    }
  }
}
```

Ejecuta `claude` en el directorio del proyecto, revisa la configuración del servidor `cozylife` y apruébala. Comprueba la conexión y las herramientas con `/mcp` o ejecuta `claude mcp list` en una terminal. Con esta configuración, Claude Code detecta todas las herramientas que ofrece el servidor. En la primera prueba, autoriza solo la consulta del modelo de dispositivo. Usa los [permisos de Claude Code](https://code.claude.com/docs/en/permissions) para restringir el uso de las demás herramientas.

### Codex

**Conexión al servidor.** Define `CL_MCP_AUTH_TOKEN` en el entorno desde el que inicias Codex e incorpora la siguiente configuración a [`~/.codex/config.toml`](https://developers.openai.com/codex/mcp/).

```toml
[mcp_servers.cozylife]
url = "http://127.0.0.1:8787/mcp"
bearer_token_env_var = "CL_MCP_AUTH_TOKEN"
enabled_tools = ["cozylife_dpid_lookup"]
```

Ejecuta `codex mcp get cozylife` para comprobar la configuración. Inicia una sesión nueva de Codex, revisa las herramientas con `/mcp` y consulta el modelo de dispositivo. La lista `enabled_tools` solo se aplica a esta conexión.

**Ejecución directa de comandos locales.** Si ejecutaste `init` con el programa instalado, también puedes iniciar Codex en este repositorio e invocar la [habilidad de control de dispositivos](./.agents/skills/cozylife-device-cli-binary/SKILL.md) con `$cozylife-device-cli-binary`. Esta habilidad lee el campo `bin` de `~/.config/cli/config.json` y ejecuta los comandos de dispositivo sin necesidad de un servidor. Para usarla en otros proyectos, copia todo el directorio `.agents/skills/cozylife-device-cli-binary` en `~/.agents/skills/`, tal como se indica en la [guía de habilidades de Codex](https://developers.openai.com/codex/skills/).

### ChatGPT en la web

Para consultar o controlar dispositivos desde un chat, conecta ChatGPT al servidor de Model Context Protocol de CozyLife. Instalar la habilidad local de este repositorio por sí sola no conecta ChatGPT con tus dispositivos.

[OpenAI confirma el acceso de lectura y escritura](https://help.openai.com/en/articles/12584461-connecting-custom-mcp-servers-in-chatgpt) en los espacios de trabajo Business, Enterprise y Edu. En Business solo los administradores y propietarios pueden crear conexiones. En Enterprise y Edu los administradores también pueden autorizar a miembros concretos. La página actual de Plugins no requiere activar primero el modo de desarrollador.

#### Prueba con una sola cuenta mediante Secure MCP Tunnel

**Mantén la conexión privada.** El cliente del túnel envía un token Bearer fijo a CozyLife. Quien pueda usar esta conexión tendrá los permisos de la misma cuenta de CozyLife. Restringe el acceso al túnel y al complemento. No compartas ni publiques este complemento.

1. En un servidor Linux x86-64, [inicializa la cuenta](#inicialización-de-la-cuenta). Sigue las [instrucciones del servidor](#servidor-de-model-context-protocol) para asignar un token independiente a `CL_MCP_AUTH_TOKEN`. Ejecuta `./linux-amd64_cli mcp serve --listen 127.0.0.1:8787` y déjalo en ejecución. No expongas el puerto `8787` a Internet.
2. Instala `tunnel-client` siguiendo la [guía de Secure MCP Tunnel](https://developers.openai.com/api/docs/guides/secure-mcp-tunnels). Crea un túnel en [OpenAI Platform](https://platform.openai.com/settings/organization/tunnels) y asócialo al espacio de trabajo de ChatGPT. Para crearlo necesitas **Tunnels Read + Manage**. Para seleccionarlo y ejecutarlo necesitas **Tunnels Read + Use**.
3. Abre otra terminal de Bash en el mismo servidor. Cuando se te solicite, introduce el identificador del túnel, la [clave de ejecución de OpenAI](https://platform.openai.com/settings/organization/api-keys) y el token del paso 1 sin prefijo. Deja abierta esta terminal.

   ```bash
   read -rp 'OpenAI tunnel_id: ' CONTROL_PLANE_TUNNEL_ID
   read -rsp 'OpenAI runtime key: ' CONTROL_PLANE_API_KEY && echo
   read -rsp 'CozyLife CL_MCP_AUTH_TOKEN: ' CL_MCP_AUTH_TOKEN && echo
   export CONTROL_PLANE_TUNNEL_ID CONTROL_PLANE_API_KEY
   export MCP_SERVER_URL='http://127.0.0.1:8787/mcp'
   export MCP_OAUTH_DISCOVERY=disabled
   export CL_MCP_AUTH_HEADER="Bearer ${CL_MCP_AUTH_TOKEN:?}"
   export MCP_EXTRA_HEADERS='Authorization: env:CL_MCP_AUTH_HEADER'
   tunnel-client doctor --explain && tunnel-client run
   ```

   La prueba local se hizo con `tunnel-client` 0.0.23. La comprobación de conectividad de `doctor` puede indicar `PASS` incluso si recibe un código `401`. Verifica la conexión de ChatGPT con la llamada a la herramienta del paso 6.

4. Abre [ChatGPT Plugins](https://chatgpt.com/plugins) y selecciona **+ → Add custom MCP server**. En **Name**, escribe `CozyLife`. En **Description**, puedes escribir `Gestión y control de dispositivos domésticos inteligentes de CozyLife`. En **Connection**, elige **Tunnel** y selecciona el túnel o introduce el mismo `tunnel_id`.
5. En [**Authentication**](https://developers.openai.com/api/docs/guides/custom-mcp-server), elige **No authentication** solo para esta configuración de túnel privado. El [cliente local `tunnel-client` añade la cabecera de autorización](https://github.com/openai/tunnel-client/blob/v0.0.23/docs/configuration.md?plain=1#L867-L894) y CozyLife sigue comprobando el token. Lee y acepta la advertencia de riesgo, selecciona **Create as a plugin**, revisa las herramientas detectadas e instala el complemento.
6. [Inicia un nuevo chat](https://developers.openai.com/plugins/deploy/connect-chatgpt), escribe `@` y selecciona **CozyLife**. Pide primero que ejecute `cozylife_dpid_lookup` para el modelo `0GaoKo` y comprueba que la herramienta devuelva `pid` y `dpids`. Lee las [indicaciones sobre datos y permisos](#agentes-y-home-assistant) antes de consultar los dispositivos. Antes de aprobar un cambio, confirma el dispositivo, las propiedades compatibles y el valor deseado.

> @CozyLife Enumera todos mis dispositivos.
>
> @CozyLife ¿Qué dispositivos están desconectados?
>
> @CozyLife Enciende la luz del salón.
>
> @CozyLife Ajusta el brillo de la luz del dormitorio al 50 %.

#### Propuesta de despliegue para varios usuarios

Para varios usuarios, introduce en **Connection** la dirección de tu servicio mediante Hypertext Transfer Protocol Secure (por ejemplo, `https://mcp.example.com/mcp`) y selecciona **OAuth**. La herramienta de línea de comandos actual comprueba un token fijo. Un proxy inverso con cifrado por sí solo no permite autorizar a cada usuario. La propuesta siguiente requiere implementar el [flujo de OAuth 2.1 que exige OpenAI](https://developers.openai.com/plugins/build/auth) y comprobar los permisos de cada usuario sobre sus dispositivos. Puedes evaluar [Laravel Passport](https://laravel.com/php/docs/passport) como servidor de autorización.

```mermaid
flowchart TD
    Chat["ChatGPT"] <-->|User authorization| Auth["🔐 Laravel Passport"]
    Chat -->|User access token| Server["CozyLife Model Context Protocol Server"]
    Server -->|Authorized device command| Cloud["CozyLife Application Programming Interface"]
    Cloud --> Transport["Transmission Control Protocol Server"]
    Transport --> Device["CozyLife device"]
    classDef service fill:#e7f1ff,stroke:#24548e,color:#102a43
    class Chat,Auth,Server,Cloud,Transport,Device service
```

### Google Gemini y otras aplicaciones web

[Inicia el servidor de CozyLife](#servidor-de-model-context-protocol). Las plataformas alojadas en la nube necesitan una dirección cifrada a la que puedan acceder, como `https://mcp.example.com/mcp`. Sustituye el dominio y conserva la ruta `/mcp`. Configura el proxy inverso para que reenvíe la cabecera `Authorization` y mantén el puerto `8787` fuera de Internet. Si alojas Open WebUI en tu propia infraestructura, puedes usar una red privada.

**Prueba la conexión** pidiendo a la aplicación que use CozyLife para llamar únicamente a `cozylife_dpid_lookup` con `{"pid":"0GaoKo"}`. Comprueba que el resultado incluya `pid` y `dpids`. Esta consulta no modifica los dispositivos ni verifica el acceso a la cuenta. Revisa las [indicaciones sobre datos y permisos](#agentes-y-home-assistant) antes de habilitar la consulta o el control de dispositivos.

El token fijo es el valor de `CL_MCP_AUTH_TOKEN`. Introdúcelo solo en formularios de credenciales de confianza. No lo incluyas en el chat ni en la dirección. Todos los usuarios de esa conexión comparten los permisos de la cuenta. Consulta las [fuentes y los resultados de las pruebas locales](./docs/web-chat-references.md).

#### Google Gemini

La [opción para cuentas personales](https://support.google.com/gemini/answer/17209137?hl=en) solo está disponible en inglés para personas de 18 años o más en Estados Unidos con History activado. Para cuentas de trabajo y de centros educativos, consulta las opciones para organizaciones más abajo.

**Comprueba primero la autenticación.** Google no documenta un campo para introducir un token Bearer fijo en la web. Los pasos siguientes requieren un servicio que implemente OAuth. No se ha confirmado la conexión directa con solo `mcp serve` y un proxy inverso con cifrado. No uses `CL_MCP_AUTH_TOKEN` como **Client secret**.

1. Abre [Gemini](https://gemini.google.com/) y ve a **Settings → Connected Apps → Custom apps**. Si no aparece **Connected Apps**, busca esa opción en **Personal Intelligence**.
2. Introduce la dirección en **Add a custom app**. Si el servidor no permite el registro automático de clientes, abre **Advanced features → Show more** e introduce el [identificador y el secreto del cliente OAuth registrado](https://developers.google.com/connected-apps/mcp/dev-mode/usage). Pulsa **Next** y autoriza el acceso.
3. En el chat, escribe `@`, selecciona la aplicación y [consulta el modelo](#google-gemini-y-otras-aplicaciones-web). Puedes revisar las solicitudes y los resultados en **Gemini Apps Developer Mode → Event Log**. Las operaciones de escritura requieren confirmación manual.

En [Gemini Team](https://docs.cloud.google.com/gemini-enterprise/client/team/admin/custom-mcp-server), los administradores pueden configurar OAuth 2.0 desde **Library → Connectors → Add MCP Server**, verificar el acceso y crear la conexión. En [Gemini Enterprise](https://docs.cloud.google.com/gemini/enterprise/docs/connectors/custom-mcp-server/set-up-custom-mcp-server), elige **Custom MCP Server** en **Connected Data Stores → New data store** dentro de la aplicación correspondiente. Tras crear la conexión, actualiza las herramientas en **Actions** y habilita la consulta de modelo.

#### Claude.ai

Los [conectores personalizados](https://support.claude.com/en/articles/11175166-get-started-with-custom-connectors-using-remote-mcp) suelen conectarse desde la nube de Anthropic por el puerto `443` con cifrado. Las cuentas Free admiten un conector personalizado. En Team y Enterprise los añade un propietario. Enterprise también permite asignar esta función a roles personalizados.

1. Abre **Connectors → Add → Add custom connector**. Si el menú muestra **Custom → Web**, elige esa opción. Introduce la dirección y el nombre `CozyLife`, y pulsa **Continue**.
2. Revisa las [opciones de autenticación](https://claude.com/docs/connectors/custom/add-unlisted#authenticate-with-request-headers). Si aparece **API key**, selecciona **Authorization: Bearer** en **Send as** e introduce el valor de `CL_MCP_AUTH_TOKEN` sin prefijo. Si no aparece **API key**, elige **No sign-in** y añade `Authorization` en **Request headers** con el valor completo `Bearer <token>`, incluido el espacio.
3. Pulsa **Add** y luego **Connect** si aparece. Activa **CozyLife** en el [menú **+ → Connectors** del chat](https://support.claude.com/en/articles/11176164-use-connectors-to-extend-claude-s-capabilities) y [consulta el modelo](#google-gemini-y-otras-aplicaciones-web). Para la primera prueba, puedes seleccionar **Blocked** en las herramientas de control de dispositivos.

#### Perplexity

El [formulario web](https://www.perplexity.ai/help-center/en/articles/13915507-adding-custom-remote-connectors) acepta una clave fija en **API Key**. La guía no confirma si el formulario envía `Authorization: Bearer <token>` como requiere CozyLife. Sigue estos pasos para comprobar la compatibilidad.

1. En la barra lateral, abre **Plugins → Add custom → Add MCP connector → Remote**. Introduce el nombre `CozyLife` y la dirección del servicio. Los miembros de una organización necesitan permiso del administrador para añadir conectores personalizados.
2. En **Advanced**, selecciona **Streamable HTTP** en **Transport** y **API Key** en **Authentication**. Introduce el token sin prefijo. Lee y acepta la advertencia, pulsa **Add as plugin** y luego **Connect** si aparece.
3. Comprueba que el conector figure como **Connected** en **Plugins → Installed**. Selecciona **CozyLife** desde [**+ → Use a plugin** en un chat normal](https://www.perplexity.ai/help-center/en/articles/2026091802-troubleshooting-connectors) o escribe `/` y selecciónalo en **Plugins** en Perplexity Computer. [Consulta primero el modelo](#google-gemini-y-otras-aplicaciones-web). Si recibes `401`, revisa el token y la cabecera de autorización que reenvía el proxy. Mantén la autenticación activada.
4. Antes de habilitar el control de dispositivos, selecciona [**Always ask**](https://www.perplexity.ai/changelog/computer-in-email-gpt-5-6-terra-luna-and-grok-4-6) para esas herramientas en los detalles del conector y aprueba solo la acción actual.

#### Mistral Vibe Work

Para [añadir un conector personalizado](https://docs.mistral.ai/vibe/work/web/connectors/mcp-connectors) se necesitan permisos de administrador. En Free y Pro, el propietario de la cuenta es el administrador por defecto.

1. Abre **Connectors → + Add Connector → Custom MCP Connector**. Escribe `CozyLife` en **Connector name** y la dirección cifrada del servicio con certificado válido en **Server URL**.
2. Pulsa **Connect**. Work detecta el método de autenticación. Cuando solicite **HTTP Bearer Token**, introduce el token sin prefijo.
3. Revisa las herramientas en **Connectors → My Connectors → CozyLife → Functions**. Para aprobar cada llamada, deja **Always allow** desactivado en las herramientas de control de dispositivos. En la barra lateral de [Vibe en la web](https://docs.mistral.ai/getting-started/quickstarts/vibe-work/first-task), elige **Work**, solicita la [consulta del modelo](#google-gemini-y-otras-aplicaciones-web) y comprueba el resultado.

#### Open WebUI

El [servidor de Open WebUI](https://docs.openwebui.com/features/tools/mcp/) establece la conexión con CozyLife. Si ambos comparten el mismo espacio de red, usa `http://127.0.0.1:8787/mcp`. Si se ejecutan en contenedores distintos, usa una dirección accesible desde el servidor de Open WebUI.

1. Como administrador, abre **Settings → Integrations → Tools**, pulsa **+** junto a **Connectors** y elige **MCP (Streamable HTTP)**.
2. Introduce la dirección del servicio. En **Connection ID**, escribe `cozylife`. Selecciona **Bearer** en **Auth** e introduce el token sin prefijo en **Key**. Limita **Access** a usuarios de confianza. En **Advanced → Function Name Filter List**, escribe únicamente `cozylife_dpid_lookup`, sin el prefijo de la conexión.
3. Pulsa **Verify Connection → Save**. En el chat, activa la conexión desde **+ → Tools** y [consulta el modelo](#google-gemini-y-otras-aplicaciones-web).
4. De forma predeterminada las herramientas pueden ejecutarse de inmediato. Para confirmar cada llamada, el administrador debe activar la función experimental [**Tool Permissions**](https://docs.openwebui.com/features/tools/) en **Settings → Features**. En el chat, elige **+ → Tool Permissions → Ask for approval**. Después añade al filtro `cozylife_device_set` o `cozylife_device_set_alias` según necesites.

### Agentes alojados en la nube

Comprueba que la plataforma pueda acceder a la dirección del servidor y que admita Streamable Hypertext Transfer Protocol y la autenticación Bearer. Si usas un proxy inverso con cifrado, debe conservar la ruta `/mcp` y reenviar la cabecera `Authorization`.

#### OpenAI Responses API

Para usar [OpenAI Responses API](https://developers.openai.com/api/docs/guides/tools-connectors-mcp/) (Application Programming Interface), define en el entorno de tu aplicación la variable `CL_MCP_URL` con una dirección `https://<domain>/mcp` accesible desde OpenAI y `CL_MCP_AUTH_TOKEN` con el token sin prefijo. Añade este objeto de Python a la lista `tools` de la solicitud.

```python
import os

cozylife_tool = {
    "type": "mcp",
    "server_label": "cozylife",
    "server_url": os.environ["CL_MCP_URL"],
    "authorization": os.environ["CL_MCP_AUTH_TOKEN"],
    "allowed_tools": ["cozylife_dpid_lookup"],
    "require_approval": "always",
}
```

Cuando la aplicación reciba una solicitud `mcp_approval_request`, muestra al usuario la herramienta y sus argumentos para que los revise. Envía su decisión en una respuesta `mcp_approval_response`. Incluye el token en cada solicitud.

#### Claude Messages API

Para usar el [conector de Claude Messages API para Model Context Protocol](https://platform.claude.com/docs/en/agents-and-tools/mcp-connector), Anthropic debe poder acceder a `CL_MCP_URL` desde Internet. Usa un proxy inverso con cifrado en `https://<domain>/mcp`. Asigna a `CL_MCP_AUTH_TOKEN` el token del servidor sin prefijo y a `ANTHROPIC_API_KEY` tu clave de Anthropic. En `ANTHROPIC_MODEL`, indica un modelo disponible en tu cuenta que admita el conector.

Este ejemplo usa el paquete de Python de Anthropic (`anthropic`). Envía `mcp_servers` y el bloque `mcp_toolset` correspondiente en cada solicitud. El ejemplo solo habilita la consulta del modelo de dispositivo.

```python
import os
from anthropic import Anthropic

response = Anthropic().beta.messages.create(
    model=os.environ["ANTHROPIC_MODEL"],
    max_tokens=512,
    betas=["mcp-client-2025-11-20"],
    messages=[{"role": "user", "content": "Call cozylife_dpid_lookup with pid 0GaoKo."}],
    mcp_servers=[{
        "type": "url",
        "name": "cozylife",
        "url": os.environ["CL_MCP_URL"],
        "authorization_token": os.environ["CL_MCP_AUTH_TOKEN"],
    }],
    tools=[{
        "type": "mcp_toolset",
        "mcp_server_name": "cozylife",
        "default_config": {"enabled": False},
        "configs": {"cozylife_dpid_lookup": {"enabled": True}},
    }],
)
for block in response.content:
    if block.type == "mcp_tool_result":
        print(block.is_error, block.content)
```

Revisa el bloque `mcp_tool_result`. Si la consulta se completa correctamente, el campo `is_error` tiene el valor `False` y el resultado incluye el modelo `0GaoKo`. Si no aparece el bloque de resultados, comprueba si el modelo de Anthropic llamó a la herramienta.

### Home Assistant

1. Copia el directorio `cozylife` de la [integración personalizada de CozyLife](https://github.com/doit-open-org/hass_cozylife_with_cli). Comprueba que el archivo de manifiesto se encuentre en `<home-assistant-config>/custom_components/cozylife/manifest.json` y reinicia Home Assistant.
2. Ve a **Ajustes → Dispositivos y servicios → Añadir integración** y busca **CozyLife**. Introduce la dirección de `/mcp` a la que pueda acceder Home Assistant y el valor de `CL_MCP_AUTH_TOKEN` sin el prefijo `Bearer `. El intervalo de consulta predeterminado es de 30 segundos y el mínimo es de 5 segundos.
3. Comprueba los dispositivos y las entidades en la página de la integración. Los dos modos del servidor usan la misma configuración. La integración requiere la versión `2026-07-28` de Model Context Protocol. Home Assistant no inicia ni supervisa el servidor.

## Ayuda y solución de problemas

```bash
./linux-amd64_cli --help
./linux-amd64_cli device get --help
./linux-amd64_cli mcp localnet serve --help
./linux-amd64_cli doctor --output json
```

- Si falta el token de la cuenta, ejecuta `init` con un nuevo código de verificación y la misma ruta de configuración.
- Si el programa no reconoce `--debug`, elimina esa opción. Esta versión admite `--verbose`.
- Si el servidor no se inicia porque falta el token de acceso, define `CL_MCP_AUTH_TOKEN` o usa `--auth-token <value>`.
- Si el puerto ya está en uso, detén la otra instancia o elige otro puerto con `--listen`.
- Para configurar el autocompletado de comandos, consulta `completion bash --help`, `completion zsh --help`, `completion fish --help` o `completion powershell --help`.
