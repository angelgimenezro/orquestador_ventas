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
    'cleanup_catalog.json'
];

filesToRefactor.forEach(f => {
    const fp = path.join(workflowsDir, f);
    if (fs.existsSync(fp)) {
        let raw = fs.readFileSync(fp, 'utf8');

        // Replace hardcoded tienda.com with the dynamic n8n $env.DOMAIN_NAME
        // We handle the case where it starts with "=" or not
        raw = raw.replace(/"url": "https:\/\/tienda\.com/g, '"url": "={{ $env.DOMAIN_NAME }}');
        raw = raw.replace(/"url": "=https:\/\/tienda\.com/g, '"url": "={{ $env.DOMAIN_NAME }}');

        fs.writeFileSync(fp, raw);
        console.log(`Patched tienda.com in: ${f}`);
    }
});
console.log('Cleanup and refactor complete.');
