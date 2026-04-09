const fs = require('fs');
const json = JSON.parse(fs.readFileSync('workflows/sync_products.json', 'utf8'));
const node = json.nodes.find(n => n.name === 'Calcular Fechas Delta');

node.parameters.jsCode = `// Si la ejecucion viene de Prueba/Manual usamos un historico amplio (2020) para poblar todo el catalogo inicial.
// Si viene del cron, usamos la ultima hora.

let isManual = true;
try {
  isManual = $('Cada 15 Minutos').first() === undefined;
} catch(e) {}

let start_date;
if (isManual) {
    start_date = new Date('2020-01-01T00:00:00').toISOString();
} else {
    const now = new Date();
    start_date = new Date(now.getTime() - (60 * 60 * 1000)).toISOString();
}

return [
  {
    json: {
      start_date: start_date,
      end_date: new Date().toISOString()
    }
  }
];`;

fs.writeFileSync('workflows/sync_products.json', JSON.stringify(json, null, 2));
