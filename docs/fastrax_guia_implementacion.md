# Guía de Implementación - Integración Fastrax

## Resumen

Esta guía detalla la integración de la API mayorista de Fastrax con el ecosistema de dropshipping WooCommerce. La API de Fastrax proporciona 19 operaciones para gestión de catálogo de productos, sincronización de stock y cumplimiento de pedidos.

## Características Clave de la API

- **Autenticación**: Solicitudes POST con credenciales `cod` y `pas`
- **URL**: `https://sisfxapi.fastrax.com.py:60253/MarketPlace/production.php`
- **Formato**: Respuestas JSON, parámetros URL-encoded
- **Seguridad**: SSL requerido, whitelist de IP (una IP por usuario)
- **Sincronización**: Cada 5 minutos para stock y precios

## Configuración Realizada

### 1. Variables de Entorno (`.env`)

```bash
FASTRAX_API_URL=https://sisfxapi.fastrax.com.py:60253/MarketPlace/production.php
FASTRAX_CLIENT_ID=56137
FASTRAX_CLIENT_SECRET=#,@BZ6*k<qB&GUeH.trWS)zE4=+dzM
```

### 2. Configuración de Sincronización (`config/fastrax_config.json`)

- **Intervalo de stock**: 5 minutos
- **Margen por defecto**: 30%
- **Margen mínimo**: 15%
- **Redondeo**: Al múltiplo de 100 más cercano (Guaraníes)
- **Precios promocionales**: Habilitado

## Workflows de n8n Creados

### 1. Test de Conexión (`fastrax_test_connection.json`)

**Propósito**: Verificar conectividad y credenciales

**Operación**: 10 (Versión de API)

**Uso**:
1. Importar en n8n
2. Ejecutar manualmente
3. Verificar respuesta exitosa

**Resultado esperado**:
- ✅ Conexión exitosa
- Versión de API: 1.1.8+
- Timestamp de solicitud y respuesta

### 2. Sincronización de Catálogo (`fastrax_catalog_sync.json`)

**Propósito**: Sincronización completa de productos

**Características**:
- ⏰ Ejecuta cada 5 minutos (automático)
- 📦 Procesa productos en lotes de 10
- 💰 Calcula precios con márgenes configurados
- 📊 Filtra solo productos activos con stock
- 🔄 Crea/actualiza productos en WooCommerce

**Flujo**:
1. Obtener stock y precios (Operación 98)
2. Filtrar productos activos con stock
3. Dividir en lotes de 10
4. Obtener detalles completos (Operación 2)
5. Calcular precios con margen
6. Mapear a formato WooCommerce
7. Crear/actualizar en WooCommerce

### 3. Sincronización de Categorías (`fastrax_categories_sync.json`)

**Propósito**: Importar categorías de Fastrax

**Operación**: 91 (Consultar Categorías)

**Características**:
- Soporta categorías en español y portugués
- Mantiene jerarquía (categorías padre/hijo)
- Guarda meta_description
- Almacena ID de Fastrax como metadata

### 4. Sincronización de Marcas (`fastrax_brands_sync.json`)

**Propósito**: Importar marcas de Fastrax

**Operación**: 92 (Consultar Marcas)

**Nota**: Las marcas se almacenan como metadata en productos, ya que WooCommerce no tiene taxonomía de marcas por defecto.

### 5. Sincronización de Imágenes (`fastrax_images_sync.json`)

**Propósito**: Descargar imágenes de productos y subirlas a WordPress

**Operación**: 94 (Imágenes en Base64)

**Estado**: ✅ **Completamente implementado**

**Características**:
- 🖼️ Descarga imágenes en formato base64 de Fastrax
- 📤 Convierte base64 a archivos binarios
- ☁️ Sube imágenes a WordPress Media Library
- 🔗 Asocia imágenes con productos WooCommerce
- 🎯 Filtra productos con menos de 3 imágenes
- ➕ Agrega nuevas imágenes sin sobrescribir las existentes

**Flujo completo**:
1. Obtener productos WooCommerce con SKU de Fastrax
2. Filtrar productos con menos de 3 imágenes
3. Dividir en lotes de 3 productos
4. Obtener imágenes base64 de Fastrax (Op 94)
5. Convertir base64 a archivos binarios
6. Subir cada imagen a WordPress Media Library
7. Obtener ID y URL de imagen subida
8. Combinar con imágenes existentes del producto
9. Actualizar producto WooCommerce con todas las imágenes

**Configuración requerida**: Ver sección "Configuración de Credenciales WordPress" más abajo.

## Funciones Helper Creadas

### 1. Calculadora de Precios (`fastrax_price_calculator.js`)

```javascript
calculatePrice(fastraxProduct, categoryName)
```

**Funcionalidad**:
- Aplica margen según categoría
- Maneja precios promocionales
- Redondea al múltiplo de 100
- Retorna precio regular y precio de oferta

### 2. Mapeador de Productos (`fastrax_product_mapper.js`)

```javascript
mapFastraxToWooCommerce(fastraxProduct, pricing)
```

**Funcionalidad**:
- Decodifica texto URL-encoded
- Parsea variaciones de productos
- Calcula stock total de todas las ubicaciones
- Extrae dimensiones y peso
- Mapea categorías y atributos

## Próximos Pasos

### Fase 1: Pruebas Iniciales

1. **Importar workflows en n8n**:
   - Navegar a `http://n8n.tienda.com`
   - Importar cada archivo `.json` desde `workflows/`

2. **Ejecutar test de conexión**:
   - Workflow: `Fastrax - Test de Conexión`
   - Verificar respuesta exitosa

3. **Sincronizar categorías y marcas**:
   - Ejecutar `Fastrax - Sincronizar Categorías`
   - Ejecutar `Fastrax - Sincronizar Marcas`
   - Verificar en WooCommerce admin

4. **Sincronización inicial de productos**:
   - Ejecutar manualmente `Fastrax - Sincronización de Catálogo`
   - Verificar productos creados en WooCommerce
   - Revisar precios calculados

### Fase 2: Configuración de Credenciales WooCommerce en n8n

Para que los workflows funcionen, necesitas configurar las credenciales de WooCommerce en n8n:

1. En n8n, ir a **Settings** → **Credentials**
2. Crear nueva credencial tipo **WooCommerce API**
3. Configurar:
   - **URL**: `https://tienda.com`
   - **Consumer Key**: (de WooCommerce → Settings → Advanced → REST API)
   - **Consumer Secret**: (de WooCommerce → Settings → Advanced → REST API)

### Fase 2.1: Configuración de Credenciales WordPress en n8n

**⚠️ Requerido para**: Workflow de sincronización de imágenes

Para subir imágenes a WordPress Media Library, necesitas configurar autenticación básica:

#### 1. Crear Application Password en WordPress

1. Ir a WordPress Admin → **Users** → **Profile**
2. Scroll hasta la sección **Application Passwords**
3. En "New Application Password Name", escribir: `n8n-image-upload`
4. Click en **Add New Application Password**
5. ⚠️ **IMPORTANTE**: Copiar la contraseña generada (solo se muestra una vez)
   - Ejemplo: `abcd 1234 efgh 5678 ijkl 9012`
   - Guardar en un lugar seguro

#### 2. Configurar credencial en n8n

1. En n8n, ir a **Settings** → **Credentials**
2. Click en **Add Credential**
3. Buscar y seleccionar **HTTP Basic Auth**
4. Configurar:
   - **Credential Name**: `WordPress Admin Auth`
   - **Username**: Tu usuario admin de WordPress (ejemplo: `admin`)
   - **Password**: La Application Password copiada **sin espacios**
     - Ejemplo: `abcd1234efgh5678ijkl9012`
5. Click en **Save**

#### 3. Asignar credencial al workflow

1. Abrir workflow **"Fastrax - Sincronizar Imágenes"**
2. Click en el nodo **"Subir a WordPress Media"**
3. En la sección "Authentication"
4. En "Credential for Basic Auth", seleccionar **WordPress Admin Auth**
5. Guardar workflow

### Fase 3: Monitoreo y Ajustes

1. **Verificar ejecuciones programadas**:
   - El workflow de catálogo se ejecutará cada 5 minutos
   - Revisar logs en n8n para errores

2. **Ajustar márgenes** (si es necesario):
   - Editar `config/fastrax_config.json`
   - Modificar `default_margin` o `category_margins`

3. **Optimizar rendimiento**:
   - Ajustar tamaño de lotes si hay timeouts
   - Modificar intervalo de sincronización si es necesario

## Operaciones Pendientes

Las siguientes operaciones están documentadas pero aún no implementadas:

### Gestión de Pedidos
- **Operación 12**: Crear pedido en Fastrax
- **Operación 13**: Consultar estado de pedido
- **Operación 15**: Facturar/confirmar pedido
- **Operación 16**: Cancelar pedido no facturado
- **Operación 31**: Consultar pedidos pendientes

### Detección de Cambios
- **Operación 99**: Productos modificados desde fecha
- **Operación 22**: Modificaciones de datos y saldos

Estas se implementarán en las siguientes fases del proyecto.

## Códigos de Error Comunes

| Código | Significado | Solución |
|--------|-------------|----------|
| **0** | OK | Éxito |
| **1** | Código de usuario incorrecto | Verificar `FASTRAX_CLIENT_ID` |
| **2** | Contraseña incorrecta | Verificar `FASTRAX_CLIENT_SECRET` |
| **5** | IP no autorizada | Contactar a Fastrax para whitelist |
| **6** | Exceso de solicitudes | Reducir frecuencia |
| **61** | SSL requerido | Usar HTTPS |

## Soporte y Documentación

- **Referencia API**: `docs/fastrax_api_reference.md`
- **Configuración**: `config/fastrax_config.json`
- **Workflows**: `workflows/fastrax_*.json`
- **Funciones**: `workflows/functions/fastrax_*.js`

## Notas Importantes

⚠️ **Desarrollo vs Producción**:
- En desarrollo, el whitelist de IP no es necesario
- En producción, contactar a Fastrax para autorizar la IP del servidor

💡 **Optimización**:
- Los productos sin stock o bloqueados se marcan como "draft" en WooCommerce
- El stock se suma de todas las ubicaciones (Ciudad del Este + Asunción)
- Los precios se recalculan en cada sincronización

🔒 **Seguridad**:
- Las credenciales están en `.env` (no commitear a Git)
- La contraseña contiene caracteres especiales, ya está correctamente configurada
