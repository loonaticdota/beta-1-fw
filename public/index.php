<?php
declare(strict_types=1);
require_once __DIR__ . '/../vendor/autoload.php';
\Core\DotEnv::load(__DIR__ . '/../.env');
$app = new \Core\App();
require_once __DIR__ . '/../app/routes.php';
$app->handle($_SERVER['REQUEST_METHOD'], $_SERVER['REQUEST_URI']);
