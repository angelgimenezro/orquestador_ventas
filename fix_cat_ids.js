const fs = require('fs');
let catJson = JSON.parse(fs.readFileSync('workflows/sync_categories.json', 'utf8'));

// 1. Modificar sync_categories (Crear y Actualizar)
catJson.nodes.forEach(n => {
    if (n.name === 'Crear') {
        let descParam = n.parameters.bodyParameters.parameters.find(p => p.name === 'description');
        if (!descParam) {
            n.parameters.bodyParameters.parameters.push({ name: 'description', value: '={{ .description }} <!-- fx:{{ .fastrax_id }} -->' });
        } else {
            descParam.value = '={{ .description }} <!-- fx:{{ .fastrax_id }} -->';
        }
    }
    if (n.name === 'Actualizar') {
        let descParam = n.parameters.bodyParameters.parameters.find(p => p.name === 'description');
        if (descParam) {
            descParam.value = '={{ .description }} <!-- fx:{{ .fastrax_id }} -->';
        }
    }
});
fs.writeFileSync('workflows/sync_categories.json', JSON.stringify(catJson, null, 2));

// 2. Modificar Mapear Categorías en sync_products
let prdJson = JSON.parse(fs.readFileSync('workflows/sync_products.json', 'utf8'));
prdJson.nodes.forEach(n => {
    if (n.name === 'Mapear Categorías') {
        n.parameters.jsCode = 
const categories = .all();
const map = {};
for (const item of categories) {
  const cat = item.json;
  
  // Try extracting from hidden HTML comment in description
  if (cat.description) {
      const match = cat.description.match(/<!-- fx:(\\d+) -->/);
      if (match) {
          map[match[1]] = cat.id;
          continue;
      }
  }

  // Fallback: Also save by slug if needed
  if (cat.slug) {
      let parts = cat.slug.split('-');
      let possibleId = parts[parts.length - 1];
      if (/^\\d+$/.test(possibleId)) {
          map[possibleId] = cat.id;
      }
  }
}
return [{ json: { categoryMap: map } }];;
    }
    
    // Y ya que estamos, asegurar que Obtener Categorias tiene returnAll=true y descarta paginaciones.
    if (n.name === 'Obtener Categorías Woo') {
        n.parameters.queryParameters = n.parameters.queryParameters || { parameters: [] };
        if (!n.parameters.queryParameters.parameters.find(p => p.name === 'per_page')) {
            n.parameters.queryParameters.parameters.push({name: 'per_page', value: '100'});
        }
    }
});
fs.writeFileSync('workflows/sync_products.json', JSON.stringify(prdJson, null, 2));
console.log('Done mapping IDs to invisible HTML comments!');
