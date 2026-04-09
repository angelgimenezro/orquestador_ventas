const fs = require('fs');
const path = require('path');

const workflowsDir = 'd:/Proyectos/angel_gimenez/orquestador_ventas/workflows';

// Files to DELETE
const filesToDelete = [
  'cleanup_products.json',
  'debug_metadata.json',
  'rebuild_category_map.json',
  'template_workflow.json',
  'test_api_connection.json'
];

filesToDelete.forEach(f => {
  const fp = path.join(workflowsDir, f);
  if (fs.existsSync(fp)) {
    console.log(`Deleting: ${f}`);
    fs.unlinkSync(fp);
  }
});

// Files to KEEP and REFACTOR
const filesToRefactor = [
  'sync_brands.json',
  'sync_categories.json',
  'sync_products.json',
  'sync_images.json',
  'sync_orders.json',
  'track_orders.json',
  'cleanup_catalog.json',
  'update_exchange_rate.json',
  'error_handler.json'
];

filesToRefactor.forEach(f => {
  const fp = path.join(workflowsDir, f);
  if (fs.existsSync(fp)) {
    let raw = fs.readFileSync(fp, 'utf8');
    
    // 1. Replace expressions in raw JSON text safely
    raw = raw.replace(/\$\('Configuración Global'\)\.first\(\)\.json\.fastrax_url/g, '$env.FASTRAX_API_URL');
    raw = raw.replace(/\$\('Configuración Global'\)\.first\(\)\.json\.fastrax_user/g, '$env.FASTRAX_USER');
    raw = raw.replace(/\$\('Configuración Global'\)\.first\(\)\.json\.fastrax_pass/g, '$env.FASTRAX_PASS');
    raw = raw.replace(/\$\('Configuración Global'\)\.first\(\)\.json\.fastrax_cli/g, '$env.FASTRAX_CLI');
    
    // also catch the ones without .first() just in case
    raw = raw.replace(/\$\('Configuración Global'\)\.json\.fastrax_url/g, '$env.FASTRAX_API_URL');
    raw = raw.replace(/\$\('Configuración Global'\)\.json\.fastrax_user/g, '$env.FASTRAX_USER');
    raw = raw.replace(/\$\('Configuración Global'\)\.json\.fastrax_pass/g, '$env.FASTRAX_PASS');
    raw = raw.replace(/\$\('Configuración Global'\)\.json\.fastrax_cli/g, '$env.FASTRAX_CLI');
    
    // In code nodes, people might have written: const config = $('Configuración Global').first().json;
    // We update this locally in the JS Code if it exists.
    raw = raw.replace(/const config\s*=\s*\$\('Configuración Global'\)\.first\(\)\.json;/g, 
        'const config = { rounding: 50, fastrax_url: $env.FASTRAX_API_URL, fastrax_user: $env.FASTRAX_USER, fastrax_pass: $env.FASTRAX_PASS, fastrax_cli: $env.FASTRAX_CLI };');
    
    // Parse the JSON to safely remove the node
    let data;
    try {
        data = JSON.parse(raw);
    } catch (e) {
        console.error(`Error parsing ${f}:`, e);
        return;
    }
    
    // Remove "Configuración Global" node
    if (data.nodes) {
        data.nodes = data.nodes.filter(n => n.name !== 'Configuración Global');
    }
    
    // Remove it from connections if it accidentally had any
    if (data.connections && data.connections['Configuración Global']) {
        delete data.connections['Configuración Global'];
    }
    
    // Overwrite file
    fs.writeFileSync(fp, JSON.stringify(data, null, 4));
    console.log(`Refactored: ${f}`);
  }
});
console.log('Cleanup and refactor complete.');
