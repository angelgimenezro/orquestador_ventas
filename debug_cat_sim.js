// MOCKING THE ENVIRONMENT
class NodeMock {
    constructor(data) { this.data = data; }
    first() { return { json: this.data }; }
}

function $(nodeName) {
    if (nodeName === 'Configuración Global') return new NodeMock({ margin_default: 1.5, rounding: 100 });
    if (nodeName === 'Mapear Categorías') return new NodeMock({ categoryMap: {} }); // EMPTY MAP SIMULATION
    if (nodeName === 'Crear Mapa Maestro SKUs') return new NodeMock({ skuMap: {} });
    if (nodeName === 'Limpiar Datos (SOLO SKU 131100)') return new NodeMock({ _fastrax_cat_id: '110' });
    return new NodeMock({});
}

// MOCKING INPUT DATA (From Fastrax Op 2)
const $input = {
    all: () => [
        {
            json: {
                sku: 131100,
                nom: 'Cooler Master V850 Gold i Multi',
                caw: '24,25',
                cat: '110',
                pre: 100,
                sal: 4
            }
        }
    ]
};

// --- COPIED LOGIC FROM Preparar Batch Woo ---
const config = $('Configuración Global').first().json;
const catMap = $('Mapear Categorías').first().json.categoryMap || {};
const originalData = $('Limpiar Datos (SOLO SKU 131100)').first().json;

const items = $input.all();
const createList = [];
const updateList = [];

console.log("--- START DEBUG ---");
console.log("Map Keys:", Object.keys(catMap));

for (const item of items) {
    const p = item.json;
    const categories = [];
    const idSet = new Set();

    // Logic from Node
    if (originalData._fastrax_cat_id) String(originalData._fastrax_cat_id).split(',').forEach(s => idSet.add(s.trim()));
    if (p.caw) String(p.caw).split(',').forEach(s => idSet.add(s.trim()));
    if (p.cat) String(p.cat).split(',').forEach(s => idSet.add(s.trim()));

    console.log("Found Fastrax IDs:", Array.from(idSet));

    const unmapped = [];
    idSet.forEach(fid => {
        if (!fid) return;
        const cleanId = fid.trim().toString();
        const wooId = catMap[cleanId];

        if (wooId) {
            categories.push({ id: parseInt(wooId) });
        } else {
            unmapped.push(cleanId);
        }
    });

    console.log("Mapped Woo IDs:", categories.map(c => c.id));
    console.log("Unmapped IDs:", unmapped);

    if (categories.length === 0) {
        console.log("RESULT: Uncategorized");
    } else {
        console.log("RESULT: Categorized");
    }
}
console.log("--- END DEBUG ---");
