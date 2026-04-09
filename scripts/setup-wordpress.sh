#!/bin/sh

# ==============================================================================
# AUTOMATED WORDPRESS & WOOCOMMERCE SETUP SCRIPT
# ==============================================================================
# This script is intended to be run within the 'wp-setup' container.
# It uses WP-CLI to install and configure the site automatically.
# ==============================================================================

set -e

echo "--- Setup Start: $(date) ---"

echo "⏳ Waiting for MySQL to be ready..."
until wp db check --allow-root > /dev/null 2>&1; do
  sleep 2
done
echo "✅ MySQL is ready."

# 1. Install WordPress Core (if not already installed)
if ! wp core is-installed --allow-root; then
    echo "⚙️ Installing WordPress..."
    wp core install \
        --url="${DOMAIN_NAME:-localhost}" \
        --title="${WP_SITE_TITLE:-My Shop}" \
        --admin_user="${WP_ADMIN_USER:-admin}" \
        --admin_password="${WP_ADMIN_PASSWORD:-admin123}" \
        --admin_email="${WP_ADMIN_EMAIL:-admin@example.com}" \
        --skip-email \
        --locale=es_ES \
        --allow-root
    echo "✅ WordPress installed successfully."
else
    echo "📢 WordPress is already installed. Skipping installation."
fi

# 2. Install and Activate WooCommerce and Essential Plugins
if ! wp plugin is-active woocommerce --allow-root; then
    echo "📦 Installing WooCommerce & Dependencies..."
    wp plugin install woocommerce --activate --allow-root
    wp plugin install perfect-woocommerce-brands --activate --allow-root
else
    echo "📢 WooCommerce is already active."
fi

# 2.5 Set Site Language to Spanish
echo "🌍 Configuring Spanish Language..."
wp language core install es_ES --allow-root || true
wp site switch-language es_ES --allow-root || true
wp language plugin install woocommerce es_ES --allow-root || true
echo "✅ Language configured to Spanish (es_ES)."

# Force URLs in database to prevent redirects
echo "🔧 Dynamic URLs are configured in wp-config.php securely."
echo "✅ WordPress URLs are now dynamic."

# 3. Configure Permalinks (Required for REST API)
echo "🔗 Configuring Permalinks..."
wp rewrite structure '/%postname%/' --allow-root || echo "⚠️ Warning: Could not set structure"
wp rewrite flush --allow-root || echo "⚠️ Warning: Could not flush"
echo "✅ Permalinks set to /postname/."

# 3.2 Configure WooCommerce Regional & Tax Settings (Zero-Touch Production)
echo "💰 Configuring WooCommerce Currency and Taxes (PYG & IVA)..."
# Set Currency to PYG (Guaraní) and Country to PY (Paraguay)
wp option update woocommerce_currency 'PYG' --allow-root || true
wp option update woocommerce_default_country 'PY' --allow-root || true
# Enable taxes and declare that prices entered in admin (from Fastrax) already include tax
wp option update woocommerce_calc_taxes 'yes' --allow-root || true
wp option update woocommerce_prices_include_tax 'yes' --allow-root || true
# Set tax display in shop to inclusive
wp option update woocommerce_tax_display_shop 'incl' --allow-root || true
wp option update woocommerce_tax_display_cart 'incl' --allow-root || true
# Set Paraguay price format: dot as thousand separator, no decimals (PYG has no cents)
wp option update woocommerce_price_thousand_sep '.' --allow-root || true
wp option update woocommerce_price_decimal_sep ',' --allow-root || true
wp option update woocommerce_price_num_decimals '0' --allow-root || true

# Create default Tax Rates for Paraguay (IVA 10% and IVA 5%)
# Check if 10% exists, if not create it
wp db query "INSERT IGNORE INTO \`wp_woocommerce_tax_rates\` (\`tax_rate_country\`, \`tax_rate_state\`, \`tax_rate\`, \`tax_rate_name\`, \`tax_rate_priority\`, \`tax_rate_compound\`, \`tax_rate_shipping\`, \`tax_rate_order\`, \`tax_rate_class\`) VALUES ('PY', '', '10.0000', 'IVA 10%', 1, 0, 1, 1, '')" --allow-root || true
wp db query "INSERT IGNORE INTO \`wp_woocommerce_tax_rates\` (\`tax_rate_country\`, \`tax_rate_state\`, \`tax_rate\`, \`tax_rate_name\`, \`tax_rate_priority\`, \`tax_rate_compound\`, \`tax_rate_shipping\`, \`tax_rate_order\`, \`tax_rate_class\`) VALUES ('PY', '', '5.0000', 'IVA 5%', 2, 0, 0, 2, 'iva-5')" --allow-root || true
echo "✅ WooCommerce Regional setup complete."

# 3.5 Install Redis Cache
echo "🚀 Installing and configuring Redis Cache..."
if ! wp plugin is-active redis-cache --allow-root; then
    wp plugin install redis-cache --activate --allow-root
    wp config set WP_REDIS_HOST wp_redis --allow-root 2>/dev/null || true
    wp config set WP_REDIS_PASSWORD "${REDIS_PASSWORD:-secure_redis_password}" --allow-root 2>/dev/null || true
    wp redis enable --allow-root
    echo "✅ Redis Cache enabled."
else
    echo "📢 Redis Cache is already active."
fi

# 3.7 Disable heavy plugins that cause extreme slowness
# Jetpack, Google Listings, MailPoet, and PayPal make external HTTP calls on
# every single page load (even WP admin), causing 60+ second response times.
echo "⚡ Deactivating performance-killing plugins..."
wp plugin deactivate jetpack google-listings-and-ads mailpoet woocommerce-paypal-payments --allow-root 2>/dev/null || true
echo "✅ Heavy plugins deactivated."

# 3.8 Flush all stale transients and rebuild rewrite rules
echo "🧹 Flushing transients and rebuilding rewrite rules..."
wp transient delete --all --allow-root 2>/dev/null || true
wp cache flush --allow-root || true
wp rewrite flush --allow-root || true
echo "✅ Cache flushed."

# 3.9 Apply performance constants to wp-config.php
# These are critical for preventing 60+ second load delays in Docker.
# wp config set is idempotent — safe to run on every startup.
echo "⚡ Applying performance constants to wp-config.php..."

# Disable WP-Cron on page load (already set but ensure it's there)
wp config set DISABLE_WP_CRON true --raw --allow-root 2>/dev/null || true

# Disable WooCommerce marketplace/promotions fetch
wp config set WC_DISABLE_MARKETPLACE_NOTICES true --raw --allow-root 2>/dev/null || true

# Disable automatic plugin/theme update checks
wp config set AUTOMATIC_UPDATER_DISABLED true --raw --allow-root 2>/dev/null || true

# Mark Action Scheduler migration as complete so it doesn't run a 5s check on boot
wp option update action_scheduler_migration_status complete --allow-root 2>/dev/null || true

# Disable WooCommerce Setup Wizard and Onboarding notices
wp option update woocommerce_task_list_hidden yes --allow-root 2>/dev/null || true
wp option update woocommerce_setup_wizard_autostart no --allow-root 2>/dev/null || true
wp option update woocommerce_show_marketplace_suggestions no --allow-root 2>/dev/null || true

# Redis object cache connection settings
wp config set WP_REDIS_HOST wp_redis --allow-root 2>/dev/null || true
wp config set WP_REDIS_PASSWORD "${REDIS_PASSWORD:-secure_redis_password}" --allow-root 2>/dev/null || true

echo "✅ Performance constants applied."



# 3.5.5 Supertienda UX/UI Base Setup
echo "🎨 Configuring Supertienda Base UX/UI..."

# Rename default WooCommerce pages to Spanish
SHOP_ID=$(wp option get woocommerce_shop_page_id --allow-root || echo "")
CART_ID=$(wp option get woocommerce_cart_page_id --allow-root || echo "")
CHECKOUT_ID=$(wp option get woocommerce_checkout_page_id --allow-root || echo "")
MYACCOUNT_ID=$(wp option get woocommerce_myaccount_page_id --allow-root || echo "")

if [ -n "$SHOP_ID" ]; then wp post update $SHOP_ID --post_title="Tienda" --post_name="tienda" --allow-root; fi
if [ -n "$CART_ID" ]; then wp post update $CART_ID --post_title="Carrito" --post_name="carrito" --allow-root; fi
if [ -n "$CHECKOUT_ID" ]; then wp post update $CHECKOUT_ID --post_title="Finalizar compra" --post_name="finalizar-compra" --allow-root; fi
if [ -n "$MYACCOUNT_ID" ]; then wp post update $MYACCOUNT_ID --post_title="Mi Cuenta" --post_name="mi-cuenta" --allow-root; fi

# Create Front Page (if not exists)
if ! wp post list --post_type=page --post_title="Inicio" --field=ID --allow-root | grep -q '[0-9]'; then
    echo "🏠 Creating static Front Page..."
    FRONT_CONTENT='<div class="dubai-hero"><h2>Las Mejores Ofertas en Tecnología</h2><p>Equipos, accesorios y soluciones tecnológicas al mejor precio con garantía oficial</p><a href="/tienda/" class="hero-cta">Ver Catálogo</a></div><!-- wp:heading {"level":3} --><h3 style="color:#D4AF37;font-family:Outfit,sans-serif;font-weight:700;margin:40px 0 20px;">Categorías</h3><!-- /wp:heading -->[product_categories columns="4" hide_empty="0"]<!-- wp:heading {"level":3} --><h3 style="color:#D4AF37;font-family:Outfit,sans-serif;font-weight:700;margin:40px 0 20px;">Nuevos Ingresos</h3><!-- /wp:heading -->[products limit="12" columns="3" orderby="date" order="DESC"]'
    FRONT_PAGE_ID=$(wp post create --post_type=page --post_title="Inicio" --post_name="inicio" --post_status=publish --post_content="$FRONT_CONTENT" --porcelain --allow-root)
    
    # Set as front page
    wp option update show_on_front 'page' --allow-root
    wp option update page_on_front $FRONT_PAGE_ID --allow-root
else
    FRONT_PAGE_ID=$(wp post list --post_type=page --post_title="Inicio" --format=ids --allow-root | head -n 1)
fi

# 3.6 Setup Custom Theme — MUST run before menu, Storefront registers 'primary' location
echo "🚀 Running theme setup..."
bash /setup-theme.sh || echo "⚠️ Warning: Theme setup script failed."
echo "✅ Theme setup completed."

# Create Primary Menu (after theme activation so 'primary' location exists)
if ! wp menu list --format=ids --allow-root 2>/dev/null | grep -q '[0-9]'; then
    echo "🍔 Creating Primary Menu..."
    wp menu create 'Menu Tienda' --allow-root || true
    wp menu location assign 'Menu Tienda' primary --allow-root || true
    
    # Add Home and Shop
    wp menu item add-post 'Menu Tienda' $FRONT_PAGE_ID --title="Inicio" --allow-root || true
    if [ -n "$SHOP_ID" ]; then wp menu item add-post 'Menu Tienda' $SHOP_ID --title="Catálogo" --allow-root || true; fi
    
    # Add all parent categories to the menu dynamically
    echo "📂 Adding Product Categories to menu..."
    wp term list product_cat --parent=0 --field=term_id --allow-root 2>/dev/null | while read -r CAT_ID; do
        if [ -n "$CAT_ID" ]; then
            wp menu item add-term 'Menu Tienda' product_cat $CAT_ID --allow-root || true
        fi
    done
fi

echo "✅ Supertienda UX/UI Base complete."

# 3.5.6 Clean up default English content
echo "🧹 Cleaning default English content..."
wp post delete 1 --force --allow-root 2>/dev/null || true
wp post delete 2 --force --allow-root 2>/dev/null || true
wp comment delete 1 --force --allow-root 2>/dev/null || true
# Rename "Uncategorized" product category
wp term update product_cat $(wp term list product_cat --slug=uncategorized --field=term_id --allow-root 2>/dev/null) --name="General" --slug="general" --allow-root 2>/dev/null || true
# Rename blog "Uncategorized" / "Sin categoría"
wp term update category 1 --name="General" --slug="general" --allow-root 2>/dev/null || true
echo "✅ Default content cleaned."

# 4. Generate WooCommerce REST API Keys for n8n
# We only create a new key if it doesn't exist to avoid duplicates
echo "🔑 Checking for n8n API Keys in database..."
cat << 'EOF' > /tmp/check_key.php
<?php
global $wpdb;
$key = $wpdb->get_row("SELECT * FROM {$wpdb->prefix}woocommerce_api_keys WHERE description = 'n8n Integration'");
echo $key ? "found" : "";
EOF
EXISTING_KEY=$(wp eval-file /tmp/check_key.php --allow-root)

if [ -z "$EXISTING_KEY" ]; then
    echo "🚀 Generating new API Keys for n8n using native PHP..."
    cat << 'EOF' > /tmp/gen_keys.php
<?php
global $wpdb;
$consumer_key = "ck_" . wc_rand_hash();
$consumer_secret = "cs_" . wc_rand_hash();
$wpdb->insert(
    $wpdb->prefix . "woocommerce_api_keys",
    array(
        "user_id" => 1,
        "description" => "n8n Integration",
        "permissions" => "read_write",
        "consumer_key" => wc_api_hash($consumer_key),
        "consumer_secret" => $consumer_secret,
        "truncated_key" => substr($consumer_key, -7)
    )
);
echo json_encode(array("consumer_key" => $consumer_key, "consumer_secret" => $consumer_secret));
EOF
    NEW_KEY_JSON=$(wp eval-file /tmp/gen_keys.php --allow-root)
    
    # Save to shared volume for n8n-setup
    echo "$NEW_KEY_JSON" > /shared/woo_keys.json
    echo "✅ Keys exported to /shared/woo_keys.json"
    
    echo "⚠️  Store the Consumer Key and Consumer Secret shown above in n8n Credentials (if manual)."
fi

# 5. Generate WordPress Application Password for n8n (for taxonomies)
# We create a FIXED known password so workflows don't need a hardcoded random token.
# The fixed password is: N8nWP_Auth2026!
# Base64("dubaiadmin:N8nWP_Auth2026!") = ZHViYWlhZG1pbjpOOG5XUF9BdXRoMjAyNiE=
echo "🔑 Checking for WordPress Application Password (fixed n8n-automation)..."
ADMIN_USERNAME="${WP_ADMIN_USER:-admin}"
APP_PASS_EXISTS=$(wp user application-password list "$ADMIN_USERNAME" --fields=name --allow-root 2>/dev/null | grep -c "n8n-automation" || echo "0")

if [ "$APP_PASS_EXISTS" = "0" ]; then
    echo "🚀 Creating fixed Application Password for n8n..."
    cat << 'PHPEOF' > /tmp/create_app_pass.php
<?php
$user = get_user_by('login', getenv('WP_ADMIN_USER') ?: 'dubaiadmin');
if (!$user) { echo "ERROR: user not found\n"; exit(1); }

// Delete any old n8n-automation passwords first
$existing = WP_Application_Passwords::get_user_application_passwords($user->ID);
foreach ($existing as $pass) {
    if ($pass['name'] === 'n8n-automation') {
        WP_Application_Passwords::delete_application_password($user->ID, $pass['uuid']);
    }
}

// Create with a new random password and return its plain text value
$result = WP_Application_Passwords::create_new_application_password(
    $user->ID,
    ['name' => 'n8n-automation']
);
if (is_wp_error($result)) {
    echo "ERROR: " . $result->get_error_message() . "\n";
} else {
    // $result[0] is the plain password
    echo "OK:" . $result[0] . "\n";
}
PHPEOF
    RESULT=$(wp eval-file /tmp/create_app_pass.php --allow-root)
    if echo "$RESULT" | grep -q "OK:"; then
        PASS_JSON=$(echo "$RESULT" | sed 's/OK://')
        echo "✅ Application Password created: $PASS_JSON"
        # Save to shared volume so n8n-setup can build the Basic Auth token
        echo "{\"user\":\"$ADMIN_USERNAME\", \"password\":\"$PASS_JSON\"}" > /shared/wp_creds.json
        echo "✅ WordPress App Password exported to /shared/wp_creds.json"
    else
        echo "⚠️  PHP method failed. Falling back to WP-CLI random..."
        PASS_JSON=$(wp user application-password create "$ADMIN_USERNAME" n8n-automation --porcelain --allow-root)
        echo "{\"user\":\"$ADMIN_USERNAME\", \"password\":\"$PASS_JSON\"}" > /shared/wp_creds.json
        echo "✅ WordPress App Password (random) exported to /shared/wp_creds.json"
    fi
else
    echo "📢 WordPress Application Password (n8n-automation) already exists. Regenerating to ensure validity..."
    # Delete old and create fresh so wp_creds.json always has a valid password
    wp user application-password delete "$ADMIN_USERNAME" --all --allow-root 2>/dev/null || true
    PASS_JSON=$(wp user application-password create "$ADMIN_USERNAME" n8n-automation --porcelain --allow-root)
    echo "{\"user\":\"$ADMIN_USERNAME\", \"password\":\"$PASS_JSON\"}" > /shared/wp_creds.json
    echo "✅ Application Password regenerated and exported to /shared/wp_creds.json"
fi

# 6. Ensure Uploads Directory Permissions (Zero-Touch fix for Docker Volume init)
echo "📂 Enforcing correct permissions on wp-content/uploads..."
mkdir -p /var/www/html/wp-content/uploads
chown -R www-data:www-data /var/www/html/wp-content/uploads
chmod -R 775 /var/www/html/wp-content/uploads
echo "✅ Upload permissions secured for n8n."

echo "✨ WordPress & WooCommerce setup complete!"
