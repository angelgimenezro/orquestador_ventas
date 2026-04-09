const fs = require('fs');
const path = require('path');

const workflowsDir = path.join(__dirname, 'workflows');

const groupsMap = {
    'sync_products.json': [
        { name: "🎬 1. Inicio y Configuración", color: 4, x: -20, y: 100, width: 440, height: 480 },
        { name: "🔍 2. Mapeo Contextual Woo", color: 5, x: 440, y: 250, width: 1100, height: 350 },
        { name: "📥 3. Extracción Fastrax (Delta y Stock)", color: 2, x: 1840, y: 250, width: 600, height: 350 },
        { name: "⚙️ 4. Procesamiento Local y Sync Batches WooCommerce", color: 3, x: 2460, y: 150, width: 1250, height: 270 }
    ],
    'sync_brands.json': [
        { name: "🎬 1. Inicio y Extracción Fastrax", color: 4, x: 50, y: 200, width: 400, height: 200 },
        { name: "🔄 2. Procedimiento Complejo Descartado", color: 1, x: 460, y: 20, width: 950, height: 380 },
        { name: "📤 3. Actualización Taxonomía Nativa", color: 3, x: 1450, y: 100, width: 850, height: 400 }
    ],
    'sync_categories.json': [
        { name: "🎬 1. Inicio y Extracción", color: 4, x: 200, y: 200, width: 800, height: 250 },
        { name: "⚙️ 2. Fase 1: Creación de Nodos Padre", color: 5, x: 1020, y: 100, width: 2000, height: 600 },
        { name: "🔄 3. Fase 2: Construcción de Árbol Jerárquico", color: 3, x: 1200, y: 520, width: 1050, height: 200 }
    ],
    'sync_images.json': [
        { name: "🔍 1. Paginación y Filtrado Woo", color: 4, x: 50, y: 200, width: 1200, height: 250 },
        { name: "🖼️ 2. Descarga Binaria y Carga WP Media", color: 3, x: 1260, y: 100, width: 1250, height: 250 }
    ],
    'sync_orders.json': [
        { name: "🛒 1. Recepción Webhook Real-time", color: 4, x: 50, y: 400, width: 450, height: 250 },
        { name: "🔀 2. Enrutamiento Lógico", color: 5, x: 520, y: 200, width: 200, height: 650 },
        { name: "📤 3. Operaciones Fastrax (Transaccional)", color: 3, x: 740, y: 200, width: 660, height: 650 }
    ],
    'track_orders.json': [
        { name: "🎬 1. Disparador y Filtro", color: 4, x: 50, y: 400, width: 650, height: 250 },
        { name: "🔍 2. Consulta de Estatus ERP", color: 2, x: 710, y: 400, width: 850, height: 250 },
        { name: "📤 3. Actualización eCommerce", color: 3, x: 1580, y: 300, width: 250, height: 450 }
    ],
    'update_exchange_rate.json': [
        { name: "🔍 1. Disparador y Consulta API Extra", color: 4, x: 50, y: 90, width: 450, height: 360 },
        { name: "💾 2. Almacenamiento Caché", color: 3, x: 510, y: 120, width: 650, height: 230 }
    ]
};

Object.keys(groupsMap).forEach(file => {
    const filePath = path.join(workflowsDir, file);
    if (fs.existsSync(filePath)) {
        const data = JSON.parse(fs.readFileSync(filePath, 'utf8'));

        // Remove existing sticky notes
        data.nodes = data.nodes.filter(n => n.type !== 'n8n-nodes-base.stickyNote');

        // Add new grouping sticky notes
        const newNotes = groupsMap[file].map((group, index) => ({
            id: `group-note-${index}`,
            name: "Sticky Note",
            type: "n8n-nodes-base.stickyNote",
            typeVersion: 1,
            position: [group.x, group.y],
            parameters: {
                content: `## ${group.name}`,
                color: group.color,
                height: group.height,
                width: group.width
            }
        }));

        // Unshift to put them at the background ideally
        data.nodes.unshift(...newNotes);

        fs.writeFileSync(filePath, JSON.stringify(data, null, 4));
        console.log(`Updated ${file}`);
    }
});
