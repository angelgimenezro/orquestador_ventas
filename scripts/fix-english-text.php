<?php
/**
 * Fix all English text issues:
 * 1. Replace default English sidebar widgets with Spanish WooCommerce ones
 * 2. Delete default "Hello world!" post
 * 3. Delete default "A WordPress Commenter" comment
 * 4. Rename "Uncategorized" category to "Sin categoría"
 */
define('ABSPATH', '/var/www/html/');
require ABSPATH . 'wp-load.php';

// 1. SIDEBAR: Replace English block widgets with Spanish WooCommerce widgets
$sidebars = get_option('sidebars_widgets', []);
$sidebars['sidebar-1'] = [
    'woocommerce_product_search-2',
    'woocommerce_product_categories-2',
    'pwb_filter_by_brand_widget-2',
    'woocommerce_price_filter-2'
];
update_option('sidebars_widgets', $sidebars);

// Configure each widget
$search_widget = get_option('widget_woocommerce_product_search', []);
$search_widget[2] = ['title' => 'Buscar Productos'];
$search_widget['_multiwidget'] = 1;
update_option('widget_woocommerce_product_search', $search_widget);

$cat_widget = get_option('widget_woocommerce_product_categories', []);
$cat_widget[2] = [
    'title' => 'Categorías',
    'orderby' => 'name',
    'dropdown' => 0,
    'count' => 1,
    'hierarchical' => 1,
    'show_children_only' => 0,
    'hide_empty' => 1
];
$cat_widget['_multiwidget'] = 1;
update_option('widget_woocommerce_product_categories', $cat_widget);

$brand_widget = get_option('widget_pwb_filter_by_brand_widget', []);
$brand_widget[2] = ['title' => 'Marcas', 'hide_empty' => 1, 'show_count' => 1];
$brand_widget['_multiwidget'] = 1;
update_option('widget_pwb_filter_by_brand_widget', $brand_widget);

$price_widget = get_option('widget_woocommerce_price_filter', []);
$price_widget[2] = ['title' => 'Filtrar por Precio'];
$price_widget['_multiwidget'] = 1;
update_option('widget_woocommerce_price_filter', $price_widget);

echo "✅ Sidebar widgets replaced with Spanish WooCommerce widgets\n";

// 2. DELETE default "Hello world!" post
$hello = get_page_by_path('hello-world', OBJECT, 'post');
if (!$hello) {
    $hello = get_page_by_path('hola-mundo', OBJECT, 'post');
}
if ($hello) {
    wp_delete_post($hello->ID, true);
    echo "✅ Deleted default Hello World post\n";
} else {
    echo "ℹ️ No Hello World post found\n";
}

// 3. DELETE sample page
$sample = get_page_by_path('sample-page', OBJECT, 'page');
if (!$sample) {
    $sample = get_page_by_path('pagina-ejemplo', OBJECT, 'page');
}
if ($sample) {
    wp_delete_post($sample->ID, true);
    echo "✅ Deleted sample page\n";
}

// 4. DELETE default comment
$comments = get_comments(['number' => 1, 'post_id' => 0, 'status' => 'all']);
if (empty($comments)) {
    $comments = get_comments(['number' => 5, 'status' => 'all']);
}
foreach ($comments as $c) {
    if (stripos($c->comment_author, 'WordPress') !== false || $c->comment_ID == 1) {
        wp_delete_comment($c->comment_ID, true);
        echo "✅ Deleted default WordPress comment\n";
    }
}

// 5. Rename "Uncategorized" product_cat to "General"
$uncat = get_term_by('slug', 'uncategorized', 'product_cat');
if ($uncat) {
    wp_update_term($uncat->term_id, 'product_cat', ['name' => 'General', 'slug' => 'general']);
    echo "✅ Renamed 'Uncategorized' product category to 'General'\n";
}

// Also rename the blog post category
$uncat_post = get_term_by('slug', 'uncategorized', 'category');
if (!$uncat_post) {
    $uncat_post = get_term_by('slug', 'sin-categoria', 'category');
}
if ($uncat_post) {
    wp_update_term($uncat_post->term_id, 'category', ['name' => 'General', 'slug' => 'general']);
    echo "✅ Renamed blog 'Uncategorized'/'Sin categoría' to 'General'\n";
}

// 6. Mark sidebar as populated
update_option('dubai_sidebar_populated', true);

// 7. Flush cache
wp_cache_flush();
echo "✅ Cache flushed. All done!\n";
