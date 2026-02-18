# Guía de Pruebas Locales (Windows)

Esta guía te permitirá levantar todo el ecosistema en tu PC con Windows utilizando Docker Desktop.

## 1. Prerrequisitos
1.  **Docker Desktop**: Tener instalado y corriendo Docker Desktop.
    *   Asegúrate de que está usando **WSL 2** (recomendado) o Hyper-V.
2.  **PowerShell**: Para ejecutar el script de preparación.
3.  **Git Bash** (Opcional): Útil si prefieres comandos de Linux, pero usaremos PowerShell aquí.

## 2. Preparación del Entorno

### Paso 1: Crear Estructura de Carpetas
Ejecuta el script de PowerShell `setup.ps1` para crear las carpetas necesarias donde se guardarán los datos.
1. Abre PowerShell en la carpeta del proyecto.
2. Ejecuta:
   ```powershell
   ./setup.ps1
   ```

### Paso 2: Configurar Variables de Entorno
1. Copia el archivo de ejemplo:
   ```powershell
   Copy-Item .env.example .env
   ```
2. Edita el archivo `.env` con un editor de texto (Notepad, VS Code).
   *   **Importante**: Para pruebas locales, cambiaremos los dominios para que apunten a local.
   *   Mantén `DOMAIN_NAME=tienda.com` (lo "engañaremos" usando el archivo hosts).

### Paso 3: Configurar "Hosts" (DNS Local)
Para que `tienda.com` y `n8n.tienda.com` funcionen en tu navegador local, debemos modificar el archivo `hosts`.

1. Abre el **Bloc de Notas (Notepad)** como **Administrador**.
2. Abre el archivo: `C:\Windows\System32\drivers\etc\hosts`
3. Agrega las siguientes líneas al final:
   ```text
   127.0.0.1 tienda.com
   127.0.0.1 www.tienda.com
   127.0.0.1 n8n.tienda.com
   127.0.0.1 status.tienda.com
   ```
4. Guarda y cierra.

## 3. Despliegue con Docker

Desde PowerShell en la carpeta del proyecto:

```powershell
docker-compose up -d
```

Espera unos minutos a que descarguen las imágenes y arranquen los contenedores.

## 4. Validación y Acceso

### Acceso a Nginx Proxy Manager (NPM)
1. Ve a `http://localhost:81` (Puerto de administración).
2. Login: `admin@example.com` / `changeme`.
3. Configura los Proxy Hosts apuntando a los nombres de servicio de Docker:
   *   **n8n**:
       *   Scheme: `http`
       *   Forward Hostname: `n8n`
       *   Forward Port: `5678`
       *   **IMPORTANTE**: En local, Docker suele asignar IPs internas. Si NPM no conecta, asegúrate de que están en la misma red (ya lo están en `docker-compose`).
   *   **WordPress**:
       *   Scheme: `http`
       *   Forward Hostname: `wp_nginx`
       *   Forward Port: `80`

### Acceso a la Tienda
Una vez configurado NPM, entra a `http://tienda.com`. Deberías ver la instalación de WordPress.

### Acceso a n8n
Entra a `http://n8n.tienda.com`. Debería pedirte crear usuario/password.

## 5. Solución de Problemas Comunes en Windows

**Error de "Line Endings" en scripts (.sh):**
Si el contenedor de Postgres falla diciendo que no encuentra `/docker-entrypoint-initdb.d/init-data.sh` o da error de sintaxis:
*   Docker en Windows a veces cambia los saltos de línea a CRLF. Los scripts de Linux necesitan LF.
*   Solución: Abre `scripts/init-data.sh` en VS Code -> Abajo a la derecha donde dice "CRLF", cámbialo a "LF" y guarda.

**Puertos Ocupados:**
Si el puerto 80 o 443 ya está en uso (ej. por IIS o Skype), tendrás que cambiar el puerto externo en `docker-compose.yml`.
*   Ejemplo: Cambiar `80:80` a `8080:80`.
*   Entonces entrarías a `http://localhost:8080` (y NPM requeriría configuración extra). Se recomienda liberar el puerto 80 para facilitar el uso de dominios locales.
