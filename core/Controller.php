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
