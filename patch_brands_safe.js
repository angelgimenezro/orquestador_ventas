const fs = require('fs');
let j = JSON.parse(fs.readFileSync('workflows/sync_brands.json', 'utf8'));
let codeNode = j.nodes.find(n => n.name === 'Sincronizar Marcas (Batch)');
if (codeNode) {
  codeNode.parameters.jsCode = `// 1. Parse Fastrax brands
function decodeText(text) {
    if (!text) return '';
    let clean = String(text).split('+').join(' ');
    try { clean = decodeURIComponent(clean); } catch (e) {}
    return clean.replace(/[\\u2580-\\u259F▀■█]/g, ' ').replace(/\\s+/g, ' ').trim();
}

const items = $input.all();
const fastraxBrands = {}; // slug -> { name, id }

for (let i = 1; i < items.length; i++) {
  const item = items[i].json;
  if (item.sku) {
    const name = decodeText(item.nom || '');
    if (name) {
      const slug = name.toLowerCase().normalize('NFD').replace(/[\\u0300-\\u036f]/g, '').replace(/[^a-z0-9]+/g, '-').replace(/^-+|-+$/g, '');
      fastraxBrands[slug] = { name: name, fastrax_id: item.sku };
    }
  }
}

// 2. Fetch all existing WooCommerce pwb-brands
const wpAuth = 'Basic ZHViYWlhZG1pbjo4bDA4bVA2RnB2bGNDcHlzZVpBSDRCZXo=';
const domain = 'http://wp_webserver'; // Force internal Docker HTTP connection to bypass SSL Rejection!

const existingBrands = {};
let page = 1;

while (true) {
  const url = \`\${domain}/wp-json/wp/v2/pwb-brand?per_page=100&page=\${page}&_fields=id,slug,description&context=edit\`;
  let data;
  try {
     data = await this.helpers.httpRequest({ method: 'GET', url, headers: { 'Authorization': wpAuth } });
  } catch(e) {
     break;
  }
  if (!Array.isArray(data) || data.length === 0) break;
  for (const b of data) {
      existingBrands[b.slug] = b;
  }
  if (data.length < 100) break;
  page++;
}

// 3. Compute missing OR needs-update brands
const toCreate = [];
const toUpdate = [];

for (const [slug, fb] of Object.entries(fastraxBrands)) {
  const targetDesc = \`<!-- fx:\${fb.fastrax_id} -->\`;
  
  if (!existingBrands[slug]) {
    toCreate.push({ name: fb.name, slug: slug, description: targetDesc });
  } else {
    let exist = existingBrands[slug];
    if (!exist.description || !exist.description.includes(\`fx:\${fb.fastrax_id}\`)) {
       toUpdate.push({ id: exist.id, name: fb.name, description: targetDesc });
    }
  }
}

console.log(\`Fastrax brands: \${Object.keys(fastraxBrands).length}, To create: \${toCreate.length}, To update: \${toUpdate.length}\`);

if (toCreate.length === 0 && toUpdate.length === 0) {
  return [{ json: { message: 'All brands up to date!', created: 0, updated: 0 } }];
}

// 4. Create/Update missing brands in batches
const BATCH = 50;
let created = 0; let updated = 0;

for (let i = 0; i < toCreate.length; i += BATCH) {
  const batch = toCreate.slice(i, i + BATCH);
  await Promise.all(batch.map(async (brand) => {
    try {
      await this.helpers.httpRequest({
        method: 'POST',
        url: \`\${domain}/wp-json/wp/v2/pwb-brand\`,
        headers: { 'Authorization': wpAuth, 'Content-Type': 'application/json' },
        body: JSON.stringify({ name: brand.name, slug: brand.slug, description: brand.description })
      });
      created++;
    } catch (e) {
      console.error(\`Failed to create '\${brand.name}': \${e.message}\`);
    }
  }));
}

for (let i = 0; i < toUpdate.length; i += BATCH) {
  const batch = toUpdate.slice(i, i + BATCH);
  await Promise.all(batch.map(async (brand) => {
    try {
      await this.helpers.httpRequest({
        method: 'POST',
        url: \`\${domain}/wp-json/wp/v2/pwb-brand/\${brand.id}\`,
        headers: { 'Authorization': wpAuth, 'Content-Type': 'application/json' },
        body: JSON.stringify({ description: brand.description })
      });
      updated++;
    } catch (e) {
      console.error(\`Failed to update '\${brand.name}': \${e.message}\`);
    }
  }));
}

return [{ json: { message: \`Done! Created \${created}, Updated \${updated} brands.\`, created, updated, total_fastrax: Object.keys(fastraxBrands).length } }];`;
  fs.writeFileSync('workflows/sync_brands.json', JSON.stringify(j, null, 2));
  console.log('Fixed Brands Batch Prep Code safely.');
}
