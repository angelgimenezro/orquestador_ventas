// Función para mapear productos de Fastrax a formato WooCommerce
// Uso en n8n Code Node

function decodeText(text) {
    if (!text) return '';
    try {
        return decodeURIComponent(text);
    } catch (e) {
        return text;
    }
}

function parseVariations(grdArray) {
    if (!grdArray || !Array.isArray(grdArray) || grdArray.length === 0) {
        return [];
    }

    return grdArray.map(variation => {
        const attributes = {};
        for (let i = 0; i < variation.length - 1; i += 2) {
            const attrName = variation[i];
            const attrValue = variation[i + 1];
            if (attrName && attrValue) {
                attributes[attrName] = attrValue;
            }
        }
        const stock = variation[variation.length - 1];
        return {
            attributes,
            stock: parseInt(stock) || 0
        };
    });
}

function calculateTotalStock(fastraxProduct) {
    // Sumar stock de todas las ubicaciones
    if (fastraxProduct.slj && Array.isArray(fastraxProduct.slj)) {
        return fastraxProduct.slj.reduce((total, location) => {
            const stockValue = Object.values(location)[0] || 0;
            return total + parseInt(stockValue);
        }, 0);
    }
    return parseInt(fastraxProduct.sal) || 0;
}

function mapFastraxToWooCommerce(fastraxProduct, pricing) {
    const variations = parseVariations(fastraxProduct.grd);
    const hasVariations = variations.length > 0;

    // Parsear características
    const characteristics = fastraxProduct.car || '';
    const attributes = [];
    if (characteristics) {
        const pairs = characteristics.split(';').filter(p => p.trim());
        pairs.forEach(pair => {
            const [name, value] = pair.split(':').map(s => s.trim());
            if (name && value) {
                attributes.push({
                    name: decodeText(name),
                    options: [decodeText(value)],
                    visible: true,
                    variation: false
                });
            }
        });
    }

    // Agregar atributos de variaciones
    if (hasVariations) {
        const variationAttrs = {};
        variations.forEach(v => {
            Object.keys(v.attributes).forEach(attrName => {
                if (!variationAttrs[attrName]) {
                    variationAttrs[attrName] = new Set();
                }
                variationAttrs[attrName].add(v.attributes[attrName]);
            });
        });

        Object.keys(variationAttrs).forEach(attrName => {
            attributes.push({
                name: decodeText(attrName),
                options: Array.from(variationAttrs[attrName]).map(v => decodeText(v)),
                visible: true,
                variation: true
            });
        });
    }

    const totalStock = calculateTotalStock(fastraxProduct);

    return {
        sku: fastraxProduct.sku,
        name: decodeText(fastraxProduct.nom),
        type: hasVariations ? 'variable' : 'simple',
        status: fastraxProduct.blo === 0 && totalStock > 0 ? 'publish' : 'draft',
        description: decodeText(fastraxProduct.des || ''),
        short_description: decodeText(fastraxProduct.bre || ''),
        regular_price: pricing.regular_price,
        sale_price: pricing.sale_price,
        manage_stock: true,
        stock_quantity: totalStock,
        stock_status: totalStock > 0 ? 'instock' : 'outofstock',
        categories: fastraxProduct.caw ? fastraxProduct.caw.split(',').map(id => ({ id: parseInt(id) })) : [],
        images: [],
        attributes: attributes,
        dimensions: {
            length: (fastraxProduct.lgr || 0).toString(),
            width: (fastraxProduct.pfd || 0).toString(),
            height: (fastraxProduct.alt || 0).toString()
        },
        weight: (fastraxProduct.pes || 0).toString(),
        meta_data: [
            { key: '_fastrax_sku', value: fastraxProduct.sku },
            { key: '_fastrax_brand_id', value: fastraxProduct.mar || '' },
            { key: '_fastrax_category_id', value: fastraxProduct.cat || '' },
            { key: '_fastrax_base_price', value: pricing.fastrax_base_price },
            { key: '_fastrax_margin', value: pricing.margin_applied },
            { key: '_fastrax_last_sync', value: new Date().toISOString() },
            { key: '_fastrax_video_url', value: fastraxProduct.uvi || '' },
            { key: '_fastrax_manufacturer_url', value: fastraxProduct.ufa || '' }
        ],
        variations: hasVariations ? variations : undefined
    };
}

// Para usar en n8n:
// const items = $input.all();
// return items.map(item => {
//   const wooProduct = mapFastraxToWooCommerce(item.json, item.json.pricing);
//   return {
//     json: wooProduct
//   };
// });

module.exports = { mapFastraxToWooCommerce, parseVariations, calculateTotalStock };
