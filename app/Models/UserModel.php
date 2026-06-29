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
