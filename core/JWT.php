<?php
declare(strict_types=1);
namespace Core;
class JWT {
    private static function getSecretKey(): string {
        return getenv('JWT_SECRET') ?: "Fallback_Default_Secret_Key_Jangan_Gunakan_Ini_Di_Produksi_123!";
    }
    public static function generate(array $payload, int $expiry = null): string {
        $expiry = $expiry ?? (int)(getenv('JWT_EXPIRY') ?: 3600);
        $header = json_encode(['alg' => 'HS256', 'typ' => 'JWT']);
        $payload['iat'] = time();
        $payload['exp'] = time() + $expiry;
        $payload = json_encode($payload);
        $base64UrlHeader = self::base64UrlEncode($header);
        $base64UrlPayload = self::base64UrlEncode($payload);
        $signature = hash_hmac('sha256', $base64UrlHeader . "." . $base64UrlPayload, self::getSecretKey(), true);
        $base64UrlSignature = self::base64UrlEncode($signature);
        return $base64UrlHeader . "." . $base64UrlPayload . "." . $base64UrlSignature;
    }
    public static function validate(string $token): ?array {
        $parts = explode('.', $token);
        if (count($parts) !== 3) return null;
        [$base64UrlHeader, $base64UrlPayload, $base64UrlSignature] = $parts;
        $signature = hash_hmac('sha256', $base64UrlHeader . "." . $base64UrlPayload, self::getSecretKey(), true);
        $validSignature = self::base64UrlEncode($signature);
        if (!hash_equals($validSignature, $base64UrlSignature)) return null;
        $payload = json_decode(self::base64UrlDecode($base64UrlPayload), true);
        if (isset($payload['exp']) && $payload['exp'] < time()) return null;
        return $payload;
    }
    private static function base64UrlEncode(string $data): string {
        return rtrim(str_tr(base64_encode($data), '+/', '-_'), '=');
    }
    private static function base64UrlDecode(string $data): string {
        return base64_decode(str_tr($data, '-_', '+/'));
    }
}
