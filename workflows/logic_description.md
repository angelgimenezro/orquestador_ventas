# Lógica de Flujo n8n: Integración Fastrax

Este documento describe el flujo lógico para el workflow `fastrax_integration.json`.

## 1. Parámetros y Configuración
El flujo lee la configuración dinámica desde `/home/node/margins.json` (montado desde `./config/margins.json`).
**Claves Requeridas:**
- `dolar_custom_rate`: Cotización del Dólar (USD a PYG).
- `percentage_low_cost`: Margen para ítems de bajo costo.
- `percentage_medium_cost`: Margen para ítems de costo medio.
- `percentage_high_cost`: Margen para ítems de alto costo.
- `fixed_shipping_fee`: Costo de envío fijo a agregar.

## 2. Pasos del Flujo

### Disparador (Trigger)
- **Nodo**: Schedule Trigger
- **Intervalo**: Cada 4 horas.

### Autenticación
- **Nodo**: HTTP Request
- **Acción**: Autenticarse con la API de Fastrax.
- **Método**: POST (o GET dependiendo de la API) al endpoint de auth.
- **Salida**: Bearer Token.

### Obtención de Datos (Fetch)
- **Nodo**: HTTP Request
- **Auth**: Bearer Token del paso anterior.
- **Acción**: GET /products (o endpoint de catálogo similar).
- **Paginación**: Manejar paginación si es necesario (bucle o "Fetch All").

### Lógica y Transformación (Function/Code Node)
Para cada ítem en la respuesta válida:
1.  **Leer Config**: Cargar `margins.json`.
2.  **Calcular Costo en PYG**: `Costo_PYG = Costo_USD * DOLAR_CUSTOM_RATE`
3.  **Determinar Margen**:
    - Si `Costo_USD < threshold_low`: Usar `percentage_low_cost`
    - Si `Costo_USD < threshold_medium`: Usar `percentage_medium_cost`
    - Si no: Usar `percentage_high_cost`
4.  **Calcular Precio**: `Precio_Final = (Costo_PYG * (1 + Margen)) + IVA + FIXED_SHIPPING_FEE`
5.  **Mapear Campos**:
    - `sku` -> Fastrax SKU
    - `name` -> Nombre del Producto
    - `description` -> Descripción del Producto
    - `stock_quantity` -> Cantidad Disponible
    - `regular_price` -> Precio_Final
    - `images` - > Mapear formato de URLs de imágenes.

### Sincronización (Nodos WooCommerce)
- **Nodo**: WooCommerce (Get All) o HTTP Request a WC API para verificar existencia.
- **Clave**: Buscar por SKU.
- **Condición (If Node)**:
    - **TRUE (Existe)**: Actualizar Producto.
        - Actualizar `regular_price`.
        - Actualizar `stock_quantity`.
    - **FALSE (Nuevo)**: Crear Producto.
        - Crear con `name`, `sku`, `regular_price`, `stock_quantity`, `description`, `images`.

## 3. Manejo de Errores
- Usar nodo **Error Trigger** para capturar fallos.
- Enviar notificación vía Telegram/Discord (usando HTTP Request o nodos específicos) si el flujo falla.
