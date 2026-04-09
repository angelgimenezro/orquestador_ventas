<?php
define('ABSPATH', '/var/www/html/');
require_once ABSPATH . 'wp-load.php';
global $wpdb;

$raw = $wpdb->get_var("SELECT post_content FROM wp_posts WHERE ID=59");
$filtered = wp_kses_post($raw);

echo "=== RAW (first 400 chars) ===" . PHP_EOL;
echo substr($raw, 0, 400) . PHP_EOL;
echo PHP_EOL . "=== AFTER wp_kses_post (first 400 chars) ===" . PHP_EOL;
echo substr($filtered, 0, 400) . PHP_EOL;

echo PHP_EOL . "=== CONTENT MATCH ===" . PHP_EOL;
echo "Same? " . ($raw === $filtered ? 'YES' : 'NO') . PHP_EOL;
echo "Raw len: " . strlen($raw) . ", Filtered len: " . strlen($filtered) . PHP_EOL;

// Check for the value "KPM-725" specifically
echo PHP_EOL . "=== KPM-725 in raw? " . (strpos($raw, 'KPM-725') !== false ? 'YES' : 'NO') . PHP_EOL;
echo "=== KPM-725 in filtered? " . (strpos($filtered, 'KPM-725') !== false ? 'YES' : 'NO') . PHP_EOL;
