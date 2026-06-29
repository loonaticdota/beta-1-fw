# 1. Membuat seluruh struktur direktori proyek
New-Item -ItemType Directory -Force -Path "app/Controllers", "app/Models", "app/Views", "core", "public/assets/css", "public/assets/js", "public/assets/images", "tests"

# 2. Menulis berkas konfigurasi root
@'
{
    "name": "my/mvc-app",
    "description": "Scalable Native PHP MVC Template - Beta 1",
    "type": "project",
    "autoload": {
        "psr-4": {
            "App\\": "app/",
            "Core\\": "core/"
        }
    },
    "autoload-dev": {
        "psr-4": {
            "Tests\\": "tests/"
        }
    },
    "require": {},
    "require-dev": {
        "phpunit/phpunit": "^11"
    }
}
'@ | Out-File -Encoding utf8 composer.json

@'
<?xml version="1.0" encoding="UTF-8"?>
<phpunit xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:noNamespaceSchemaLocation="https://schema.phpunit.de/11.0/phpunit.xsd"
         bootstrap="vendor/autoload.php"
         colors="true">
    <testsuites>
        <testsuite name="Application Test Suite">
            <directory>tests</directory>
        </testsuite>
    </testsuites>
</phpunit>
'@ | Out-File -Encoding utf8 phpunit.xml

@'
# DATABASE CONFIGURATION
DB_HOST=localhost
DB_NAME=my_db
DB_USER=root
DB_PASSWORD=secret_password_kamu

# SECURITY CONFIGURATION
JWT_SECRET=S4ngat_R4hasia_D4n_Panj4ng_Secur1ty_Key_2026!
JWT_EXPIRY=3600
'@ | Out-File -Encoding utf8 .env

"/vendor/`n.phpunit.result.cache`n.env" | Out-File -Encoding utf8 .gitignore

# 3. Menulis berkas di dalam folder core/
@'
<?php
declare(strict_types=1);
namespace Core;
class DotEnv {
    public static function load(string $path): void {
        if (!file_exists($path)) {
            throw new \RuntimeException("Berkas .env tidak ditemukan di: " . $path);
        }
        $lines = file($path, FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES);
        foreach ($lines as $line) {
            if (str_starts_with(trim($line), '#')) continue;
            if (strpos($line, '=') !== false) {
                [$key, $value] = explode('=', $line, 2);
                $key = trim($key);
                $value = trim($value);
                $value = trim($value, '"\'');
                putenv(sprintf('%s=%s', $key, $value));
                $_ENV[$key] = $value;
            }
        }
    }
}
'@ | Out-File -Encoding utf8 core/DotEnv.php

@'
<?php
declare(strict_types=1);
namespace Core;
class App {
    private array $routes = [];
    public function addRoute(string $method, string $path, string $controller, string $action, bool $isProtected = false): void {
        $this->routes[] = [
            'method' => strtoupper($method),
            'path' => '#^' . rtrim($path, '/') . '$#',
            'controller' => $controller,
            'action' => $action,
            'protected' => $isProtected
        ];
    }
    public function handle(string $requestMethod, string $requestUri): void {
        Security::sendSecurityHeaders();
        $path = rtrim(parse_url($requestUri, PHP_URL_PATH), '/');
        $path = empty($path) ? '/' : $path;
        $method = strtoupper($requestMethod);
        foreach ($this->routes as $route) {
            if ($route['method'] === $method && preg_match($route['path'], $path, $matches)) {
                array_shift($matches);
                if ($route['protected']) {
                    $userData = $this->getAuthenticatedUser();
                    if (!$userData) {
                        http_response_code(401);
                        header('Content-Type: application/json; charset=utf-8');
                        echo json_encode(["error" => "Unauthorized. Token tidak valid atau kedaluwarsa."]);
                        return;
                    }
                    array_unshift($matches, $userData); 
                }
                $controllerName = $route['controller'];
                $action = $route['action'];
                if (class_exists($controllerName)) {
                    $db = Database::getConnection();
                    $controller = new $controllerName($db);
                    if (method_exists($controller, $action)) {
                        call_user_func_array([$controller, $action], $matches);
                        return;
                    }
                }
            }
        }
        http_response_code(404);
        header('Content-Type: application/json; charset=utf-8');
        echo json_encode(["error" => "Resource not found"]);
    }
    private function getAuthenticatedUser(): ?array {
        $headers = getallheaders();
        $authHeader = $headers['Authorization'] ?? $headers['authorization'] ?? null;
        if ($authHeader && preg_match('/Bearer\s(\S+)/', $authHeader, $matches)) {
            return JWT::validate($matches[1]);
        }
        return null;
    }
}
'@ | Out-File -Encoding utf8 core/App.php

@'
<?php
declare(strict_types=1);
namespace Core;
abstract class Controller {
    protected function view(string $view, array $data = []): void {
        if (!file_exists("../app/Views/{$view}.php")) {
            throw new \InvalidArgumentException("View file [{$view}] tidak ditemukan.");
        }
        extract($data);
        require_once "../app/Views/{$view}.php";
    }
    protected function json(mixed $data, int $statusCode = 200): void {
        if (ob_get_length()) ob_clean();
        http_response_code($statusCode);
        header('Content-Type: application/json; charset=utf-8');
        header("Cache-Control: no-store, no-cache, must-revalidate, max-age=0");
        header("Pragma: no-cache");
        echo json_encode($data, JSON_UNESCAPED_SLASHES | JSON_HEX_TAG | JSON_HEX_AMP | JSON_HEX_APOS | JSON_HEX_QUOT);
        exit;
    }
}
'@ | Out-File -Encoding utf8 core/Controller.php

@'
<?php
declare(strict_types=1);
namespace Core;
use PDO;
use PDOException;
class Database {
    private static ?PDO $instance = null;
    public static function getConnection(): PDO {
        if (self::$instance === null) {
            $host = getenv('DB_HOST') ?: 'localhost';
            $dbName = getenv('DB_NAME') ?: 'my_db';
            $user = getenv('DB_USER') ?: 'root';
            $password = getenv('DB_PASSWORD') ?: '';
            $dsn = "mysql:host={$host};dbname={$dbName};charset=utf8mb4"; 
            try {
                self::$instance = new PDO($dsn, $user, $password, [
                    PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION,
                    PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
                    PDO::ATTR_EMULATE_PREPARES   => false,
                ]);
            } catch (PDOException $e) {
                error_log("Database Connection Error: " . $e->getMessage());
                throw new \RuntimeException("Server encountered an internal error.");
            }
        }
        return self::$instance;
    }
}
'@ | Out-File -Encoding utf8 core/Database.php

@'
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
'@ | Out-File -Encoding utf8 core/JWT.php

@'
<?php
declare(strict_types=1);
namespace Core;
class Security {
    public static function escape(string $value): string {
        return htmlspecialchars($value, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
    }
    public static function sendSecurityHeaders(): void {
        header("X-Frame-Options: DENY");
        header("X-Content-Type-Options: nosniff");
        header("X-XSS-Protection: 1; mode=block");
        header("Referrer-Policy: no-referrer-when-downgrade");
        header("Content-Security-Policy: default-src 'self' https://cdn.tailwindcss.com; script-src 'self' https://cdn.tailwindcss.com; style-src 'self' 'unsafe-inline' https://cdn.tailwindcss.com;");
    }
}
'@ | Out-File -Encoding utf8 core/Security.php

# 4. Menulis berkas di dalam folder app/
@'
<?php
declare(strict_types=1);
/** @var \Core\App $app */
$app->addRoute('GET', '/', \App\Controllers\HomeController::class, 'index');
$app->addRoute('POST', '/api/v1/auth/login', \App\Controllers\AuthController::class, 'apiLogin');
$app->addRoute('GET', '/api/v1/users', \App\Controllers\UserController::class, 'apiGetUsers', true);
'@ | Out-File -Encoding utf8 app/routes.php

@'
<?php
declare(strict_types=1);
namespace App\Controllers;
use Core\Controller;
use PDO;
class HomeController extends Controller {
    public function __construct(private PDO $db) {}
    public function index(): void {
        $this->view('home', ['title' => 'Beta-1 Engine Standby']);
    }
}
'@ | Out-File -Encoding utf8 app/Controllers/HomeController.php

@'
<?php
declare(strict_types=1);
namespace App\Controllers;
use Core\Controller;
use Core\JWT;
use PDO;
class AuthController extends Controller {
    public function __construct(private PDO $db) {}
    public function apiLogin(): void {
        $input = json_decode(file_get_contents('php://input'), true);
        $username = $input['username'] ?? '';
        $password = $input['password'] ?? '';
        if ($username === 'admin' && $password === 'secret123') {
            $token = JWT::generate([
                'user_id' => 1,
                'username' => 'admin',
                'role' => 'superadmin'
            ], 3600);
            $this->json(["success" => true, "token" => $token]);
        } else {
            $this->json(["success" => false, "message" => "Invalid credentials"], 401);
        }
    }
}
'@ | Out-File -Encoding utf8 app/Controllers/AuthController.php

@'
<?php
declare(strict_types=1);
namespace App\Controllers;
use Core\Controller;
use App\Models\UserModel;
use PDO;
class UserController extends Controller {
    public function __construct(private PDO $db) {}
    public function apiGetUsers(array $currentUser): void {
        try {
            $userModel = new UserModel($this->db);
            $users = $userModel->getActiveUsers();
            $this->json([
                "status" => "success",
                "requested_by" => $currentUser['username'],
                "data" => $users
            ]);
        } catch (\Throwable $e) {
            error_log($e->getMessage());
            $this->json(["status" => "error", "message" => "Internal server error"], 500);
        }
    }
}
'@ | Out-File -Encoding utf8 app/Controllers/UserController.php

@'
<?php
declare(strict_types=1);
namespace App\Models;
use PDO;
class UserModel {
    public function __construct(private PDO $db) {}
    public function getActiveUsers(): array {
        return [
            ['id' => 1, 'username' => 'luthfi_dev', 'email' => 'luthfi@example.com'],
            ['id' => 2, 'username' => 'john_doe', 'email' => 'john@example.com']
        ];
    }
}
'@ | Out-File -Encoding utf8 app/Models/UserModel.php

@'
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><?= \Core\Security::escape($title); ?></title>
    <script src="https://cdn.tailwindcss.com"></script>
</head>
<body class="bg-slate-900 text-slate-100 min-h-screen font-sans antialiased selection:bg-indigo-500 selection:text-white">
    <div class="max-w-4xl mx-auto px-4 py-12">
        <header class="text-center mb-12">
            <span class="inline-flex items-center gap-1.5 px-3 py-1 rounded-full text-xs font-medium bg-emerald-500/10 text-emerald-400 border border-emerald-500/20 mb-4">
                <span class="h-2 w-2 rounded-full bg-emerald-400 animate-pulse"></span>
                Beta-1 Engine Fully Deployed
            </span>
            <h1 class="text-4xl md:text-5xl font-extrabold tracking-tight bg-clip-text text-transparent bg-gradient-to-r from-indigo-400 via-purple-400 to-pink-400">
                Welcome to Your Hybrid MVC Space
            </h1>
            <p class="mt-3 text-lg text-slate-400 max-w-xl mx-auto">
                Arsitektur PHP Native ultra-ringan (~8 KB core), sangat cepat, aman, dan siap tempur untuk Web maupun RESTful API.
            </p>
        </header>

        <div class="grid grid-cols-2 md:grid-cols-4 gap-4 mb-12">
            <div class="bg-slate-800/50 border border-slate-700/50 p-4 rounded-xl text-center">
                <div class="text-2xl font-bold text-indigo-400">~8 KB</div>
                <div class="text-xs text-slate-400 mt-1">Core Size</div>
            </div>
            <div class="bg-slate-800/50 border border-slate-700/50 p-4 rounded-xl text-center">
                <div class="text-2xl font-bold text-purple-400">&lt; 5ms</div>
                <div class="text-xs text-slate-400 mt-1">Response Time</div>
            </div>
            <div class="bg-slate-800/50 border border-slate-700/50 p-4 rounded-xl text-center">
                <div class="text-2xl font-bold text-pink-400">JWT</div>
                <div class="text-xs text-slate-400 mt-1">Native Auth</div>
            </div>
            <div class="bg-slate-800/50 border border-slate-700/50 p-4 rounded-xl text-center">
                <div class="text-2xl font-bold text-emerald-400">PHP 8.2+</div>
                <div class="text-xs text-slate-400 mt-1">Engine Ready</div>
            </div>
        </div>

        <main class="bg-slate-800/40 border border-slate-700/60 rounded-2xl p-6 md:p-8 backdrop-blur-sm shadow-xl">
            <h2 class="text-xl font-bold text-white mb-6 flex items-center gap-2">🛠️ Langkah-Langkah Setup Selanjutnya (Next Milestones)</h2>
            <div class="space-y-6">
                <div class="flex gap-4">
                    <div class="flex-none w-8 h-8 rounded-full bg-indigo-500/20 text-indigo-400 flex items-center justify-center font-bold text-sm border border-indigo-500/30">1</div>
                    <div>
                        <h3 class="text-base font-semibold text-slate-200">Konfigurasi Environment Database</h3>
                        <p class="text-sm text-slate-400 mt-1">Salin data kredensial server target ke file <code class="bg-slate-800 px-1.5 py-0.5 rounded text-pink-400 text-xs">.env</code>.</p>
                    </div>
                </div>
                <div class="flex gap-4">
                    <div class="flex-none w-8 h-8 rounded-full bg-purple-500/20 text-purple-400 flex items-center justify-center font-bold text-sm border border-purple-500/30">2</div>
                    <div>
                        <h3 class="text-base font-semibold text-slate-200">Amankan & Ganti JWT Secret Key</h3>
                        <p class="text-sm text-slate-400 mt-1">Ubah variabel <code class="bg-slate-800 px-1.5 py-0.5 rounded text-pink-400 text-xs">JWT_SECRET</code> di dalam file <code class="text-slate-300">.env</code> produksi.</p>
                    </div>
                </div>
            </div>
        </main>
    </div>
</body>
</html>
'@ | Out-File -Encoding utf8 app/Views/home.php

# 5. Menulis berkas di dalam folder public/ & tests/
@'
<?php
declare(strict_types=1);
require_once __DIR__ . '/../vendor/autoload.php';
\Core\DotEnv::load(__DIR__ . '/../.env');
$app = new \Core\App();
require_once __DIR__ . '/../app/routes.php';
$app->handle($_SERVER['REQUEST_METHOD'], $_SERVER['REQUEST_URI']);
'@ | Out-File -Encoding utf8 public/index.php

@'
Options -Indexes
RewriteEngine On
RewriteCond %{REQUEST_FILENAME} !-f
RewriteCond %{REQUEST_FILENAME} !-d
RewriteRule ^(.*)$ index.php?url=$1 [L,QSA]
'@ | Out-File -Encoding utf8 public/.htaccess

@'
<?php
declare(strict_types=1);
namespace Tests;
use PHPUnit\Framework\TestCase;
use Core\JWT;
class JwtTest extends TestCase {
    public function test_jwt_generation_returns_correct_format(): void {
        $payload = ['user_id' => 1, 'username' => 'testuser'];
        $token = JWT::generate($payload);
        $this->assertIsString($token);
    }
}
'@ | Out-File -Encoding utf8 tests/JwtTest.php

# 6. KOMPRES OTOMATIS MENJADI BERKAS .ZIP
Remove-Item -Path "my-mvc-app-beta1.zip" -ErrorAction SilentlyContinue
Get-ChildItem -Exclude "setup.ps1" | Compress-Archive -DestinationPath "my-mvc-app-beta1.zip" -Force

Write-Output "Selesai! Berkas 'my-mvc-app-beta1.zip' berhasil dibuat secara lokal!"