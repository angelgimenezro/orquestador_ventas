<?php
/**
 * v3: Fix broken HTML fragments in product descriptions.
 * 
 * After URL-decoding, some products have corrupted HTML like:
 *   <strong>"50%" align="left">Negro</td>
 * This should have been a proper <td> tag but the decode broke it.
 * 
 * This script:
 * 1. Fixes broken HTML table fragments
 * 2. Normalizes all bold elements to <strong> (removes inline font-weight spans)
 * 3. Re-runs urldecode for any remaining encoded chars
 * 4. Strips inline colors/backgrounds
 * 
 * Usage: docker exec wp_app php /tmp/fix-descriptions-v3.php
 */

define('ABSPATH', '/var/www/html/');
require_once ABSPATH . 'wp-load.php';

global $wpdb;

echo "=== Fix Product Descriptions v3 (HTML repair) ===\n\n";

$products = $wpdb->get_results(
    "SELECT ID, post_excerpt, post_content FROM {$wpdb->posts} WHERE post_type='product'"
);

echo "Processing " . count($products) . " products...\n\n";

$fixed = 0;
$skipped = 0;

foreach ($products as $p) {
    $newExcerpt = fixContent($p->post_excerpt);
    $newContent = fixContent($p->post_content);
    
    if ($newExcerpt !== $p->post_excerpt || $newContent !== $p->post_content) {
        $result = $wpdb->update(
            $wpdb->posts,
            ['post_excerpt' => $newExcerpt, 'post_content' => $newContent],
            ['ID' => $p->ID],
            ['%s', '%s'],
            ['%d']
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
wp_cache_flush();
$wpdb->query("DELETE FROM {$wpdb->options} WHERE option_name LIKE '_transient_wc_%' OR option_name LIKE '_transient_timeout_wc_%'");
echo "  All caches flushed.\n";

echo "\n=== Done: Fixed $fixed, Skipped $skipped ===\n";


function fixContent($text) {
    if (!$text || strlen(trim($text)) === 0) return $text;
    
    $cleaned = $text;
    
    // Step 1: URL-decode any remaining encoded chars
    if (preg_match('/%[0-9A-Fa-f]{2}/', $cleaned)) {
        $cleaned = rawurldecode($cleaned);
    }
    
    // Step 2: Fix broken HTML fragments
    // Pattern: "50%" align="left"> (orphaned td attributes rendered as text)
    $cleaned = preg_replace('/"(\d+%?)"\s*align\s*=\s*"(left|right|center)"\s*>/i', '', $cleaned);
    // Pattern: «50%» align=»left»> (same but with guillemets from encoding)
    $cleaned = preg_replace('/«(\d+%?)»\s*align\s*=\s*«(left|right|center)»\s*>/i', '', $cleaned);
    
    // Step 3: Convert &nbsp; to spaces
    $cleaned = str_replace(['&nbsp;', '&#160;'], ' ', $cleaned);
    $cleaned = str_replace('&amp;', '&', $cleaned);
    $cleaned = str_replace('&#8226;', '•', $cleaned);
    
    // Step 4: Normalize bold elements — convert <span style="font-weight: bold/600"> to <strong>
    $cleaned = preg_replace(
        '/<span\s+style\s*=\s*"[^"]*font-weight\s*:\s*(bold|[6-9]00)[^"]*"\s*>/i',
        '<strong>',
        $cleaned
    );
    $cleaned = str_replace('</span>', '</strong>', $cleaned);
    // But only if the </span> was actually closing a bold span — since we can't perfectly determine that,
    // let's be more precise: find <span...font-weight...>...</span> and replace with <strong>...</strong>
    // Actually, the simple approach above may create extra </strong>. Let's revert and be more careful:
    // Re-read the original and do a proper replacement
    $cleaned = $text; // Reset

    // Step 1: URL-decode
    if (preg_match('/%[0-9A-Fa-f]{2}/', $cleaned)) {
        $cleaned = rawurldecode($cleaned);
    }
    
    // Step 2: Fix broken HTML fragments
    $cleaned = preg_replace('/"(\d+%?)"\s*align\s*=\s*"(left|right|center)"\s*>/i', '', $cleaned);
    $cleaned = preg_replace('/«(\d+%?)»\s*align\s*=\s*«(left|right|center)»\s*>/i', '', $cleaned);
    
    // Step 3: Convert &nbsp; to spaces
    $cleaned = str_replace(['&nbsp;', '&#160;'], ' ', $cleaned);
    $cleaned = str_replace('&amp;', '&', $cleaned);
    $cleaned = str_replace('&#8226;', '•', $cleaned);
    
    // Step 4: Strip inline color/background/font-family styles
    $cleaned = preg_replace('/\bcolor\s*:\s*[^;}"\']+;?\s*/i', '', $cleaned);
    $cleaned = preg_replace('/\bbackground-color\s*:\s*[^;}"\']+;?\s*/i', '', $cleaned);
    $cleaned = preg_replace('/\bbackground\s*:\s*(?!.*(?:url|image|gradient))[^;}"\']+;?\s*/i', '', $cleaned);
    $cleaned = preg_replace('/\bfont-family\s*:\s*[^;}"\']+;?\s*/i', '', $cleaned);
    
    // Step 5: Clean up empty style attributes
    $cleaned = preg_replace('/\s*style\s*=\s*"[;\s]*"/i', '', $cleaned);
    
    // Step 6: Normalize <span style="font-weight: bold/600"> to <strong>
    // This ensures CSS targets work consistently
    $cleaned = preg_replace_callback(
        '/<span([^>]*)style\s*=\s*"([^"]*font-weight\s*:\s*(?:bold|[6-9]00)[^"]*)"([^>]*)>(.*?)<\/span>/is',
        function($m) {
            return '<strong>' . $m[4] . '</strong>';
        },
        $cleaned
    );
    
    // Step 7: Clean up excessive whitespace
    $cleaned = preg_replace('/  +/', ' ', $cleaned);
    
    return $cleaned;
}
