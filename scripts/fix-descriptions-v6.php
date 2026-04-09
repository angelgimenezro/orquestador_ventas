<?php
/**
 * v6: Fix remaining broken HTML patterns from Fastrax source data.
 * 
 * Patterns to fix:
 * 1. <strong>"50%" align="left">VALUE</td> → <td>VALUE</td> (broken color/label row)
 * 2. Any orphaned "50%" or attribute fragments inside <strong> tags
 * 
 * Usage: docker exec wp_app php /tmp/fix-descriptions-v6.php
 */

define('ABSPATH', '/var/www/html/');
require_once ABSPATH . 'wp-load.php';

global $wpdb;

echo "=== Fix Broken HTML Patterns v6 ===\n\n";

$products = $wpdb->get_results(
    "SELECT ID, post_excerpt, post_content FROM {$wpdb->posts} WHERE post_type='product'"
);

$fixed = 0;
$skipped = 0;

foreach ($products as $p) {
    $newExcerpt = fixBrokenPatterns($p->post_excerpt);
    $newContent = fixBrokenPatterns($p->post_content);
    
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


function fixBrokenPatterns($text) {
    if (!$text) return $text;
    $cleaned = $text;
    
    // Pattern: <strong>"50%" align="left">VALUE</td>
    // This is a broken row where the <td> attributes leaked into <strong>
    // Replace with: <strong>VALUE</strong></td>
    $cleaned = preg_replace(
        '/<strong>"[^"]*"\s+align="[^"]*">(.*?)<\/td>/i',
        '<strong>$1</strong></td>',
        $cleaned
    );
    
    // Pattern: <strong>"50%" align="left">VALUE</strong></td>
    $cleaned = preg_replace(
        '/<strong>"[^"]*"\s+align="[^"]*">(.*?)<\/strong>/i',
        '<strong>$1</strong>',
        $cleaned
    );
    
    // Clean up any remaining «50%» guillemet patterns
    $cleaned = preg_replace('/«[^»]*»\s*align\s*=\s*«[^»]*»\s*>/i', '', $cleaned);
    
    // Fix rows that have only a <td> with a value but missing the label <td>
    // e.g., <tr>...<td><strong>VALUE</strong></td></tr> where there should be 2 TDs
    // Check for <tr>...<td>...<strong>NOT_A_LABEL</strong>...</td>...</tr> with only 1 TD
    // This is tricky so just leave it — the CSS td:first-child will style it gold anyway
    
    return $cleaned;
}
