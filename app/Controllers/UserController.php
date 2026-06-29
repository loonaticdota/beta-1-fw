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
