const fs = require('fs');
const file = 'workflows/sync_products.json';
const json = JSON.parse(fs.readFileSync(file, 'utf8'));

const node = json.nodes.find(n => n.name === 'Preparar Batch Woo');
if (node) {
    let code = node.parameters.jsCode;

    code = code.replace(
        'let regularPrice = Math.round((basePrice * rate * multiplier) / config.rounding) * config.rounding;',
        'let effectiveRate = basePrice > 50000 ? 1 : rate;\n  let regularPrice = Math.round((basePrice * effectiveRate * multiplier) / config.rounding) * config.rounding;'
    );

    code = code.replace(
        'salePrice = Math.round((promoPrice * rate * multiplier) / config.rounding) * config.rounding;',
        'salePrice = Math.round((promoPrice * effectiveRate * multiplier) / config.rounding) * config.rounding;'
    );

    node.parameters.jsCode = code;
    fs.writeFileSync(file, JSON.stringify(json, null, 2));
    console.log('Price calculation patched.');
} else {
    console.log('Node not found');
}
