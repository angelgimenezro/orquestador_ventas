const fs = require('fs');

let j = JSON.parse(fs.readFileSync('workflows/sync_products.json', 'utf8'));

// Parchear la lectura y mapeo masivo de caw (Categorías) y mar (Marcas)
let prepNode = j.nodes.find(n => n.name === 'Preparar Batch Woo');
if (prepNode) {
    prepNode.parameters.jsCode = \
function cleanDescription(text) {
  if (!text) return '';
  return String(text).split('+').join(' ')
    .replace(/%22/g, '\\\\"')
    .replace(/%3C/g, '<')
    .replace(/%3E/g, '>')
    .replace(/%3A/g, ':')
    .replace(/%3B/g, ';')
    .replace(/%26nbsp%3B/g, ' ')
    .replace(/%2C/g, ',')
    .replace(/%2F/g, '/')
    .replace(/%3D/g, '=')
    .replace(/%C3%97/g, 'x')
    .replace(/%25/g, '%')
    .replace(/%C2%95/g, '•');
}

function decodeText(text) {
  if (!text) return '';
  let clean = String(text).split('+').join(' ');
  try { clean = decodeURIComponent(clean); } catch(e) {}
  return clean;
}

const items = .all();
const createList = [];
const updateList = [];

// Dictionary: Fastrax ID (Number String) -> Woo ID (Number)
const catMap = Mapear Categorías.first().json.categoryMap || {};
// Dictionary: Fastrax SKU -> Woo ID
const skuMap = Crear Mapa Maestro SKUs.first().json.skuMap || {};
// Dictionary: Fastrax ID (Number String) -> Woo PWB ID (Number)
const brandMap = Mapear Marcas.first().json.brandMap || {};

console.log('Cat Map Sample:', Object.keys(catMap).slice(0, 5), 'Brand Map Sample:', Object.keys(brandMap).slice(0, 5));

const safetyBuffer = 3;

for (const item of items) {
  const p = item.json;
  if (!p._unique_sku) continue; // Skip raw API headers, only process flat mapped
  
  // -- PRICING --
  let margin = parseFloat(p.margen) || 1.15;
  let pxBase = parseFloat(p.pre) || 0;
  let pxPromo = parseFloat(p.prm) || 0;
  
  if (p.isGuarani) {
      if (pxBase > 0) pxBase = Math.round(pxBase / p.exchangeRate);
      if (pxPromo > 0) pxPromo = Math.round(pxPromo / p.exchangeRate);
  }
  
  const finalRegularPrice = Math.round(pxBase * margin * 1.10);
  const finalSalePrice = pxPromo > 0 ? Math.round(pxPromo * margin * 1.10) : 0;
  
  const prices = {
      regular_price: finalRegularPrice > 0 ? finalRegularPrice.toString() : '',
      sale_price: finalSalePrice > 0 ? finalSalePrice.toString() : ''
  };

  if(!prices.regular_price && prices.sale_price) {
      prices.regular_price = prices.sale_price;
      prices.sale_price = '';
  }

  // -- CATEGORIAS (Extracted from 'caw' or 'cat' depending on Fastrax API Version) --
  const categoriesSet = new Set();
  const rawCatsStrings = String(p.caw || p.cat || '').trim();
  const fastraxCats = rawCatsStrings.split(',').map(c => c.trim()).filter(c => c);
  
  fastraxCats.forEach(fid => {
     let wooId = catMap[String(fid)];
     if (wooId) categoriesSet.add(wooId); 
  });
  const categories = Array.from(categoriesSet).map(id => ({ id }));

  // -- MARCAS (Extracted from 'mar' which is usually a numeric ID) --
  const brands = [];
  let rawBrand = String(p.mar || '').trim();
  let brandId = brandMap[rawBrand]; // Match by numerical String (from HTML Comment)
  
  // Fallback: match by lowercase name if fastrax sent text instead of IDs
  if (!brandId) brandId = brandMap[rawBrand.toLowerCase()]; 
  
  if (brandId) brands.push(brandId);
  
  // -- STOCK --
  let sal = parseInt(p.sal) || 0;
  if (sal <= safetyBuffer) sal = 0;

  const wooProduct = {
    sku: String(p._unique_sku).trim(),
    name: decodeText(p.nom || ''),
    type: 'simple',
    status: 'publish',
    description: cleanDescription(p.des || ''),
    short_description: cleanDescription(p.bre || ''),
    regular_price: prices.regular_price,
    sale_price: prices.sale_price,
    manage_stock: true,
    stock_quantity: sal,
    categories: categories,
    brands: brands,               
    'pwb-brand': brands,          
    meta_data: [
        { key: '_ean', value: p.ean || '' },
        { key: '_warranty', value: decodeText(p.gar || '') },
        { key: '_fastrax_sku', value: String(p.sku) },
        { key: '_fastrax_gra', value: p.gra || '' },
        { key: '_last_sync', value: new Date().toISOString() }
    ]
  };

  const existingId = skuMap[wooProduct.sku];
  if (existingId) {
    wooProduct.id = existingId;
    updateList.push(wooProduct);
  } else {
    createList.push(wooProduct);
  }
}

return [{ json: { create: createList, update: updateList } }];\;
    fs.writeFileSync('workflows/sync_products.json', JSON.stringify(j, null, 2));
    console.log('Fixed Product Batch Prep Code.');
}
