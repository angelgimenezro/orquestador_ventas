// Función para calcular precio con margen
// Uso en n8n Code Node

const config = {
    default_margin: 1.30,
    minimum_margin: 1.15,
    rounding_to_nearest: 100,
    category_margins: {
        'electronics': 1.25,
        'clothing': 1.40,
        'accessories': 1.35
    }
};

function calculatePrice(fastraxProduct, categoryName = null) {
    const basePrice = parseFloat(fastraxProduct.pre || 0);
    const promoPrice = parseFloat(fastraxProduct.prm || 0);

    // Determinar margen a aplicar
    let margin = config.default_margin;
    if (categoryName && config.category_margins[categoryName]) {
        margin = config.category_margins[categoryName];
    }

    // Asegurar margen mínimo
    margin = Math.max(margin, config.minimum_margin);

    // Calcular precio regular
    let regularPrice = basePrice * margin;

    // Redondear al múltiplo más cercano
    regularPrice = Math.round(regularPrice / config.rounding_to_nearest) * config.rounding_to_nearest;

    // Calcular precio promocional si existe
    let salePrice = null;
    if (promoPrice > 0 && promoPrice < basePrice) {
        salePrice = promoPrice * margin;
        salePrice = Math.round(salePrice / config.rounding_to_nearest) * config.rounding_to_nearest;
    }

    return {
        regular_price: regularPrice.toString(),
        sale_price: salePrice ? salePrice.toString() : '',
        fastrax_base_price: basePrice,
        fastrax_promo_price: promoPrice,
        margin_applied: margin,
        on_sale: salePrice !== null
    };
}

// Para usar en n8n:
// const items = $input.all();
// return items.map(item => {
//   const pricing = calculatePrice(item.json, item.json.category_name);
//   return {
//     json: {
//       ...item.json,
//       ...pricing
//     }
//   };
// });

module.exports = { calculatePrice };
