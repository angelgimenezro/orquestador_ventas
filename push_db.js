const { Client } = require('pg');
const fs = require('fs');

async function updateWorkflows() {
    const client = new Client({
        host: 'n8n_db',
        port: 5432,
        user: 'n8n_admin',
        password: 'N8nDB_S3cureP@ss!',
        database: 'n8n'
    });

    await client.connect();

    // Read the three modified files from disk
    const brandsRaw = fs.readFileSync('/tmp/sync_brands.json', 'utf8');
    const catsRaw = fs.readFileSync('/tmp/sync_categories.json', 'utf8');
    const prodsRaw = fs.readFileSync('/tmp/sync_products.json', 'utf8');

    let brands = JSON.parse(brandsRaw);
    let cats = JSON.parse(catsRaw);
    let prods = JSON.parse(prodsRaw);

    try {
        const res = await client.query('SELECT id, name, nodes, connections FROM workflow_entity');
        for (let row of res.rows) {
            let targetNodes, targetConnections;
            if (row.name.includes('Marcas')) {
                console.log('Update Marcas ->', row.id);
                targetNodes = brands.nodes;
                targetConnections = brands.connections;
            } else if (row.name.includes('Categorías')) {
                console.log('Update Categorías ->', row.id);
                targetNodes = cats.nodes;
                targetConnections = cats.connections;
            } else if (row.name.includes('Productos')) {
                console.log('Update Productos ->', row.id);
                targetNodes = prods.nodes;
                targetConnections = prods.connections;
            } else {
                continue;
            }

            // Re-inject the stored wpAuth into the node code so they don't break
            let oldAuthMatch = JSON.stringify(row.nodes).match(/(Basic [A-Za-z0-9+/=]+)/);
            let oldAuth = oldAuthMatch ? oldAuthMatch[1] : null;

            let nodesString = JSON.stringify(targetNodes);
            if (oldAuth) {
                // For node codes: const wpAuth = 'Basic ...'
                nodesString = nodesString.replace(/Basic ZHViYWlhZG1pbjpEdWJhaSFBZG1pbl9TZWN1cjMqKg==/g, oldAuth);
            }

            await client.query('UPDATE workflow_entity SET nodes = $1, connections = $2, "updatedAt" = NOW() WHERE id = $3', [nodesString, JSON.stringify(targetConnections), row.id]);
        }
        console.log('Database overwrite successful!');
    } catch (e) {
        console.error('Error:', e);
    } finally {
        await client.end();
    }
}

updateWorkflows();
