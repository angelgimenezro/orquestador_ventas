<?php
/**
 * v4: Fix malformed <td width= without attribute value.
 * 
 * After previous cleanups, TD tags lost their width attributes but kept the
 * "width=" prefix. Fix: remove the orphaned width= from td tags.
 * 
 * Usage: docker exec wp_app php /tmp/fix-descriptions-v4.php
 */

define('ABSPATH', '/var/www/html/');
require_once ABSPATH . 'wp-load.php';

global $wpdb;

echo "=== Fix Product Descriptions v4 (repair TD tags) ===\n\n";

$products = $wpdb->get_results(
    "SELECT ID, post_excerpt, post_content FROM {$wpdb->posts} WHERE post_type='product'"
);

echo "Processing " . count($products) . " products...\n\n";

$fixed = 0;
$skipped = 0;

foreach ($products as $p) {
    $newExcerpt = fixBrokenTags($p->post_excerpt);
    $newContent = fixBrokenTags($p->post_content);
    
    if ($newExcerpt !== $p->post_excerpt || $newContent !== $p->post_content) {
        $wpdb->update(
            $wpdb->posts,
            ['post_excerpt' => $newExcerpt, 'post_content' => $newContent],
            ['ID' => $p->ID],
            ['%s', '%s'],
            ['%d']
        );
        $fixed++;
        echo "  [FIXED] ID {$p->ID}\n";
    } else {
        $skipped++;
    }
}

echo "\n--- Flushing caches ---\n";
wp_cache_flush();
$wpdb->query("DELETE FROM {$wpdb->options} WHERE option_name LIKE '_transient_wc_%' OR option_name LIKE '_transient_timeout_wc_%'");
echo "  Done.\n\n=== Fixed $fixed, Skipped $skipped ===\n";


function fixBrokenTags($text) {
    if (!$text) return $text;
    
    $cleaned = $text;
    
    // Fix <td width=CONTENT without closing >
    // Pattern: <td width= followed by content (not a quote) until >
    // Replace with just <td>
    $cleaned = preg_replace('/<td\s+width=(?!"|\')[^>]*>/i', '<td>', $cleaned);
    
    // Also fix <td width="50%" align="right"> to just <td> for cleaner output
    $cleaned = preg_replace('/<td\s+width="[^"]*"\s*align="[^"]*"\s*>/i', '<td>', $cleaned);
    
    // Fix table width/align attributes too
    $cleaned = preg_replace('/<table\s+width="[^"]*"\s*align="[^"]*"/', '<table', $cleaned);
    
    // Remove class="table table-hover" (Bootstrap classes don't apply here)
    $cleaned = preg_replace('/\s*class="table[^"]*"/', '', $cleaned);
    
    // Clean border-bottom-style: 1px solid (should be border-bottom: 1px solid)
    // but actually just remove all inline styles since CSS handles it
    $cleaned = preg_replace('/\s*style="[^"]*"/i', '', $cleaned);
    
    return $cleaned;
}
