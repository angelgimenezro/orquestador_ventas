const fs = require('fs');

function fixUrls(file) {
    if (!fs.existsSync(file)) return;
    let json = JSON.parse(fs.readFileSync(file, 'utf8'));
    let changed = false;
    for (const node of json.nodes) {
        if (node.type === 'n8n-nodes-base.httpRequest' && node.parameters.url) {
            if (node.parameters.url.includes('fastrax.com.py')) {
                if (node.parameters.url !== '={{ $env.FASTRAX_API_URL }}') {
                    console.log(`Fixed URL in ${file} - Node: ${node.name} (was: ${node.parameters.url})`);
                    node.parameters.url = '={{ $env.FASTRAX_API_URL }}';
                    changed = true;
                }
            }
        }
    }
    if (changed) {
        fs.writeFileSync(file, JSON.stringify(json, null, 2));
        console.log(`Saved ${file}`);
    } else {
        console.log(`No changes for ${file}`);
    }
}

fixUrls('workflows/sync_products.json');
fixUrls('workflows/sync_brands.json');
fixUrls('workflows/sync_categories.json');
