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

        // Replace Unir ID Atributo .item with .first()
        let updated = raw.replace(/\$\('Unir ID Atributo'\)\.item\.json/g, "$('Unir ID Atributo').first().json");

        if (raw !== updated) {
            fs.writeFileSync(fp, updated);
            console.log(`Patched .item to .first() in: ${f}`);
        }
    }
});
console.log('Cleanup and refactor complete.');
