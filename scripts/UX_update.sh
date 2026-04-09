#!/bin/bash
SHOP_ID=$(wp option get woocommerce_shop_page_id --allow-root || echo '')
CART_ID=$(wp option get woocommerce_cart_page_id --allow-root || echo '')
CHECKOUT_ID=$(wp option get woocommerce_checkout_page_id --allow-root || echo '')
MYACCOUNT_ID=$(wp option get woocommerce_myaccount_page_id --allow-root || echo '')

if [ -n "$SHOP_ID" ]; then wp post update $SHOP_ID --post_title='Tienda' --post_name='tienda' --allow-root; fi
if [ -n "$CART_ID" ]; then wp post update $CART_ID --post_title='Carrito' --post_name='carrito' --allow-root; fi
if [ -n "$CHECKOUT_ID" ]; then wp post update $CHECKOUT_ID --post_title='Finalizar compra' --post_name='finalizar-compra' --allow-root; fi
if [ -n "$MYACCOUNT_ID" ]; then wp post update $MYACCOUNT_ID --post_title='Mi Cuenta' --post_name='mi-cuenta' --allow-root; fi

if ! wp post list --post_type=page --post_title='Inicio' --field=ID --allow-root | grep -q '[0-9]'; then
    FRONT_CONTENT='<!-- wp:paragraph --><p>Explora nuestras categorías estrella:</p><!-- /wp:paragraph -->[product_categories columns="4" hide_empty="0"]<!-- wp:paragraph --><p>Nuevos Ingresos:</p><!-- /wp:paragraph -->[products limit="12" columns="4" orderby="date" order="DESC"]'
    FRONT_PAGE_ID=$(wp post create --post_type=page --post_title='Inicio' --post_name='inicio' --post_status=publish --post_content="$FRONT_CONTENT" --porcelain --allow-root)
    wp option update show_on_front 'page' --allow-root
    wp option update page_on_front $FRONT_PAGE_ID --allow-root
else
    FRONT_PAGE_ID=$(wp post list --post_type=page --post_title='Inicio' --field=ID --allow-root | head -n 1)
fi

if ! wp menu list --field=name --allow-root | grep -q 'Menu Tienda'; then
    wp menu create 'Menu Tienda' --allow-root
    wp menu location assign 'Menu Tienda' primary --allow-root
    wp menu item add-post 'Menu Tienda' $FRONT_PAGE_ID --title='Inicio' --allow-root || true
    if [ -n "$SHOP_ID" ]; then wp menu item add-post 'Menu Tienda' $SHOP_ID --title='Catálogo' --allow-root || true; fi
    wp term list product_cat --parent=0 --field=term_id --allow-root | while read -r CAT_ID; do
        if [ -n "$CAT_ID" ]; then wp menu item add-term 'Menu Tienda' product_cat $CAT_ID --allow-root || true; fi
    done
fi
echo "FRONTEND UX UPDATE SUCCESS"
