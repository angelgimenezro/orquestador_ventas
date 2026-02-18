<?php
require('/var/www/html/wp-load.php');
$attrs = wc_get_attribute_taxonomies();
if ($attrs) {
    foreach ($attrs as $attr) {
        // echo "Checking: " . $attr->attribute_name . " (" . $attr->attribute_id . ")\n";
        if ($attr->attribute_name == 'marca' || strtolower($attr->attribute_label) == 'marca') {
            echo "MATCH_FOUND\n";
            echo "ID:" . $attr->attribute_id . "\n";
            echo "SLUG:" . $attr->attribute_name . "\n";
        }
    }
} else {
    echo "NO_ATTRIBUTES_FOUND\n";
}
