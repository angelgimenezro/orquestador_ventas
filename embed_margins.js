const fs = require('fs');
const file = 'workflows/sync_products.json';
let json = JSON.parse(fs.readFileSync(file, 'utf8'));

json.nodes.forEach(n => {
    if (n.name === 'Leer Archivo Márgenes') {
        n.type = 'n8n-nodes-base.httpRequest';
        n.parameters = {
            method: 'GET',
            url: 'https://dolar.melizeche.com/api/1.0/',
            options: {}
        };
        n.typeVersion = 4.1;
        console.log('Replaced ReadBinaryFile with HTTP Request for Melizeche.');
    }
    
    if (n.name === 'Parsear Márgenes') {
        n.parameters.jsCode = let margins = {
  "dolar_custom_rate": 6475,
  "percentage_low_cost": 0.3,
  "percentage_medium_cost": 0.2,
  "percentage_high_cost": 0.15,
  "fixed_shipping_fee": 15000,
  "threshold_low": 20,
  "threshold_medium": 100,
  "last_rate_update": new Date().toISOString()
};

const bcpData = .item.json || {}; 
if (bcpData && bcpData.dolarpy && bcpData.dolarpy.bcp) {
    const newRate = bcpData.dolarpy.bcp.referencial_diario || bcpData.dolarpy.bcp.venta;
    if (newRate && newRate > 5000) {
        margins.dolar_custom_rate = Math.round(newRate);
    }
} else if ( && .dolarpy && .dolarpy.bcp) {
    // Fallback for older n8n syntax
    const newRate = .dolarpy.bcp.referencial_diario || .dolarpy.bcp.venta;
    if (newRate && newRate > 5000) {
        margins.dolar_custom_rate = Math.round(newRate);
    }
}

return { json: margins };;
        console.log('Parsear Márgenes logic updated with embedded margins + auto-fetch update.');
    }
});

fs.writeFileSync(file, JSON.stringify(json, null, 2));
