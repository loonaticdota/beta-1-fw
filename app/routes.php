<?php
declare(strict_types=1);
/** @var \Core\App $app */
$app->addRoute('GET', '/', \App\Controllers\HomeController::class, 'index');
$app->addRoute('POST', '/api/v1/auth/login', \App\Controllers\AuthController::class, 'apiLogin');
$app->addRoute('GET', '/api/v1/users', \App\Controllers\UserController::class, 'apiGetUsers', true);
