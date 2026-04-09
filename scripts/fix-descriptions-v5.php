<?php
/**
 * v5 FINAL: Re-fetch descriptions from Fastrax API and properly decode.
 * 
 * The previous cleanup scripts corrupted the HTML table structure.
 * This script directly calls the Fastrax API (ope=2) for each product's SKU,
 * gets the raw description (des) and short description (bre),
 * applies proper urldecode, strips inline styles, and updates the DB.
 * 
 * Usage: docker exec wp_app php /tmp/fix-descriptions-v5.php
 */

define('ABSPATH', '/var/www/html/');
require_once ABSPATH . 'wp-load.php';

global $wpdb;

// Fastrax API config (from .env)
$FASTRAX_URL = 'https://sisfx247.fastrax.com.py:60253/MarketPlace/estatus.php';
$FASTRAX_USER = '56137';
$FASTRAX_PASS = '#,@BZ6*k<qB&GUeH.trWS)zE4=+dzM';

echo "=== Fix Product Descriptions v5 (re-fetch from Fastrax) ===\n\n";

// Get all product SKUs from DB
$products = $wpdb->get_results(
    "SELECT p.ID, m.meta_value as fastrax_sku 
     FROM {$wpdb->posts} p 
     JOIN {$wpdb->postmeta} m ON p.ID = m.post_id AND m.meta_key = '_fastrax_sku'
     WHERE p.post_type = 'product'"
);

echo "Found " . count($products) . " products with Fastrax SKUs.\n\n";

// Group SKUs into batches of 50
$skuToId = [];
$allSkus = [];
foreach ($products as $p) {
    if ($p->fastrax_sku) {
        $skuToId[$p->fastrax_sku] = $p->ID;
        $allSkus[] = $p->fastrax_sku;
    }
}

$batches = array_chunk($allSkus, 50);
$fixed = 0;
$errors = 0;
$noData = 0;

foreach ($batches as $batchIdx => $batch) {
    echo "Batch " . ($batchIdx + 1) . "/" . count($batches) . " (" . count($batch) . " SKUs)...\n";
    
    // Call Fastrax API with ope=2 to get product details
    $skuList = implode(',', $batch);
    
    $ch = curl_init();
    curl_setopt_array($ch, [
        CURLOPT_URL => $FASTRAX_URL,
        CURLOPT_POST => true,
        CURLOPT_POSTFIELDS => http_build_query([
            'cod' => $FASTRAX_USER,
            'pas' => $FASTRAX_PASS,
            'ope' => '2',
            'sku' => $skuList
        ]),
        CURLOPT_RETURNTRANSFER => true,
        CURLOPT_SSL_VERIFYPEER => false,
        CURLOPT_SSL_VERIFYHOST => false,
        CURLOPT_TIMEOUT => 60,
    ]);
    
    $response = curl_exec($ch);
    $httpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);
    $curlError = curl_error($ch);
    curl_close($ch);
    
    if ($curlError || $httpCode >= 400) {
        echo "  [API ERROR] HTTP $httpCode: $curlError\n";
        $errors += count($batch);
        continue;
    }
    
    // Parse response - could be JSON or query-string encoded
    $data = json_decode($response, true);
    if (!$data) {
        // Try parsing as something else
        echo "  [PARSE ERROR] Could not parse API response (" . strlen($response) . " bytes)\n";
        echo "  Response preview: " . substr($response, 0, 200) . "\n";
        $errors += count($batch);
        continue;
    }
    
    // Process each product in the response
    $items = is_array($data) ? $data : [$data];
    
    // The response may be nested - flatten it
    $flatItems = [];
    flattenResponse($data, $flatItems);
    
    foreach ($flatItems as $item) {
        $sku = $item['sku'] ?? $item['SKU'] ?? null;
        if (!$sku || !isset($skuToId[$sku])) continue;
        
        $wpId = $skuToId[$sku];
        
        $rawDes = $item['des'] ?? '';
        $rawBre = $item['bre'] ?? '';
        
        if (!$rawDes && !$rawBre) {
            $noData++;
            continue;
        }
        
        // Properly decode the description
        $cleanDes = cleanDescription($rawDes);
        $cleanBre = cleanDescription($rawBre);
        
        $result = $wpdb->update(
            $wpdb->posts,
            ['post_content' => $cleanDes, 'post_excerpt' => $cleanBre],
            ['ID' => $wpId],
            ['%s', '%s'],
            ['%d']
        );
        
        if ($result !== false) {
            $fixed++;
            echo "  [OK] SKU $sku -> WP ID $wpId\n";
        } else {
            $errors++;
            echo "  [DB ERROR] SKU $sku -> WP ID $wpId: {$wpdb->last_error}\n";
        }
    }
}

echo "\n--- Flushing caches ---\n";
wp_cache_flush();
$wpdb->query("DELETE FROM {$wpdb->options} WHERE option_name LIKE '_transient_wc_%' OR option_name LIKE '_transient_timeout_wc_%'");
echo "  Done.\n";

echo "\n=== Results: Fixed $fixed, API/parse errors $errors, No data $noData ===\n";


function cleanDescription($text) {
    if (!$text) return '';
    $clean = str_replace('+', ' ', $text);
    $clean = rawurldecode($clean);
    // Convert &nbsp; to spaces  
    $clean = str_replace(['&nbsp;', '&#160;'], ' ', $clean);
    $clean = str_replace('&amp;', '&', $clean);
    $clean = str_replace('&#8226;', '•', $clean);
    // Strip inline color/background/font-family
    $clean = preg_replace('/\bcolor\s*:\s*[^;}"\']+;?\s*/i', '', $clean);
    $clean = preg_replace('/\bbackground-color\s*:\s*[^;}"\']+;?\s*/i', '', $clean);
    $clean = preg_replace('/\bbackground\s*:\s*(?!.*(?:url|image|gradient))[^;}"\']+;?\s*/i', '', $clean);
    $clean = preg_replace('/\bfont-family\s*:\s*[^;}"\']+;?\s*/i', '', $clean);
    $clean = preg_replace('/\s*style\s*=\s*"[;\s]*"/i', '', $clean);
    return $clean;
}

function flattenResponse($data, &$result) {
    if (!is_array($data)) return;
    
    // Check if this level has a 'sku' key
    if (isset($data['sku']) || isset($data['SKU'])) {
        $result[] = $data;
        return;
    }
    
    // Recursively check sub-arrays
    foreach ($data as $item) {
        if (is_array($item)) {
            flattenResponse($item, $result);
        }
    }
}
