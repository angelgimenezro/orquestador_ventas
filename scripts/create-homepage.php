<?php
define('ABSPATH', '/var/www/html/');
require ABSPATH . 'wp-load.php';

$content = '<div class="dubai-hero">'
    . '<h2>Las Mejores Ofertas en Tecnología</h2>'
    . '<p>Equipos, accesorios y soluciones tecnológicas al mejor precio con garantía oficial</p>'
    . '<a href="/tienda/" class="hero-cta">Ver Catálogo</a>'
    . '</div>'
    . '<h3 style="color:#D4AF37;font-family:Outfit,sans-serif;font-weight:700;margin:40px 0 20px;">Categorías</h3>'
    . '[product_categories columns="4" hide_empty="0"]'
    . '<h3 style="color:#D4AF37;font-family:Outfit,sans-serif;font-weight:700;margin:40px 0 20px;">Nuevos Ingresos</h3>'
    . '[products limit="12" columns="3" orderby="date" order="DESC"]';

$page = get_page_by_path('inicio');
if ($page) {
    wp_update_post(['ID' => $page->ID, 'post_content' => $content]);
    $pid = $page->ID;
    echo "Updated Inicio page: ID=$pid\n";
} else {
    $pid = wp_insert_post([
        'post_title'   => 'Inicio',
        'post_name'    => 'inicio',
        'post_content' => $content,
        'post_status'  => 'publish',
        'post_type'    => 'page'
    ]);
    echo "Created Inicio page: ID=$pid\n";
}

update_option('show_on_front', 'page');
update_option('page_on_front', $pid);
echo "Set as static front page.\n";
