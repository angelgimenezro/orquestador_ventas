#!/bin/sh

set -e

echo "--- Installing Dubai Importados Theme ---"

# Install Storefront (WooCommerce official theme) if not installed
if ! wp theme is-installed storefront --allow-root; then
    echo "📦 Installing base theme: Storefront..."
    wp theme install storefront --allow-root
fi

# Create Child Theme Directory
THEME_DIR="/var/www/html/wp-content/themes/dubai-importados-theme"
mkdir -p "$THEME_DIR"

# 1. Create style.css for Child Theme
cat << 'EOF' > "$THEME_DIR/style.css"
/*
Theme Name:   Dubai Importados Theme
Description:  Custom theme for Dubai Importados Electronics Store
Author:       Orquestador
Template:     storefront
Version:      1.1.0
*/

@import url('https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;700;800&family=Inter:wght@400;500;600&display=swap');

/* --- GLOBAL DESIGN TOKENS --- */
:root {
    --lujo-negro: #0a0a0a;
    --lujo-grises: #141414;
    --lujo-carbon: #1f1f1f;
    --lujo-dorado: #D4AF37;
    --lujo-dorado-brillo: #f5d76e;
    --lujo-dorado-oscuro: #aa8a29;
    --lujo-blanco: #ffffff;
    --lujo-texto: #e0e0e0;
    --lujo-texto-mutado: #999999;
    
    --glass-bg: rgba(20, 20, 20, 0.7);
    --glass-border: rgba(212, 175, 55, 0.15);
    
    --shadow-suave: 0 8px 32px 0 rgba(0, 0, 0, 0.3);
    --shadow-dorado: 0 4px 15px rgba(212, 175, 55, 0.2);
}

body {
    background-color: var(--lujo-negro);
    background-image: radial-gradient(circle at 50% 0%, var(--lujo-grises) 0%, var(--lujo-negro) 60%);
    color: var(--lujo-texto);
    font-family: 'Inter', sans-serif;
    line-height: 1.6;
}

h1, h2, h3, h4, h5, h6, .site-title {
    font-family: 'Outfit', sans-serif;
    color: var(--lujo-blanco);
    font-weight: 700;
}

/* --- HEADER & NAVIGATION (AMAZON STYLE) --- */
.site-header {
    background: #131921 !important;
    border-bottom: none !important;
    padding: 10px 0 !important;
    position: sticky;
    top: 0;
    z-index: 1000;
    width: 100% !important;
    box-sizing: border-box !important;
}

.site-header .col-full {
    width: 100% !important;
    max-width: 100% !important;
    box-sizing: border-box !important;
    padding: 0 30px !important; /* Generous side padding */
    margin: 0 !important;
    display: flex;
    flex-direction: column;
}

.dubai-super-header {
    display: flex !important;
    align-items: center !important;
    justify-content: space-between !important;
    gap: 15px !important;
    width: 100% !important;
    box-sizing: border-box !important;
    flex-wrap: nowrap !important;
}

/* BRANDING */
.dubai-header-logo {
    flex: 0 0 auto !important;
    max-width: 170px !important;
    min-width: 140px !important;
}

.site-branding {
    margin: 0 !important;
    padding: 0 !important;
}

.site-title {
    margin: 0 !important;
    font-size: 1.1rem !important;
    line-height: 1.2;
}

.site-title a {
    color: var(--lujo-dorado) !important;
    font-weight: 900 !important;
    text-transform: uppercase;
    letter-spacing: -0.5px;
}

/* SEARCH BAR — firmly capped to 40% to leave room for the rest */
.dubai-header-search {
    flex: 1 1 auto !important;
    min-width: 0 !important;
    max-width: 40% !important; 
    margin: 0 auto !important;
}

.site-search {
    margin: 0 !important;
    width: 100% !important;
}

.dubai-header-search .woocommerce-product-search,
.site-search .widget_product_search form {
    display: flex !important;
    width: 100% !important;
    align-items: stretch;
}

.dubai-header-search input[type="search"],
.site-search input[type="search"] {
    background: #fff !important;
    color: #111 !important;
    border: none !important;
    border-radius: 4px 0 0 4px !important;
    padding: 8px 14px !important;
    height: 40px !important;
    flex-grow: 1;
    font-size: 14px !important;
    outline: none !important;
    box-sizing: border-box;
}

.dubai-header-search button[type="submit"],
.site-search button[type="submit"] {
    background: var(--lujo-dorado) !important;
    border-radius: 0 4px 4px 0 !important;
    height: 40px !important;
    padding: 0 16px !important;
    color: #111 !important;
    border: none !important;
    font-size: 13px !important;
    font-weight: 700;
    cursor: pointer;
    flex-shrink: 0;
    white-space: nowrap;
}

/* ACTIONS — never clipped, guaranteed space */
.dubai-header-actions {
    display: flex !important;
    align-items: center !important;
    gap: 15px !important;
    flex: 0 0 auto !important;
    min-width: 260px !important; /* Account + Cart total needed */
    justify-content: flex-end !important;
    padding-right: 15px !important; /* Avoid edge touch */
}

.dubai-account-link {
    color: #fff !important;
    text-decoration: none !important;
    display: flex;
    flex-direction: column;
    font-size: 13px;
    flex-shrink: 0;
}

.dubai-account-link .account-welcome {
    font-size: 10px;
    color: #ccc;
}

.dubai-account-link .account-name {
    font-weight: bold;
}

/* CART */
.dubai-cart-wrapper {
    flex-shrink: 0 !important;
}

.dubai-cart-wrapper .site-header-cart {
    margin: 0 !important;
    width: auto !important;
}

.dubai-cart-wrapper .cart-contents {
    display: flex !important;
    align-items: center !important;
    background: transparent !important;
    text-decoration: none !important;
    padding: 0 !important;
    width: auto !important;
    min-width: fit-content !important;
}

.dubai-cart-wrapper .cart-contents .amount {
    color: var(--lujo-dorado) !important;
    font-weight: 800;
    font-size: 16px !important;
    margin-right: 5px;
    white-space: nowrap !important; /* Force single line for price */
}

.dubai-cart-wrapper .cart-contents .count {
    background: var(--lujo-dorado) !important;
    color: #111 !important;
    font-weight: bold;
    border-radius: 50%;
    width: 20px;
    height: 20px;
    display: flex;
    align-items: center;
    justify-content: center;
    font-size: 11px;
    flex-shrink: 0;
}

/* NAVIGATION MENU - HORIZONTAL COMPACT */
.main-navigation {
    background: #232f3e !important;
    margin: 5px -20px 0 -20px !important;
    padding: 0 20px !important;
}

.main-navigation ul {
    display: flex !important;
    flex-wrap: nowrap !important;
    overflow-x: auto !important;
    -ms-overflow-style: none;
    scrollbar-width: none;
}

.main-navigation ul::-webkit-scrollbar {
    display: none;
}

.main-navigation ul li a {
    color: #fff !important;
    padding: 10px 15px !important;
    font-size: 12px !important;
    font-weight: 500 !important;
    text-transform: uppercase;
    white-space: nowrap !important;
}

.main-navigation ul li a:hover {
    color: var(--lujo-dorado) !important;
    outline: 1px solid #fff;
}

/* BANNER/BODY */
.woocommerce-products-header {
    background: var(--lujo-carbon);
    padding: 40px 0;
    text-align: center;
    border-bottom: 3px solid var(--lujo-dorado);
}

.woocommerce-products-header__title {
    font-size: 3rem !important;
    margin: 0 !important;
}

/* --- BUTTONS --- */
.woocommerce #respond input#submit, 
.woocommerce a.button, 
.woocommerce button.button, 
.woocommerce input.button,
button, input[type="button"], input[type="reset"], input[type="submit"] {
    background: linear-gradient(135deg, var(--lujo-dorado) 0%, var(--lujo-dorado-oscuro) 100%) !important;
    color: var(--lujo-negro) !important;
    border: none !important;
    border-radius: 8px;
    font-family: 'Outfit', sans-serif;
    font-weight: 700;
    letter-spacing: 1px;
    text-transform: uppercase;
    padding: 12px 24px;
    transition: all 0.4s ease;
    box-shadow: var(--shadow-suave);
}

.woocommerce #respond input#submit:hover, 
.woocommerce a.button:hover, 
.woocommerce button.button:hover, 
.woocommerce input.button:hover,
button:hover, input[type="button"]:hover, input[type="reset"]:hover, input[type="submit"]:hover {
    transform: translateY(-2px);
    box-shadow: 0 10px 20px rgba(212, 175, 55, 0.4);
    background: linear-gradient(135deg, var(--lujo-dorado-brillo) 0%, var(--lujo-dorado) 100%) !important;
}

/* --- WOOCOMMERCE PRODUCT GRID (PREMIUM) --- */
.woocommerce ul.products {
    display: grid !important;
    grid-template-columns: repeat(3, 1fr);
    gap: 24px;
}
.woocommerce ul.products li.product {
    background: var(--lujo-carbon);
    border: 1px solid #2a2a2a;
    border-radius: 16px;
    padding: 0;
    transition: all 0.4s cubic-bezier(0.175, 0.885, 0.32, 1.275);
    overflow: hidden;
    position: relative;
    float: none !important;
    width: 100% !important;
    margin: 0 !important;
    animation: fadeInUp 0.6s ease both;
}
.woocommerce ul.products li.product:nth-child(1) { animation-delay: 0.05s; }
.woocommerce ul.products li.product:nth-child(2) { animation-delay: 0.1s; }
.woocommerce ul.products li.product:nth-child(3) { animation-delay: 0.15s; }
.woocommerce ul.products li.product:nth-child(4) { animation-delay: 0.2s; }
.woocommerce ul.products li.product:nth-child(5) { animation-delay: 0.25s; }
.woocommerce ul.products li.product:nth-child(6) { animation-delay: 0.3s; }

@keyframes fadeInUp {
    from { opacity: 0; transform: translateY(30px); }
    to   { opacity: 1; transform: translateY(0); }
}

.woocommerce ul.products li.product:hover {
    transform: translateY(-8px);
    border-color: var(--lujo-dorado);
    box-shadow: 0 20px 40px rgba(0,0,0,0.6), 0 0 20px rgba(212, 175, 55, 0.15);
}

/* Product image */
.woocommerce ul.products li.product a img {
    border-radius: 16px 16px 0 0;
    margin-bottom: 0;
    transition: transform 0.5s ease;
    width: 100%;
    aspect-ratio: 1;
    object-fit: contain;
    background: #181818;
}
.woocommerce ul.products li.product:hover a img {
    transform: scale(1.05);
}

/* Product info block */
.woocommerce ul.products li.product .woocommerce-loop-product__title {
    color: var(--lujo-blanco) !important;
    font-size: 0.95rem;
    padding: 14px 16px 4px;
    font-weight: 600;
    line-height: 1.3;
    min-height: 50px;
    display: -webkit-box;
    -webkit-line-clamp: 2;
    -webkit-box-orient: vertical;
    overflow: hidden;
}

.woocommerce ul.products li.product .price {
    color: var(--lujo-dorado) !important;
    font-family: 'Outfit', sans-serif;
    font-weight: 800;
    font-size: 1.4rem;
    padding: 4px 16px 8px;
    margin-bottom: 0;
}
.woocommerce ul.products li.product .price del {
    color: var(--lujo-texto-mutado) !important;
    font-size: 0.85rem;
    font-weight: 400;
}
.woocommerce ul.products li.product .price ins {
    text-decoration: none;
    color: #e74c3c !important;
    font-weight: 800;
}

/* Add to cart button — hidden, slides up on hover */
.woocommerce ul.products li.product .button,
.woocommerce ul.products li.product .add_to_cart_button,
.woocommerce ul.products li.product a.added_to_cart {
    display: block !important;
    width: calc(100% - 32px) !important;
    margin: 0 16px 16px !important;
    padding: 12px 0 !important;
    text-align: center;
    border-radius: 10px !important;
    font-weight: 700;
    font-size: 0.9rem;
    text-transform: uppercase;
    letter-spacing: 0.5px;
    background: linear-gradient(135deg, var(--lujo-dorado) 0%, var(--lujo-dorado-oscuro) 100%) !important;
    color: #000 !important;
    opacity: 0;
    transform: translateY(10px);
    transition: all 0.3s ease;
}
.woocommerce ul.products li.product:hover .button,
.woocommerce ul.products li.product:hover .add_to_cart_button,
.woocommerce ul.products li.product:hover a.added_to_cart {
    opacity: 1;
    transform: translateY(0);
}
.woocommerce ul.products li.product .button:hover,
.woocommerce ul.products li.product .add_to_cart_button:hover {
    box-shadow: 0 6px 20px rgba(212, 175, 55, 0.5) !important;
    transform: translateY(-2px) !important;
}

/* Sale badge */
.woocommerce ul.products li.product .onsale,
.woocommerce span.onsale {
    background: linear-gradient(135deg, #e74c3c, #c0392b) !important;
    color: #fff !important;
    border-radius: 8px !important;
    padding: 4px 12px !important;
    font-size: 0.75rem;
    font-weight: 700;
    text-transform: uppercase;
    letter-spacing: 1px;
    top: 12px;
    right: 12px;
    left: auto;
    line-height: 1.6;
    min-height: auto;
    min-width: auto;
}

/* Star rating */
.woocommerce ul.products li.product .star-rating {
    padding: 0 16px;
    margin: 4px 16px 0;
}
.woocommerce .star-rating span::before {
    color: var(--lujo-dorado) !important;
}

/* --- WooCommerce results count and ordering --- */
.woocommerce-result-count {
    color: var(--lujo-texto-mutado) !important;
}
.woocommerce-ordering select {
    background: var(--lujo-carbon) !important;
    color: var(--lujo-blanco) !important;
    border: 1px solid #333 !important;
    border-radius: 8px !important;
    padding: 8px 12px !important;
}

/* --- PAGINATION --- */
.woocommerce nav.woocommerce-pagination ul {
    border: none !important;
}
.woocommerce nav.woocommerce-pagination ul li {
    border: none !important;
}
.woocommerce nav.woocommerce-pagination ul li a,
.woocommerce nav.woocommerce-pagination ul li span {
    background: var(--lujo-carbon) !important;
    color: var(--lujo-texto-mutado) !important;
    border: 1px solid #333 !important;
    border-radius: 8px !important;
    margin: 0 3px;
    padding: 8px 14px !important;
    transition: all 0.3s ease;
}
.woocommerce nav.woocommerce-pagination ul li a:hover {
    background: var(--lujo-dorado) !important;
    color: #000 !important;
    border-color: var(--lujo-dorado) !important;
}
.woocommerce nav.woocommerce-pagination ul li span.current {
    background: var(--lujo-dorado) !important;
    color: #000 !important;
    border-color: var(--lujo-dorado) !important;
    font-weight: 700;
}

/* --- INFO MESSAGES (Like "No products found") --- */
.woocommerce-info, .woocommerce-message, .woocommerce-error {
    background: var(--glass-bg);
    border-top-color: var(--lujo-dorado);
    color: var(--lujo-blanco);
    border-radius: 8px;
    box-shadow: var(--shadow-suave);
    backdrop-filter: blur(10px);
}
.woocommerce-info::before, .woocommerce-message::before {
    color: var(--lujo-dorado);
}

/* --- WIDGETS & SIDEBAR --- */
.widget {
    background: var(--lujo-carbon);
    padding: 25px;
    border-radius: 12px;
    border: 1px solid #2a2a2a;
    margin-bottom: 30px;
}
.widget-title {
    color: var(--lujo-dorado);
    border-bottom: 2px solid rgba(212, 175, 55, 0.3);
    padding-bottom: 10px;
    font-size: 1.3rem;
    margin-bottom: 20px;
}

/* --- FOOTER --- */
.site-footer {
    background-color: #050505 !important;
    color: var(--lujo-texto-mutado);
    border-top: 1px solid #222;
    padding: 40px 0;
    margin-top: 60px;
}

/* --- SEARCH ICON OVERLAP FIX --- */
.woocommerce-product-search::before,
.widget_product_search form::before {
    display: none !important;
}

/* --- PRODUCT DETAIL — SHORT DESCRIPTION & DESCRIPTION TABS --- */
/* Force dark theme on short description area (overrides inline color:#000) */
.single-product div.product .product_meta,
.single-product div.product .woocommerce-product-details__short-description,
.single-product div.product .woocommerce-product-details__short-description * {
    color: var(--lujo-blanco) !important;
    background-color: transparent !important;
}

/* Description / Reviews / Brand tabs container */
.woocommerce-tabs {
    background: var(--lujo-carbon) !important;
    border-radius: 12px;
    padding: 20px !important;
    border: 1px solid #2a2a2a;
    margin-top: 30px;
}

/* Tab navigation */
.woocommerce-tabs ul.tabs {
    background: transparent !important;
    border-bottom: 1px solid rgba(212, 175, 55, 0.3) !important;
}
.woocommerce-tabs ul.tabs li {
    background: transparent !important;
    border: none !important;
    border-radius: 0 !important;
}
.woocommerce-tabs ul.tabs li a {
    color: var(--lujo-texto-mutado) !important;
    font-weight: 600;
}
.woocommerce-tabs ul.tabs li.active a {
    color: var(--lujo-dorado) !important;
    border-bottom: 2px solid var(--lujo-dorado);
}

/* Tab panels — force dark bg and light text even if HTML has inline styles */
.woocommerce-tabs .woocommerce-Tabs-panel,
.woocommerce-tabs .woocommerce-Tabs-panel * {
    color: var(--lujo-blanco) !important;
    background-color: transparent !important;
}
.woocommerce-tabs .woocommerce-Tabs-panel h2 {
    color: var(--lujo-dorado) !important;
    font-size: 1.4rem;
    margin-bottom: 15px;
}

/* Tables inside description (from imported HTML) */
.woocommerce-tabs .woocommerce-Tabs-panel table {
    width: 100% !important;
    border-collapse: collapse;
    background: transparent !important;
}
.woocommerce-tabs .woocommerce-Tabs-panel table td,
.woocommerce-tabs .woocommerce-Tabs-panel table th {
    color: var(--lujo-blanco) !important;
    background: transparent !important;
    border-bottom: 1px solid rgba(255, 255, 255, 0.1) !important;
    padding: 10px 12px !important;
    font-size: 14px;
}
.woocommerce-tabs .woocommerce-Tabs-panel table td strong,
.woocommerce-tabs .woocommerce-Tabs-panel table td b,
.woocommerce-tabs .woocommerce-Tabs-panel table td span[style*="font-weight"],
.woocommerce-tabs .woocommerce-Tabs-panel table td:first-child {
    color: var(--lujo-dorado) !important;
}
.woocommerce-tabs .woocommerce-Tabs-panel table tr:hover td {
    background: rgba(255, 255, 255, 0.03) !important;
}

/* Links inside description */
.woocommerce-tabs .woocommerce-Tabs-panel a {
    color: var(--lujo-dorado) !important;
}

/* Short description bullet list styling */
.woocommerce-product-details__short-description span {
    font-size: 14px !important;
}

/* --- HERO SECTION (Home Page) --- */
.dubai-hero {
    background: linear-gradient(135deg, #0d0d0d 0%, #1a1a2e 50%, #0d0d0d 100%);
    border: 1px solid rgba(212, 175, 55, 0.15);
    border-radius: 20px;
    padding: 60px 40px;
    text-align: center;
    margin: 30px 0;
    position: relative;
    overflow: hidden;
}
.dubai-hero::before {
    content: '';
    position: absolute;
    top: -50%;
    left: -50%;
    width: 200%;
    height: 200%;
    background: radial-gradient(circle, rgba(212,175,55,0.06) 0%, transparent 50%);
    animation: heroGlow 8s ease-in-out infinite alternate;
}
@keyframes heroGlow {
    from { transform: translate(0, 0); }
    to   { transform: translate(20%, 10%); }
}
.dubai-hero h2 {
    color: var(--lujo-dorado) !important;
    font-family: 'Outfit', sans-serif;
    font-size: 2.4rem;
    font-weight: 800;
    margin-bottom: 12px;
    position: relative;
    z-index: 1;
}
.dubai-hero p {
    color: var(--lujo-texto) !important;
    font-size: 1.1rem;
    margin-bottom: 28px;
    position: relative;
    z-index: 1;
}
.dubai-hero .hero-cta {
    display: inline-block;
    background: linear-gradient(135deg, var(--lujo-dorado), var(--lujo-dorado-oscuro));
    color: #000;
    font-weight: 700;
    font-size: 1rem;
    padding: 14px 40px;
    border-radius: 50px;
    text-decoration: none;
    text-transform: uppercase;
    letter-spacing: 1px;
    transition: all 0.3s ease;
    position: relative;
    z-index: 1;
}
.dubai-hero .hero-cta:hover {
    transform: translateY(-3px);
    box-shadow: 0 10px 30px rgba(212, 175, 55, 0.4);
}

/* --- SIDEBAR PREMIUM --- */
.widget {
    background: var(--lujo-carbon) !important;
    border: 1px solid #2a2a2a;
    border-radius: 14px !important;
    padding: 20px !important;
    margin-bottom: 20px !important;
}
.widget .widget-title,
.widget .widgettitle {
    color: var(--lujo-dorado) !important;
    font-family: 'Outfit', sans-serif;
    font-weight: 700;
    font-size: 1.05rem;
    border-bottom: 1px solid rgba(212, 175, 55, 0.2);
    padding-bottom: 10px;
    margin-bottom: 15px;
}
.widget ul li a {
    color: var(--lujo-texto) !important;
    transition: color 0.2s;
}
.widget ul li a:hover {
    color: var(--lujo-dorado) !important;
}
.widget ul li .count {
    color: var(--lujo-texto-mutado) !important;
    font-size: 0.85em;
}

/* Price filter widget */
.widget_price_filter .price_slider_wrapper .ui-widget-content {
    background: #333 !important;
}
.widget_price_filter .ui-slider .ui-slider-range {
    background: var(--lujo-dorado) !important;
}
.widget_price_filter .ui-slider .ui-slider-handle {
    background: var(--lujo-dorado) !important;
    border-color: var(--lujo-dorado-oscuro) !important;
}
.widget_price_filter .price_label {
    color: var(--lujo-blanco) !important;
}

/* --- BREADCRUMBS --- */
.woocommerce-breadcrumb {
    color: var(--lujo-texto-mutado) !important;
    font-size: 0.85rem;
    padding: 12px 0 !important;
}
.woocommerce-breadcrumb a {
    color: var(--lujo-dorado) !important;
}

/* --- MOBILE RESPONSIVE --- */
@media (max-width: 1024px) {
    .woocommerce ul.products {
        grid-template-columns: repeat(2, 1fr) !important;
        gap: 16px;
    }
}
@media (max-width: 768px) {
    .dubai-super-header {
        flex-wrap: wrap;
        gap: 8px;
        padding: 10px 15px !important;
    }
    .dubai-header-logo {
        width: 100%;
        text-align: center;
    }
    .dubai-header-search {
        width: 100% !important;
        order: 3;
    }
    .dubai-header-actions {
        position: absolute;
        right: 15px;
        top: 10px;
    }
    .woocommerce ul.products {
        grid-template-columns: repeat(2, 1fr) !important;
        gap: 12px;
    }
    .woocommerce ul.products li.product .woocommerce-loop-product__title {
        font-size: 0.85rem;
        padding: 10px 12px 4px;
        min-height: auto;
    }
    .woocommerce ul.products li.product .price {
        font-size: 1.1rem;
        padding: 4px 12px 8px;
    }
    /* Show add-to-cart always on mobile (no hover) */
    .woocommerce ul.products li.product .button,
    .woocommerce ul.products li.product .add_to_cart_button {
        opacity: 1 !important;
        transform: translateY(0) !important;
        margin: 0 12px 12px !important;
        width: calc(100% - 24px) !important;
        font-size: 0.8rem;
        padding: 10px 0 !important;
    }
    .dubai-hero {
        padding: 40px 20px;
    }
    .dubai-hero h2 {
        font-size: 1.6rem;
    }
}
@media (max-width: 480px) {
    .woocommerce ul.products {
        grid-template-columns: 1fr !important;
        gap: 16px;
    }
}

/* --- SINGLE PRODUCT PAGE IMPROVEMENTS --- */
.single-product div.product div.images {
    background: var(--lujo-carbon);
    border-radius: 16px;
    padding: 20px;
    border: 1px solid #2a2a2a;
}
.single-product div.product div.images img {
    border-radius: 12px;
}
.single-product div.product .product_title {
    color: var(--lujo-blanco) !important;
    font-family: 'Outfit', sans-serif;
    font-weight: 700;
    font-size: 1.6rem;
}
.single-product div.product p.price {
    color: var(--lujo-dorado) !important;
    font-family: 'Outfit', sans-serif;
    font-weight: 800;
    font-size: 2rem;
}
.single-product div.product .single_add_to_cart_button {
    background: linear-gradient(135deg, var(--lujo-dorado), var(--lujo-dorado-oscuro)) !important;
    color: #000 !important;
    font-weight: 700;
    font-size: 1.1rem;
    padding: 15px 40px !important;
    border-radius: 12px !important;
    text-transform: uppercase;
    letter-spacing: 1px;
    transition: all 0.3s ease;
}
.single-product div.product .single_add_to_cart_button:hover {
    transform: translateY(-3px);
    box-shadow: 0 10px 30px rgba(212, 175, 55, 0.4);
}
.single-product div.product .quantity .qty {
    background: var(--lujo-carbon) !important;
    color: var(--lujo-blanco) !important;
    border: 1px solid #333 !important;
    border-radius: 8px !important;
}

/* =========================================================
   DUBAI IMPORTADOS - OVERHAUL DE LUJO AVANZADO 
   ========================================================= */

/* 1. Header & Search Bar */
.dubai-header-search input[type="search"],
.site-search input[type="search"] {
    background: rgba(255, 255, 255, 0.08) !important;
    color: var(--lujo-blanco) !important;
    border: 1px solid rgba(212, 175, 55, 0.4) !important;
    border-right: none !important;
    backdrop-filter: blur(12px);
}
.dubai-header-search input[type="search"]:focus,
.site-search input[type="search"]:focus {
    background: rgba(255, 255, 255, 0.12) !important;
    box-shadow: 0 0 15px rgba(212, 175, 55, 0.4) !important;
}

/* 2. Menu Navigation (Glass & Gold) */
.main-navigation {
    background: rgba(10, 10, 10, 0.8) !important;
    border-top: 1px solid rgba(255, 255, 255, 0.05);
    border-bottom: 2px solid var(--lujo-dorado) !important;
    backdrop-filter: blur(15px);
    box-shadow: 0 4px 20px rgba(0, 0, 0, 0.6);
}
.main-navigation ul li a {
    position: relative;
    overflow: hidden;
}
.main-navigation ul li a::after {
    content: '';
    position: absolute;
    bottom: 5px;
    left: 15px;
    right: 15px;
    height: 2px;
    background: var(--lujo-dorado);
    transform: scaleX(0);
    transition: transform 0.3s ease;
    transform-origin: right;
}
.main-navigation ul li a:hover {
    outline: none !important;
    color: var(--lujo-dorado) !important;
}
.main-navigation ul li a:hover::after {
    transform: scaleX(1);
    transform-origin: left;
}

/* 3. Category Banner Redesign */
.woocommerce-products-header {
    background: radial-gradient(circle at center, rgba(31,31,31,1) 0%, rgba(10,10,10,1) 100%) !important;
    border-bottom: 1px solid rgba(212, 175, 55, 0.3) !important;
    box-shadow: inset 0 -10px 30px rgba(0,0,0,0.5);
    padding: 60px 0 !important;
    position: relative;
}
.woocommerce-products-header::after {
    content: '';
    position: absolute;
    bottom: -2px;
    left: 50%;
    transform: translateX(-50%);
    width: 300px;
    height: 3px;
    background: linear-gradient(90deg, transparent, var(--lujo-dorado), transparent);
}
.woocommerce-products-header__title {
    text-shadow: 0 2px 15px rgba(0,0,0,0.8);
    letter-spacing: 2px;
    text-transform: uppercase;
}

/* 4. Product Cards Levitation & Micro-animations */
.woocommerce ul.products li.product {
    background: linear-gradient(145deg, #1c1c1c, #141414) !important;
    border: 1px solid rgba(212, 175, 55, 0.1) !important;
    box-shadow: 0 10px 30px rgba(0,0,0,0.4) !important;
}
.woocommerce ul.products li.product:hover {
    border-color: var(--lujo-dorado) !important;
    box-shadow: 0 20px 40px rgba(0,0,0,0.8), 0 0 25px rgba(212, 175, 55, 0.2) !important;
}

/* 5. Invert WooCommerce Placeholder Image (White Mountain to Dark) */
.woocommerce ul.products li.product a img[src*="placeholder"] {
    filter: invert(0.9) hue-rotate(180deg) brightness(0.8);
    background: #fff;
    opacity: 0.7;
}

/* 6. Sidebar (Frosted Glass Widget) */
.widget {
    background: rgba(31, 31, 31, 0.6) !important;
    backdrop-filter: blur(12px);
    border: 1px solid rgba(255, 255, 255, 0.05) !important;
    box-shadow: 0 8px 32px rgba(0, 0, 0, 0.4);
}
.widget ul li a {
    display: inline-block;
    transform: translateX(0);
    transition: transform 0.3s ease, color 0.3s ease;
    position: relative;
}
.widget ul li a:hover {
    transform: translateX(12px);
}
.widget ul li a:hover::before {
    content: '❯';
    color: var(--lujo-dorado);
    font-size: 0.9em;
    position: absolute;
    left: -14px;
    top: 2px;
}

EOF

# 2. Create functions.php for Child Theme
cat << 'EOF' > "$THEME_DIR/functions.php"
<?php
// Enqueue Parent and Child styles
add_action( 'wp_enqueue_scripts', 'dubai_importados_enqueue_styles' );
function dubai_importados_enqueue_styles() {
    wp_enqueue_style( 'parent-style', get_template_directory_uri() . '/style.css' );
    wp_enqueue_style( 'child-style',
        get_stylesheet_directory_uri() . '/style.css',
        array( 'parent-style' ),
        wp_get_theme()->get('Version')
    );
}

// Remove Storefront default footer credit
add_action( 'init', 'remove_storefront_footer_credit', 10 );
function remove_storefront_footer_credit() {
    remove_action( 'storefront_footer', 'storefront_credit', 20 );
}

// Custom Luxury Placeholder Image for Dubai Importados
add_filter('woocommerce_placeholder_img_src', 'dubai_custom_placeholder', 10);
function dubai_custom_placeholder($src) {
    if ( is_admin() ) return $src; // Prevent broken image icons in wp-admin
    
    // Generate a sleek Dark Mode SVG with Gold text
    $svg = '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 800 800"><defs><radialGradient id="grad" cx="50%" cy="50%" r="50%" fx="50%" fy="50%"><stop offset="0%" stop-color="#2a2a2a" /><stop offset="100%" stop-color="#0a0a0a" /></radialGradient></defs><rect width="100%" height="100%" fill="url(#grad)" /><circle cx="400" cy="380" r="160" fill="none" stroke="#D4AF37" stroke-width="4" stroke-dasharray="15,10" opacity="0.4"/><text x="400" y="380" font-family="Arial, sans-serif" font-size="55" font-weight="bold" fill="#D4AF37" text-anchor="middle" letter-spacing="4" opacity="0.8">DUBAI</text><text x="400" y="420" font-family="Arial, sans-serif" font-size="22" fill="#D4AF37" text-anchor="middle" letter-spacing="8" opacity="0.5">IMPORTADOS</text><text x="400" y="580" font-family="Arial, sans-serif" font-size="16" fill="#888" text-anchor="middle" letter-spacing="2" opacity="0.4">IMAGEN EN CAMINO</text></svg>';
    return 'data:image/svg+xml;base64,' . base64_encode($svg);
}

// Add Custom Footer
add_action( 'storefront_footer', 'dubai_importados_custom_footer', 20 );
function dubai_importados_custom_footer() {
    echo '<div class="site-info" style="text-align:center; padding: 20px 0;">';
    echo '© ' . date('Y') . ' Dubai Importados. Todos los derechos reservados.<br>';
    echo '<span style="color:#D4AF37; font-size: 0.9em;">Desarrollado con ❤️</span>';
    echo '</div>';
}

// ----------------------------------------------------
// AMAZON-STYLE SUPERSTORE HEADER RESTRUCTURE
// ----------------------------------------------------
add_action( 'init', 'dubai_importados_custom_header_layout', 10 );
function dubai_importados_custom_header_layout() {
    // Unhook everything from the standard header
    remove_action( 'storefront_header', 'storefront_header_widget_region', 10 );
    remove_action( 'storefront_header', 'storefront_site_branding', 20 );
    remove_action( 'storefront_header', 'storefront_secondary_navigation', 30 );
    remove_action( 'storefront_header', 'storefront_product_search', 40 );
    remove_action( 'storefront_header', 'storefront_primary_navigation_wrapper', 42 );
    remove_action( 'storefront_header', 'storefront_primary_navigation', 50 );
    remove_action( 'storefront_header', 'storefront_header_cart', 60 );
    remove_action( 'storefront_header', 'storefront_primary_navigation_wrapper_close', 68 );

    // Re-hook in our custom wrapper and layout
    add_action( 'storefront_header', 'dubai_super_header_top_row', 20 );
    add_action( 'storefront_header', 'storefront_primary_navigation', 30 ); // Navigation below the top row
}

function dubai_super_header_top_row() {
    ?>
    <div class="dubai-super-header">
        
        <!-- BLOCK 1: BRANDING (LOGO) -->
        <div class="dubai-header-logo">
            <?php storefront_site_branding(); ?>
        </div>
        
        <!-- BLOCK 2: GIGANTIC SEARCH BAR -->
        <div class="dubai-header-search">
            <?php 
            if ( storefront_is_woocommerce_activated() ) {
                storefront_product_search();
            }
            ?>
        </div>
        
        <!-- BLOCK 3: USER ACTIONS (ACCOUNT & CART) -->
        <div class="dubai-header-actions">
            <a href="<?php echo esc_url( wc_get_page_permalink( 'myaccount' ) ); ?>" class="dubai-account-link">
                <span class="account-welcome">Hola, Identifícate</span>
                <span class="account-name"><b>Mi Cuenta</b></span>
            </a>
            
            <div class="dubai-cart-wrapper">
                <?php 
                if ( storefront_is_woocommerce_activated() ) {
                    storefront_header_cart(); 
                }
                ?>
            </div>
        </div>

    </div>
    <?php
}

// ----------------------------------------------------
// AUTO-POPULATE SIDEBAR WIDGETS (Zero-Touch Filters)
// ----------------------------------------------------
add_action('init', 'dubai_importados_check_sidebar_population');

function dubai_importados_check_sidebar_population() {
    if (!get_option('dubai_sidebar_populated') && current_user_can('manage_options')) {
        dubai_importados_populate_sidebar();
        update_option('dubai_sidebar_populated', true);
    }
}

function dubai_importados_populate_sidebar() {
    $sidebars = get_option( 'sidebars_widgets', array() );
    
    // Solo poblamos si la barra lateral está vacía o casi vacía
    if ( empty( $sidebars['sidebar-1'] ) || count( $sidebars['sidebar-1'] ) < 2 ) {
        
        $new_widgets = array(
             'woocommerce_product_categories-2',
             'pwb_filter_by_brand_widget-2',
             'woocommerce_price_filter-2'
        );
        $sidebars['sidebar-1'] = $new_widgets;
        update_option( 'sidebars_widgets', $sidebars );

        // Categorías Widget
        $cat_widget = get_option( 'widget_woocommerce_product_categories', array() );
        $cat_widget[2] = array( 
            'title' => 'Categorías', 'orderby' => 'name', 'dropdown' => 0, 'count' => 1, 'hierarchical' => 1, 'show_children_only' => 0, 'hide_empty' => 1
        );
        $cat_widget['_multiwidget'] = 1;
        update_option( 'widget_woocommerce_product_categories', $cat_widget );
        
        // PWB Brands Widget
        $brand_widget = get_option( 'widget_pwb_filter_by_brand_widget', array() );
        $brand_widget[2] = array(
            'title' => 'Marcas', 'hide_empty' => 1, 'show_count' => 1
        );
        $brand_widget['_multiwidget'] = 1;
        update_option( 'widget_pwb_filter_by_brand_widget', $brand_widget );

        // Precio Widget
        $price_widget = get_option( 'widget_woocommerce_price_filter', array() );
        $price_widget[2] = array( 'title' => 'Filtrar por Precio' );
        $price_widget['_multiwidget'] = 1;
        update_option( 'widget_woocommerce_price_filter', $price_widget );
    }
}

// ----------------------------------------------------
// TRANSLATE REMAINING ENGLISH STRINGS TO SPANISH
// ----------------------------------------------------
add_filter( 'gettext', 'dubai_translate_english_strings', 20, 3 );
function dubai_translate_english_strings( $translated, $text, $domain ) {
    $translations = array(
        'item'                        => 'producto',
        'items'                       => 'productos',
        'View your shopping cart'     => 'Ver tu carrito',
        'Skip to navigation'          => 'Ir a la navegación',
        'Skip to content'             => 'Ir al contenido',
        'Search'                      => 'Buscar',
        'Search &hellip;'             => 'Buscar &hellip;',
        'Search products&hellip;'     => 'Buscar productos&hellip;',
        'Add to cart'                 => 'Agregar al carrito',
        'Read more'                   => 'Ver más',
        'Sale!'                       => '¡Oferta!',
        'Out of stock'                => 'Sin stock',
        'Description'                 => 'Descripción',
        'Additional information'      => 'Información adicional',
        'Reviews'                     => 'Reseñas',
        'Related products'            => 'Productos relacionados',
        'Add to wishlist'             => 'Agregar a favoritos',
        'Continue shopping'           => 'Seguir comprando',
        'Update cart'                 => 'Actualizar carrito',
        'Cart totals'                 => 'Total del carrito',
        'Proceed to checkout'         => 'Proceder al pago',
        'Subtotal'                    => 'Subtotal',
        'Total'                       => 'Total',
        'Coupon code'                 => 'Código de cupón',
        'Apply coupon'                => 'Aplicar cupón',
        'No products in the cart.'    => 'No hay productos en el carrito.',
        'Return to shop'             => 'Volver a la tienda',
        'Home'                        => 'Inicio',
        'Shop'                        => 'Tienda',
        'Cart'                        => 'Carrito',
        'Checkout'                    => 'Finalizar compra',
        'My account'                  => 'Mi cuenta',
        'My Account'                  => 'Mi Cuenta',
        'Showing the single result'   => 'Mostrando el único resultado',
        'No products were found matching your selection.' => 'No se encontraron productos que coincidan con tu selección.',
    );
    if ( isset( $translations[$text] ) ) {
        return $translations[$text];
    }
    return $translated;
}

// Fix Storefront cart item count format
add_filter( 'gettext_with_context', 'dubai_translate_context_strings', 20, 4 );
function dubai_translate_context_strings( $translated, $text, $context, $domain ) {
    if ( $text === '%d item' || $text === '%d items' ) {
        return '%d productos';
    }
    return $translated;
}

// Fix ngettext (singular/plural) for cart
add_filter( 'ngettext', 'dubai_fix_ngettext', 20, 5 );
function dubai_fix_ngettext( $translated, $single, $plural, $number, $domain ) {
    if ( $single === '%d item' && $plural === '%d items' ) {
        return $number == 1 ? '%d producto' : '%d productos';
    }
    if ( stripos($single, 'item') !== false && stripos($single, '%') !== false ) {
        return $number == 1 ? str_replace('item', 'producto', $single) : str_replace('items', 'productos', $plural);
    }
    return $translated;
}
EOF

# Activate the Theme
if ! wp theme is-active dubai-importados-theme --allow-root; then
    echo "🎨 Activating Dubai Importados Theme..."
    wp theme activate dubai-importados-theme --allow-root
else
    echo "📢 Theme already active."
fi

# Remove default English widgets from all sidebars
echo "🧹 Removing default widgets from sidebars..."
cat << 'PHPEOF' > /tmp/clear_widgets.php
<?php
require_once('/var/www/html/wp-load.php');
$sidebars = wp_get_sidebars_widgets();
$inactive = $sidebars['wp_inactive_widgets'] ?? [];
foreach ($sidebars as $sidebar_id => $widgets) {
    if ($sidebar_id === 'wp_inactive_widgets') continue;
    $inactive = array_merge($inactive, $widgets);
    $sidebars[$sidebar_id] = [];
}
$sidebars['wp_inactive_widgets'] = $inactive;
wp_set_sidebars_widgets($sidebars);
echo "Widgets cleared.\n";
PHPEOF
php /tmp/clear_widgets.php || echo "⚠️ Could not clear widgets (non-fatal)"
echo "✅ Default sidebar widgets removed."

echo "✅ Theme setup completed successfully!"
