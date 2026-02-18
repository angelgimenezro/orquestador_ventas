# Guía de Instalación: Despliegue de Servicios

## 1. Prerrequisitos
- **VPS**: Ubuntu 22.04 LTS (Recomendado: 4GB RAM / 2 vCPU mínimo).
- **Dominio**: Un dominio registrado (ej. `tienda.com`).
- **Registros DNS**: Apunta los siguientes registros A a la IP de tu VPS:
    - `@` (raíz) -> `tienda.com`
    - `www` -> `www.tienda.com`
    - `n8n` -> `n8n.tienda.com`
    - `status` -> `status.tienda.com`

## 2. Preparación del Servidor
Inicia sesión en tu VPS vía SSH y actualiza el sistema:
```bash
sudo apt update && sudo apt upgrade -y
```

Instala Docker y Docker Compose:
```bash
sudo apt install docker.io docker-compose-plugin -y
sudo systemctl enable --now docker
```

## 3. Configuración del Proyecto
Clona o sube los archivos del proyecto a `/opt/orquestador_ventas` (o tu ubicación preferida).

Ejecuta el script de configuración para crear la estructura de directorios:
```bash
chmod +x setup.sh
./setup.sh
```

## 4. Configuración del Entorno
Copia el archivo de ejemplo de variables de entorno:
```bash
cp .env.example .env
```
**CRÍTICO**: Edita `.env` y completa tus contraseñas y claves:
```bash
nano .env
```
- Establece contraseñas seguras para MySQL, Postgres, Redis y n8n.
- Configura los nombres de tu Dominio.
- Genera una clave de encriptación para `N8N_ENCRYPTION_KEY`.

## 5. Despliegue
Inicia todo el stack de servicios:
```bash
docker compose up -d
```
Verifica el estado:
```bash
docker compose ps
docker compose logs -f
```

## 6. Configuración SSL (Nginx Proxy Manager)
1. Navegue a `http://TU_IP:81`
2. Inicie sesión con las credenciales por defecto:
   - Email: `admin@example.com`
   - Password: `changeme`
3. Cambie las credenciales inmediatamente.
4. **Crear Proxy Hosts**:
   - **Dashboard**: `http://npm:81` (Interno) -> Exponer si es necesario o usar túnel SSH.
   - **WordPress**:
     - Dominio: `tienda.com`
     - Forward Hostname: `wp_nginx` (o `wp_webserver` según docker-compose)
     - Puerto: `80`
     - SSL: Solicitar nuevo certificado Let's Encrypt. Forzar SSL.
   - **n8n**:
     - Dominio: `n8n.tienda.com`
     - Forward Hostname: `n8n`
     - Puerto: `5678`
     - SSL: Solicitar nuevo. Websockets Support: **Activar**.
   - **Uptime Kuma**:
     - Dominio: `status.tienda.com`
     - Forward Hostname: `uptime-kuma`
     - Puerto: `3001`
     - SSL: Solicitar nuevo.

¡Tu ecosistema está en línea!
