<?php
/**
 * Plugin Name: Extended REST API for Brands
 * Description: Allows WooCommerce REST API to accept pwb-brand attributes natively and forces descriptions on PWB terms.
 */

// 1. Force linking of brands to products during REST API import
add_action('woocommerce_rest_insert_product_object', 'add_brands_to_product_via_api', 10, 3);
function add_brands_to_product_via_api($product, $request, $creating)
{
    $pwb_brands = $request->get_param('pwb-brand');
    if (!empty($pwb_brands) && is_array($pwb_brands)) {
        $brand_ids = array_map('intval', $pwb_brands);
        wp_set_object_terms($product->get_id(), $brand_ids, 'pwb-brand');
    }
}

// 2. Force saving of HTML comments (fx:id) into pwb-brand description via REST API
add_filter('rest_pre_insert_pwb-brand', 'force_save_pwb_brand_desc', 10, 2);
add_filter('rest_pre_update_pwb-brand', 'force_save_pwb_brand_desc', 10, 2);

function force_save_pwb_brand_desc($prepared_term, $request)
{
    $desc = $request->get_param('description');
    if (!$desc) {
        $body = json_decode($request->get_body(), true);
        if (isset($body['description'])) {
            $desc = $body['description'];
        }
    }
    if ($desc) {
        $prepared_term->description = $desc;
    }
    return $prepared_term;
}

// 3. Custom WC REST API endpoint: /wc/v3/brands
// Uses WooCommerce consumer key/secret auth — no Application Password needed.
add_action('rest_api_init', function () {
    // GET /wc/v3/brands — list all brands
    register_rest_route('wc/v3', '/brands', [
        'methods'             => 'GET',
        'callback'            => 'wc_custom_get_brands',
        'permission_callback' => 'wc_custom_brands_permission',
        'args'                => [
            'per_page' => ['default' => 100, 'sanitize_callback' => 'absint'],
            'page'     => ['default' => 1,   'sanitize_callback' => 'absint'],
        ],
    ]);

    // POST /wc/v3/brands — create or update a brand (idempotent by slug)
    register_rest_route('wc/v3', '/brands', [
        'methods'             => 'POST',
        'callback'            => 'wc_custom_create_brand',
        'permission_callback' => 'wc_custom_brands_permission',
    ]);

    // POST /wc/v3/brands/{id} — update existing brand description
    register_rest_route('wc/v3', '/brands/(?P<id>[\d]+)', [
        'methods'             => 'POST',
        'callback'            => 'wc_custom_update_brand',
        'permission_callback' => 'wc_custom_brands_permission',
        'args'                => [
            'id' => ['validate_callback' => fn($p) => is_numeric($p)],
        ],
    ]);
});

function wc_custom_brands_permission()
{
    return current_user_can('manage_woocommerce') || current_user_can('edit_products');
}

function wc_custom_get_brands($request)
{
    $per_page = $request->get_param('per_page') ?: 100;
    $page     = $request->get_param('page') ?: 1;
    $offset   = ($page - 1) * $per_page;

    $terms = get_terms([
        'taxonomy'   => 'pwb-brand',
        'hide_empty' => false,
        'number'     => $per_page,
        'offset'     => $offset,
    ]);

    if (is_wp_error($terms)) {
        return new WP_Error('wc_brands_error', $terms->get_error_message(), ['status' => 500]);
    }

    $data = array_map(function ($term) {
        return [
            'id'          => $term->term_id,
            'name'        => $term->name,
            'slug'        => $term->slug,
            'description' => $term->description,
            'count'       => $term->count,
        ];
    }, $terms);

    return rest_ensure_response($data);
}

function wc_custom_create_brand($request)
{
    $name        = sanitize_text_field($request->get_param('name'));
    $slug        = sanitize_title($request->get_param('slug') ?: $name);
    $description = wp_kses_post($request->get_param('description') ?: '');

    if (empty($name)) {
        return new WP_Error('missing_name', 'Brand name is required.', ['status' => 400]);
    }

    $existing = get_term_by('slug', $slug, 'pwb-brand');
    if ($existing) {
        wp_update_term($existing->term_id, 'pwb-brand', ['description' => $description]);
        return rest_ensure_response([
            'id'          => $existing->term_id,
            'name'        => $existing->name,
            'slug'        => $existing->slug,
            'description' => $description,
            'status'      => 'updated',
        ]);
    }

    $result = wp_insert_term($name, 'pwb-brand', [
        'slug'        => $slug,
        'description' => $description,
    ]);

    if (is_wp_error($result)) {
        return new WP_Error('insert_failed', $result->get_error_message(), ['status' => 500]);
    }

    return rest_ensure_response([
        'id'          => $result['term_id'],
        'name'        => $name,
        'slug'        => $slug,
        'description' => $description,
        'status'      => 'created',
    ]);
}

function wc_custom_update_brand($request)
{
    $id          = (int) $request->get_param('id');
    $description = wp_kses_post($request->get_param('description') ?: '');

    $result = wp_update_term($id, 'pwb-brand', ['description' => $description]);

    if (is_wp_error($result)) {
        return new WP_Error('update_failed', $result->get_error_message(), ['status' => 500]);
    }

    return rest_ensure_response(['id' => $id, 'description' => $description, 'status' => 'updated']);
}
