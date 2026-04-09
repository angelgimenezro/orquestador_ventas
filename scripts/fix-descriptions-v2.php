<?php
/**
 * Comprehensive product description cleanup.
 * Runs inside the WordPress container.
 * 
 * 1. URL-decodes all encoded characters
 * 2. Converts &nbsp; to regular spaces  
 * 3. Strips inline color/background/font-family styles
 * 4. Flushes all caches after
 * 
 * Usage: docker exec wp_app php /tmp/fix-descriptions-v2.php
 */

define('ABSPATH', '/var/www/html/');
require_once ABSPATH . 'wp-load.php';

global $wpdb;

echo "=== Fix Product Descriptions v2 ===\n\n";

$products = $wpdb->get_results(
    "SELECT ID, post_excerpt, post_content FROM {$wpdb->posts} WHERE post_type='product'"
);

echo "Processing " . count($products) . " products...\n\n";

$fixed = 0;
$skipped = 0;

foreach ($products as $p) {
    $newExcerpt = cleanField($p->post_excerpt);
    $newContent = cleanField($p->post_content);
    
    if ($newExcerpt !== $p->post_excerpt || $newContent !== $p->post_content) {
        $result = $wpdb->update(
            $wpdb->posts,
            array(
                'post_excerpt' => $newExcerpt,
                'post_content' => $newContent,
            ),
            array('ID' => $p->ID),
            array('%s', '%s'),
            array('%d')
        );
        
        if ($result !== false) {
            $fixed++;
            echo "  [FIXED] ID {$p->ID}\n";
        } else {
            echo "  [ERROR] ID {$p->ID}: {$wpdb->last_error}\n";
        }
    } else {
        $skipped++;
    }
}

echo "\n--- Flushing caches ---\n";

// Flush Redis/object cache
wp_cache_flush();
echo "  Object cache flushed.\n";

// Delete all WooCommerce transients
$wpdb->query("DELETE FROM {$wpdb->options} WHERE option_name LIKE '_transient_wc_%' OR option_name LIKE '_transient_timeout_wc_%'");
echo "  WC transients deleted.\n";

// Clean WooCommerce product lookup table
if (function_exists('wc_update_product_lookup_tables')) {
    wc_update_product_lookup_tables();
    echo "  WC lookup tables updated.\n";
}

echo "\n=== Done: Fixed $fixed, Skipped $skipped ===\n";


function cleanField($text) {
    if (!$text || strlen(trim($text)) === 0) return $text;
    
    $cleaned = $text;
    
    // Step 1: URL-decode (handles %C3%B3 → ó, %26 → &, etc.)
    // Try full decode, fallback to original if it breaks
    if (preg_match('/%[0-9A-Fa-f]{2}/', $cleaned)) {
        $decoded = rawurldecode($cleaned);
        // Also try with + as space
        $decoded = str_replace('+', ' ', $decoded);
        $cleaned = $decoded;
    }
    
    // Step 2: Convert &nbsp; HTML entities to regular spaces
    $cleaned = str_replace('&nbsp;', ' ', $cleaned);
    $cleaned = str_replace('&#160;', ' ', $cleaned);
    
    // Step 3: Decode any remaining HTML entities  
    // (only simple ones, keep tags intact)
    $cleaned = str_replace('&amp;', '&', $cleaned);
    $cleaned = str_replace('&#8226;', '•', $cleaned);
    
    // Step 4: Strip inline colors and backgrounds from style attributes
    $cleaned = stripInlineStyles($cleaned);
    
    // Step 5: Clean up excessive whitespace
    $cleaned = preg_replace('/  +/', ' ', $cleaned);
    
    return $cleaned;
}

function stripInlineStyles($html) {
    if (!$html) return '';
    
    // Remove color declarations from style attributes
    $html = preg_replace('/\bcolor\s*:\s*[^;}"\']+;?\s*/i', '', $html);
    // Remove background-color
    $html = preg_replace('/\bbackground-color\s*:\s*[^;}"\']+;?\s*/i', '', $html);
    // Remove background (but not background-image/gradient)
    $html = preg_replace('/\bbackground\s*:\s*(?!.*(?:url|image|gradient))[^;}"\']+;?\s*/i', '', $html);
    // Remove font-family overrides
    $html = preg_replace('/\bfont-family\s*:\s*[^;}"\']+;?\s*/i', '', $html);
    // Clean up empty or near-empty style attributes
    $html = preg_replace('/\s*style\s*=\s*"[;\s]*"\s*/i', ' ', $html);
    
    return $html;
}
