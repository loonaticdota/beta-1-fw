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
