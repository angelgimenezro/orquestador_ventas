const fs = require('fs');
const file = 'workflows/sync_products.json';
const json = JSON.parse(fs.readFileSync(file, 'utf8'));

const node = json.nodes.find(n => n.name === 'Preparar Batch Woo');
if (node) {
    let code = node.parameters.jsCode;

    // Original replace
    code = code.replace(
        '  const rate = margins.dolar_custom_rate || 7500;\n  let effectiveRate = basePrice > 50000 ? 1 : rate;\n  let regularPrice = Math.round((basePrice * effectiveRate * multiplier) / config.rounding) * config.rounding;',
        '  let regularPrice = Math.round((basePrice * multiplier) / config.rounding) * config.rounding;'
    );

    code = code.replace(
        'salePrice = Math.round((promoPrice * effectiveRate * multiplier) / config.rounding) * config.rounding;',
        'salePrice = Math.round((promoPrice * multiplier) / config.rounding) * config.rounding;'
    );

    node.parameters.jsCode = code;
    fs.writeFileSync(file, JSON.stringify(json, null, 2));
    console.log('Price calculation patched recursively correctly.');
} else {
    console.log('Node not found');
}
