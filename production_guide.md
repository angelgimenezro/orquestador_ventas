# Guía de Producción y Mantenimiento

## 1. Hardenización de Seguridad (Hardening)

### WordPress
- **Desactivar XML-RPC**: Añade lo siguiente a tu configuración de Nginx o mediante un plugin para prevenir ataques de fuerza bruta.
- **Limitar Intentos de Login**: Instala un plugin de seguridad (ej. Wordfence o Limit Login Attempts).
- **Permisos de Archivos**: Asegúrate de que `wp-content` tenga permisos de escritura pero los archivos del núcleo (core) sean de solo lectura.

### Nginx Proxy Manager
- **Listas de Acceso**: Restringe el acceso a `n8n.tienda.com` y `status.tienda.com` a tu dirección IP si es posible, o añade Autenticación Básica en NPM para una capa extra de seguridad.

### Base de Datos
- Asegúrate de que los puertos `3306`, `5432`, `6379` **NO** estén expuestos en `docker-compose.yml` (elimina la sección `ports` de las bases de datos si solo se usan internamente). *Nota: El docker-compose proporcionado ya los mantiene internos.*

## 2. Backups Automatizados
Crea un script `scripts/backup.sh` y añádelo al crontab.

**Ejemplo de Script de Backup:**
```bash
#!/bin/bash
BACKUP_DIR="/backups"
DATE=$(date +%Y-%m-%d)

# Backup MariaDB
docker exec wp_db mysqldump -u root -p${MYSQL_ROOT_PASSWORD} wordpress > $BACKUP_DIR/wp_db_$DATE.sql

# Backup Postgres
docker exec n8n_db pg_dump -U n8n_user n8n > $BACKUP_DIR/n8n_db_$DATE.sql

# Comprimir
gzip $BACKUP_DIR/*.sql

# Retención (Borrar más antiguos de 7 días)
find $BACKUP_DIR -type f -mtime +7 -name '*.gz' -delete
```
Añadir a cron (`crontab -e`):
```cron
0 3 * * * /path/to/project/scripts/backup.sh
```

## 3. Monitoreo (Uptime Kuma)
- Añade monitores "HTTP(s)" para:
    - `https://tienda.com`
    - `https://n8n.tienda.com`
    - `https://api.fastrax.com.py` (Chequeo de fuente)
- **Notificaciones**: Configura webhooks de Telegram o Discord en Ajustes -> Notificaciones.

## 4. Escalabilidad y Rendimiento
- **Base de Datos**: Si los productos > 50,000, aumenta `innodb_buffer_pool_size` en MariaDB a 2G o 4G dependiendo de la RAM.
- **PHP**: Ajusta `pm.max_children` en la configuración de php-fpm si hay picos de tráfico.
- **n8n**: Si los flujos se atascan, aumenta la RAM para el contenedor (los procesos de node consumen memoria). Considera usar "Queue Mode" con Redis para los workers de n8n si escalas horizontalmente.
