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
