# Plan de Implementación: Mapeo Dinámico de Categorías

El objetivo es solucionar el problema de "IDs inválidos" al asignar categorías. En lugar de usar los IDs de Fastrax directamente (que no existen en WooCommerce), buscaremos el ID real de WooCommerce usando el metadato `_fastrax_category_id` que ya guardamos en la sincronización de categorías.

## Cambios Propuestos

### `workflows/fastrax_catalog_sync.json`

Modificaremos el inicio del workflow para "pre-cargar" las categorías de WooCommerce y crear un mapa de traducción.

#### Nuevos Nodos
1.  **[NEW] Obtener Categorías Woo**:
    *   Tipo: `httpRequest`
    *   Método: `GET /products/categories`
    *   Parámetros: `per_page=100` (Asumimos <100 categorías por ahora, o paginaremos si es necesario)
    *   Propósito: Descargar todas las categorías existentes en la tienda.

2.  **[NEW] Crear Mapa de Categorías**:
    *   Tipo: `Code`
    *   Lógica: Iterar sobre las categorías de Woo y crear un objeto diccionario:
        ```javascript
        {
           "5": 120,  // ID Fastrax "5" -> ID Woo 120
           "10": 125, // ID Fastrax "10" -> ID Woo 125
           ...
        }
        ```

#### Modificación de Nodos Existentes
1.  **[MODIFY] Mapear a WooCommerce**:
    *   Habilitar la línea de `categories` que estaba comentada.
    *   Leer el "Mapa de Categorías" desde el nuevo nodo.
    *   Usar el mapa para traducir `product.caw` (Fastrax ID) a `woo_category_id`. de la siguiente manera:
        ```javascript
        const fastraxCatId = product.caw; // ej: "5"
        const wooCatId = categoryMap[fastraxCatId]; // ej: 120
        if (wooCatId) {
            categories.push({ id: wooCatId });
        }
        ```

## Plan de Verificación

1.  **Ejecución Manual**:
    *   Disparar el workflow manualmente.
    *   Verificar que el nodo "Obtener Categorías Woo" traiga datos.
    *   Verificar que el nodo "Crear Mapa" genere el JSON correcto.
    *   Verificar que un producto creado tenga la categoría asignada en WooCommerce.

2.  **Validación en Tienda**:
    *   Entrar al admin de WooCommerce.
    *   Confirmar que los productos ya no están en "Uncategorized".

> [!IMPORTANT]
> Este plan asume que el usuario YA ejecutó el workflow `Fastrax - Sincronizar Categorías` al menos una vez, para que las categorías existan en WooCommerce.
