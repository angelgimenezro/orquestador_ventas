const fs = require('fs');

// 1. Give sync_images a fixed ID
let imgJson = JSON.parse(fs.readFileSync('workflows/sync_images.json', 'utf8'));
imgJson.id = 'sync-images-workflow-id';
fs.writeFileSync('workflows/sync_images.json', JSON.stringify(imgJson, null, 2));

// 2. Point sync_products to that fixed ID
let prodJson = JSON.parse(fs.readFileSync('workflows/sync_products.json', 'utf8'));
prodJson.nodes.forEach(n => {
    if (n.name === 'Disparar Imágenes') {
        n.parameters.workflowId = 'sync-images-workflow-id';
        console.log('Execute Workflow parameter bound to fixed ID.');
    }
});
fs.writeFileSync('workflows/sync_products.json', JSON.stringify(prodJson, null, 2));
