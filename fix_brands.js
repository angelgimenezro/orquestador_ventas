const fs = require('fs');

// --- 1. Fix sync_brands (Crear y Actualizar) ---
let brandJson = JSON.parse(fs.readFileSync('workflows/sync_brands.json', 'utf8'));
brandJson.nodes.forEach(n => {
    if (n.name === 'Crear Marca' || n.name === 'Crear') {
        if (!n.parameters.bodyParameters) n.parameters.bodyParameters = { parameters: [] };
        let descParam = n.parameters.bodyParameters.parameters.find(p => p.name === 'description');
        if (!descParam) {
            n.parameters.bodyParameters.parameters.push({ name: 'description', value: '={{ $json.description }} <!-- fx:{{ $json.fastrax_id }} -->' });
        } else {
            descParam.value = '={{ $json.description }} <!-- fx:{{ $json.fastrax_id }} -->';
        }
    }
    if (n.name === 'Actualizar Marca' || n.name === 'Actualizar') {
        if (!n.parameters.bodyParameters) n.parameters.bodyParameters = { parameters: [] };
        let descParam = n.parameters.bodyParameters.parameters.find(p => p.name === 'description');
        if (descParam) {
            descParam.value = '={{ $json.description }} <!-- fx:{{ $json.fastrax_id }} -->';
        } else {
            n.parameters.bodyParameters.parameters.push({ name: 'description', value: '={{ $json.description }} <!-- fx:{{ $json.fastrax_id }} -->' });
        }
    }
});
fs.writeFileSync('workflows/sync_brands.json', JSON.stringify(brandJson, null, 2));

// --- 2. Fix Mapear Marcas y Preparar Batch en sync_products ---
let prdJson = JSON.parse(fs.readFileSync('workflows/sync_products.json', 'utf8'));
prdJson.nodes.forEach(n => {
    if (n.name === 'Mapear Marcas') {
        n.parameters.jsCode = `const brands = $input.all();
const map = {};
for (const item of brands) {
  const b = item.json;
  
  // Try extracting from hidden HTML comment in description
  if (b.description) {
      const match = b.description.match(/<!-- fx:(\\d+) -->/);
      if (match) {
          map[match[1]] = b.id;
          continue;
      }
  }

  // Fallback: Also save by exact name
  if (b.name) {
      map[b.name.trim()] = b.id;
  }
}
return [{ json: { brandMap: map } }];`;
    }

    if (n.name === 'Preparar Batch Woo') {
        let code = n.parameters.jsCode;
        // Fix brand mapping logic to use ID instead of Name if p.mar is a number
        code = code.replace(
            /const brandId = brandMap\[p\.mar\.toLowerCase\(\)\.trim\(\)\];/,
            "const brandId = brandMap[String(p.mar).trim()] || brandMap[String(p.mar).toLowerCase().trim()];"
        );
        // Add "pwb-brand" to wooProduct output dictionary below brands: brands
        code = code.replace(
            "brands: brands,",
            "brands: brands,\n    'pwb-brand': brands,"
        );
        n.parameters.jsCode = code;
    }
});
fs.writeFileSync('workflows/sync_products.json', JSON.stringify(prdJson, null, 2));
console.log('Fixed brands bridging!');
