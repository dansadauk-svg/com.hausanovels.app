<?php
/**
 * Plugin Name: Hausa Novels Native API
 * Description: Secure PIN sessions and mobile catalogue endpoints for the Hausa Novels native Android app.
 * Version: 1.0.0
 * Requires at least: 6.4
 * Requires PHP: 8.0
 * Author: Hausa Novels
 */

if (! defined('ABSPATH')) {
    exit;
}

final class HausaNovels_Native_API
{
    private const NS = 'hausanovels-native/v1';
    private const TOKEN_PREFIX = '_hn_native_token_';
    private const TOKEN_TTL = 7776000; // 90 days.

    public static function boot(): void
    {
        add_action('rest_api_init', array(__CLASS__, 'routes'));
    }

    public static function routes(): void
    {
        register_rest_route(self::NS, '/health', array(
            'methods' => WP_REST_Server::READABLE,
            'callback' => static fn() => rest_ensure_response(array('ok' => true, 'version' => '1.0.0')),
            'permission_callback' => '__return_true',
        ));
        register_rest_route(self::NS, '/auth/login', array(
            'methods' => WP_REST_Server::CREATABLE,
            'callback' => array(__CLASS__, 'login'),
            'permission_callback' => '__return_true',
            'args' => array(
                'identifier' => array('required' => true, 'type' => 'string'),
                'credential' => array('required' => true, 'type' => 'string'),
            ),
        ));
        register_rest_route(self::NS, '/auth/me', array(
            'methods' => WP_REST_Server::READABLE,
            'callback' => array(__CLASS__, 'me'),
            'permission_callback' => array(__CLASS__, 'require_session'),
        ));
        register_rest_route(self::NS, '/auth/logout', array(
            'methods' => WP_REST_Server::DELETABLE,
            'callback' => array(__CLASS__, 'logout'),
            'permission_callback' => array(__CLASS__, 'require_session'),
        ));
        register_rest_route(self::NS, '/home', array(
            'methods' => WP_REST_Server::READABLE,
            'callback' => array(__CLASS__, 'home'),
            'permission_callback' => '__return_true',
        ));
    }

    public static function login(WP_REST_Request $request)
    {
        $identifier = sanitize_text_field((string) $request->get_param('identifier'));
        $credential = (string) $request->get_param('credential');
        $rate_key = self::rate_key($identifier);
        $attempts = (int) get_transient($rate_key);
        if ($attempts >= 5) {
            return new WP_Error('hn_native_locked', __('Too many attempts. Try again in 15 minutes.', 'hausanovels-native'), array('status' => 429));
        }
        if ('' === $identifier || '' === $credential) {
            return new WP_Error('hn_native_missing_login', __('Enter your username or email and login PIN.', 'hausanovels-native'), array('status' => 400));
        }

        $user = wp_authenticate($identifier, $credential);
        if (is_wp_error($user)) {
            set_transient($rate_key, $attempts + 1, 15 * MINUTE_IN_SECONDS);
            return new WP_Error('hn_native_invalid_login', __('The username/email or login PIN is incorrect.', 'hausanovels-native'), array('status' => 401));
        }

        delete_transient($rate_key);
        $token_id = strtolower(wp_generate_password(20, false, false));
        $secret = bin2hex(random_bytes(32));
        $now = time();
        update_user_meta($user->ID, self::TOKEN_PREFIX . $token_id, array(
            'hash' => hash('sha256', $secret),
            'created_at' => $now,
            'expires_at' => $now + self::TOKEN_TTL,
            'last_used_at' => $now,
            'device' => sanitize_text_field((string) $request->get_header('X-HN-Device')),
        ));
        self::trim_sessions((int) $user->ID);

        return rest_ensure_response(array(
            'token' => $user->ID . '.' . $token_id . '.' . $secret,
            'expires_at' => $now + self::TOKEN_TTL,
            'user' => self::user_payload($user),
        ));
    }

    public static function require_session(WP_REST_Request $request)
    {
        $session = self::resolve_session($request);
        if (is_wp_error($session)) {
            return $session;
        }
        wp_set_current_user((int) $session['user']->ID);
        $request->set_param('_hn_native_token_key', $session['meta_key']);
        return true;
    }

    public static function me(): WP_REST_Response
    {
        return rest_ensure_response(array('user' => self::user_payload(wp_get_current_user())));
    }

    public static function logout(WP_REST_Request $request): WP_REST_Response
    {
        $key = (string) $request->get_param('_hn_native_token_key');
        if ('' !== $key) {
            delete_user_meta(get_current_user_id(), $key);
        }
        return rest_ensure_response(array('logged_out' => true));
    }

    public static function home(WP_REST_Request $request): WP_REST_Response
    {
        $session = self::resolve_session($request, false);
        $user_id = 0;
        if (! is_wp_error($session) && is_array($session)) {
            $user_id = (int) $session['user']->ID;
        }

        $books = get_posts(array(
            'post_type' => 'hn_book', 'post_status' => 'publish', 'posts_per_page' => 12,
            'orderby' => 'date', 'order' => 'DESC',
        ));
        $audio = get_posts(array(
            'post_type' => 'hn_audiobook', 'post_status' => 'publish', 'posts_per_page' => 12,
            'orderby' => 'date', 'order' => 'DESC',
        ));

        $continue = null;
        if ($user_id > 0) {
            $progress = get_user_meta($user_id, '_hn_audio_listening_progress', true);
            if (is_array($progress) && ! empty($progress['episode_id'])) {
                $episode_id = absint($progress['episode_id']);
                $book_id = absint(get_post_meta($episode_id, '_hn_audio_book_id', true));
                if ($book_id > 0 && 'publish' === get_post_status($episode_id)) {
                    $continue = array(
                        'book_id' => $book_id,
                        'episode_id' => $episode_id,
                        'book_title' => get_the_title($book_id),
                        'episode_title' => get_the_title($episode_id),
                        'position' => max(0, (int) ($progress['position'] ?? 0)),
                        'duration' => max(0, (int) ($progress['duration'] ?? 0)),
                        'cover' => self::cover($book_id),
                    );
                }
            }
        }

        return rest_ensure_response(array(
            'authenticated' => $user_id > 0,
            'continue_listening' => $continue,
            'books' => array_map(array(__CLASS__, 'book_payload'), $books),
            'audiobooks' => array_map(array(__CLASS__, 'audio_payload'), $audio),
        ));
    }

    private static function book_payload(WP_Post $post): array
    {
        $terms = wp_get_post_terms($post->ID, 'hn_genre', array('fields' => 'names'));
        return array(
            'id' => $post->ID,
            'title' => get_the_title($post),
            'author' => get_the_author_meta('display_name', (int) $post->post_author),
            'cover' => self::cover($post->ID),
            'excerpt' => wp_strip_all_tags(get_the_excerpt($post)),
            'genres' => is_wp_error($terms) ? array() : array_values($terms),
            'coin_price' => max(0, (int) get_post_meta($post->ID, '_hn_coin_price', true)),
            'url' => get_permalink($post),
        );
    }

    private static function audio_payload(WP_Post $post): array
    {
        $episodes = get_posts(array(
            'post_type' => 'hn_audio_episode', 'post_status' => 'publish', 'posts_per_page' => -1,
            'fields' => 'ids', 'meta_key' => '_hn_audio_episode_number', 'orderby' => 'meta_value_num', 'order' => 'ASC',
            'meta_query' => array(array('key' => '_hn_audio_book_id', 'value' => $post->ID, 'compare' => '=', 'type' => 'NUMERIC')),
        ));
        return array(
            'id' => $post->ID,
            'title' => get_the_title($post),
            'narrator' => (string) get_post_meta($post->ID, '_hn_audio_narrator', true),
            'cover' => self::cover($post->ID),
            'episode_count' => count($episodes),
            'url' => get_permalink($post),
        );
    }

    private static function user_payload(WP_User $user): array
    {
        $roles = array_values((array) $user->roles);
        $expiry = (int) get_user_meta($user->ID, '_hn_audio_subscription_expires_at', true);
        return array(
            'id' => $user->ID,
            'username' => $user->user_login,
            'display_name' => $user->display_name,
            'email' => $user->user_email,
            'avatar' => get_avatar_url($user->ID, array('size' => 192)),
            'roles' => $roles,
            'is_publisher' => in_array('hn_publisher', $roles, true) || in_array('author', $roles, true),
            'is_admin' => user_can($user, 'manage_options'),
            'wallet_balance' => function_exists('hn_wallet_get_balance') ? (int) hn_wallet_get_balance($user->ID) : 0,
            'audio_subscription_expires_at' => $expiry,
            'audio_subscription_active' => $expiry > time(),
        );
    }

    private static function resolve_session(WP_REST_Request $request, bool $required = true)
    {
        $header = (string) $request->get_header('Authorization');
        if (! preg_match('/^Bearer\s+([0-9]+)\.([a-z0-9]+)\.([a-f0-9]{64})$/i', $header, $matches)) {
            return $required ? new WP_Error('hn_native_auth_required', __('Sign in is required.', 'hausanovels-native'), array('status' => 401)) : null;
        }
        $user_id = absint($matches[1]);
        $meta_key = self::TOKEN_PREFIX . sanitize_key($matches[2]);
        $secret = strtolower($matches[3]);
        $record = get_user_meta($user_id, $meta_key, true);
        $user = get_user_by('id', $user_id);
        if (! $user instanceof WP_User || ! is_array($record) || empty($record['hash']) || empty($record['expires_at']) || (int) $record['expires_at'] < time() || ! hash_equals((string) $record['hash'], hash('sha256', $secret))) {
            if ($user_id > 0) {
                delete_user_meta($user_id, $meta_key);
            }
            return new WP_Error('hn_native_session_expired', __('Your session has expired. Sign in again.', 'hausanovels-native'), array('status' => 401));
        }
        if ((int) ($record['last_used_at'] ?? 0) < time() - DAY_IN_SECONDS) {
            $record['last_used_at'] = time();
            update_user_meta($user_id, $meta_key, $record);
        }
        return array('user' => $user, 'meta_key' => $meta_key);
    }

    private static function trim_sessions(int $user_id): void
    {
        $all = get_user_meta($user_id);
        $sessions = array();
        foreach ($all as $key => $values) {
            if (str_starts_with((string) $key, self::TOKEN_PREFIX)) {
                $record = maybe_unserialize($values[0] ?? null);
                $sessions[$key] = is_array($record) ? (int) ($record['created_at'] ?? 0) : 0;
            }
        }
        asort($sessions);
        while (count($sessions) > 5) {
            $key = array_key_first($sessions);
            delete_user_meta($user_id, (string) $key);
            unset($sessions[$key]);
        }
    }

    private static function rate_key(string $identifier): string
    {
        $ip = sanitize_text_field((string) ($_SERVER['REMOTE_ADDR'] ?? 'unknown'));
        return 'hn_native_login_' . md5(strtolower($identifier) . '|' . $ip);
    }

    private static function cover(int $post_id): string
    {
        $url = get_the_post_thumbnail_url($post_id, 'large');
        return $url ? esc_url_raw($url) : '';
    }
}

HausaNovels_Native_API::boot();

