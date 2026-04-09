const fs = require('fs');
let json = JSON.parse(fs.readFileSync('workflows/sync_categories.json', 'utf8'));

json.nodes.forEach(n => {
    if (n.name === '¿Existe en Woo?') {
        n.parameters = {
            conditions: {
                number: [
                    {
                        value1: '={{ $json.woo_id }}',
                        operation: 'isNotEmpty'
                    }
                ]
            }
        };
        console.log('If node updated correctly.');
    }
});

fs.writeFileSync('workflows/sync_categories.json', JSON.stringify(json, null, 2));
