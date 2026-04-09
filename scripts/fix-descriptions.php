<?php
/**
 * Runs INSIDE the WordPress container.
 * URL-decodes and strips inline colors from ALL product descriptions.
 * Usage: docker exec wp_app php /tmp/fix-descriptions.php
 */

// Bootstrap WordPress for $wpdb
define('ABSPATH', '/var/www/html/');
define('WPINC', 'wp-includes');
require_once ABSPATH . 'wp-config.php';
require_once ABSPATH . 'wp-includes/wp-db.php';

global $wpdb;

echo "=== Fix Product Descriptions (PHP) ===\n\n";

// Get all products
$products = $wpdb->get_results(
    "SELECT ID, post_excerpt, post_content FROM {$wpdb->posts} 
     WHERE post_type='product' AND post_status='publish'"
);

echo "Found " . count($products) . " products.\n\n";

$fixed = 0;
$skipped = 0;

foreach ($products as $p) {
    $changed = false;
    
    // URL-decode excerpt
    $newExcerpt = $p->post_excerpt;
    if ($newExcerpt && preg_match('/%[0-9A-Fa-f]{2}/', $newExcerpt)) {
        $decoded = urldecode($newExcerpt);
        $decoded = stripInlineColors($decoded);
        if ($decoded !== $newExcerpt) {
            $newExcerpt = $decoded;
            $changed = true;
        }
    }
    
    // URL-decode content
    $newContent = $p->post_content;
    if ($newContent && preg_match('/%[0-9A-Fa-f]{2}/', $newContent)) {
        $decoded = urldecode($newContent);
        $decoded = stripInlineColors($decoded);
        if ($decoded !== $newContent) {
            $newContent = $decoded;
            $changed = true;
        }
    }
    
    if ($changed) {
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
            echo "  ✓ Fixed product {$p->ID}\n";
        } else {
            echo "  ✗ Error updating product {$p->ID}: " . $wpdb->last_error . "\n";
        }
    } else {
        $skipped++;
    }
}

echo "\n=== Done ===\n";
echo "Fixed: $fixed, Skipped (no encoding): $skipped\n";

function stripInlineColors($html) {
    if (!$html) return '';
    // Remove inline color declarations
    $html = preg_replace('/color\s*:\s*[^;}"\']+;?/i', '', $html);
    // Remove background-color
    $html = preg_replace('/background-color\s*:\s*[^;}"\']+;?/i', '', $html);
    // Remove font-family overrides
    $html = preg_replace('/font-family\s*:\s*[^;}"\']+;?/i', '', $html);
    // Clean empty style attributes
    $html = preg_replace('/\s*style\s*=\s*"[;\s]*"/i', '', $html);
    return $html;
}
