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
