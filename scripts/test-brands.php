<?php
define('ABSPATH', '/var/www/html/');
require ABSPATH . 'wp-load.php';

// 1. Check if taxonomy exists
echo "Taxonomy 'pwb-brand' exists: " . (taxonomy_exists('pwb-brand') ? 'YES' : 'NO') . "\n";

// 2. Try creating a test brand
$result = wp_insert_term('TestBrand', 'pwb-brand', ['slug' => 'test-brand', 'description' => 'test']);
if (is_wp_error($result)) {
    echo "Error creating brand: " . $result->get_error_message() . "\n";
} else {
    echo "Created brand ID: " . $result['term_id'] . "\n";
    // Clean up
    wp_delete_term($result['term_id'], 'pwb-brand');
    echo "Cleaned up test brand\n";
}

// 3. Check existing brands
$brands = get_terms(['taxonomy' => 'pwb-brand', 'hide_empty' => false]);
if (is_wp_error($brands)) {
    echo "Error getting brands: " . $brands->get_error_message() . "\n";
} else {
    echo "Existing brands count: " . count($brands) . "\n";
}

// 4. Test the REST API endpoint from inside
$rest_url = rest_url('wp/v2/pwb-brand');
echo "REST URL: " . $rest_url . "\n";
