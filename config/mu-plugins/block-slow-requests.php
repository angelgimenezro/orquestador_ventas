<?php
/**
 * Plugin Name: Block Slow WooCommerce Remote Calls
 * Description: Prevents WooCommerce from making slow external HTTP requests during page load.
 * This is the main cause of 10-15s page load delays in Docker environments.
 * Version: 1.1
 */

if (!defined('ABSPATH'))
    exit;

/**
 * Short-circuit ANY remote HTTP request to known slow WooCommerce/WP external APIs.
 * This prevents the 10-15 second timeout that happens on every page load.
 * Note: This filter only blocks wp_remote_get/post calls, NOT native socket calls.
 * The docker-compose.yml extra_hosts blocks those at the OS level.
 */
add_filter('pre_http_request', function ($preempt, $args, $url) {
    $blocked_hosts = [
        'api.wordpress.org',
        'api.woocommerce.com',
        'analytics.woocommerce.com',
        'woocommerce.com',
        'wordpress.org',
        'stats.wp.com',
        'pixel.wp.com',
        'downloads.wordpress.org',
        'woo.com',
        'usage-tracker.woocommerce.com',
        'fonts.googleapis.com',
        'fonts.gstatic.com',
        'gravatar.com',
        's0.wordpress.com',
        's1.wordpress.com',
    ];

    $parsed = parse_url($url);
    $host = isset($parsed['host']) ? $parsed['host'] : '';

    foreach ($blocked_hosts as $blocked) {
        if ($host === $blocked || substr($host, -strlen('.' . $blocked)) === '.' . $blocked) {
            // Return "success" with empty body so WooCommerce doesn't retry
            return [
                'headers' => [],
                'body' => '[]',
                'response' => ['code' => 200, 'message' => 'OK (blocked by mu-plugin)'],
                'cookies' => [],
                'filename' => null,
            ];
        }
    }

    return $preempt;
}, 5, 3);

/**
 * Disable WooCommerce marketplace notices fetching — this runs on every admin page.
 */
add_filter('woocommerce_allow_marketplace_suggestions', '__return_false');

/**
 * Remove WooCommerce helper/updater hooks that phone home on every request.
 */
add_action('plugins_loaded', function () {
    // Remove WooCommerce's update check that blocks on every request in Docker
    remove_action('woocommerce_after_register_post_type', ['WC_Install', 'check_version'], 10);
    remove_action('init', ['WC_Install', 'check_version'], 10);
}, 0);

/**
 * Disable the Action Scheduler foreground runner.
 *
 * We replace the runner class with a null object that implements ALL required
 * methods but never actually executes jobs. Without this, Action Scheduler
 * runs all pending jobs on every page request, blocking PHP for 7-12 seconds.
 *
 * IMPORTANT: The class must implement init() and all other methods that
 * ActionScheduler_QueueRunner implements, otherwise WordPress throws a Fatal Error.
 */
if (!class_exists('AS_Null_Queue_Runner')) {
    class AS_Null_Queue_Runner
    {
        private static $_instance;

        public static function instance()
        {
            if (!self::$_instance) {
                self::$_instance = new self();
            }
            return self::$_instance;
        }

        // WordPress calls this via add_action('init', [$runner, 'init'])
        public function init()
        {
        }

        // Core runner methods - all no-ops
        public function run($context = '')
        {
            return 0;
        }
        public function has_maximum_concurrent_batches()
        {
            return true;
        }
        public function get_maximum_concurrent_batches()
        {
            return 0;
        }
        public function has_free_batch_slot()
        {
            return false;
        }
        public function get_context()
        {
            return 'web-request-blocked';
        }
        public function get_actions_count_after_claim($claim)
        {
            return 0;
        }
    }
}

// Inject the null runner before Action Scheduler initializes
add_filter('action_scheduler_queue_runner_class', function () {
    return 'AS_Null_Queue_Runner';
}, 999);

// Belt-and-suspenders: also block the run_queue action
add_filter('action_scheduler_run_queue', '__return_false', 999);

// Prevent WooCommerce from regenerating the product lookup table on boot.
add_filter('woocommerce_product_attributes_lookup_table_enabled', '__return_false');

// Disable WooCommerce telemetry/usage tracking that connects out.
add_filter('woocommerce_allow_tracking', '__return_false');

// Prevent WooCommerce helper (Woo.com subscription check) from running
add_filter('woocommerce_helper_suppress_admin_notices', '__return_true');
