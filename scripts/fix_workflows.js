const fs = require('fs');
const path = require('path');

const workflowsDir = 'd:/Proyectos/angel_gimenez/orquestador_ventas/workflows';

const filesToRefactor = [
    'sync_brands.json',
    'sync_categories.json',
    'sync_products.json',
    'sync_images.json',
    'sync_orders.json',
    'track_orders.json',
    'cleanup_catalog.json',
    'update_exchange_rate.json',
    'error_handler.json'
];

filesToRefactor.forEach(f => {
    const fp = path.join(workflowsDir, f);
    if (fs.existsSync(fp)) {
        let raw = fs.readFileSync(fp, 'utf8');

        // 1. Fix Binary Data Extraction Error in update_exchange_rate.json
        raw = raw.replace(/\$input\.item\.binary\.data\.getData\(\)/g, "Buffer.from($input.item.binary.data.data, 'base64')");

        // 2. Fix WooCommerce API Credential IDs
        // The credentials setup script hardcodes 'woocommerce123456' as the ID
        try {
            const data = JSON.parse(raw);

            // Clean up Workflow Names
            if (data.name.includes('Sincronizar Marcas')) data.name = 'Fastrax - Sincronizar Marcas';
            if (data.name.includes('Sincronizar Categorías')) data.name = 'Fastrax - Sincronizar Categorías';
            if (data.name.includes('Sincronización Optimizada')) data.name = 'Fastrax - Sincronizar Productos';
            if (data.name.includes('Limpieza de Catálogo')) data.name = 'Fastrax - Limpieza de Catálogo';

            if (data.nodes) {
                data.nodes.forEach(node => {
                    if (node.credentials && node.credentials.wooCommerceApi) {
                        node.credentials.wooCommerceApi.id = 'woocommerce123456';
                    }
                });
            }

            fs.writeFileSync(fp, JSON.stringify(data, null, 4));
            console.log(`Patched Data and Credentials in: ${f}`);
        } catch (e) {
            console.error(`Error parsing ${f}:`, e);
        }
    }
});
console.log('Cleanup and refactor complete.');
