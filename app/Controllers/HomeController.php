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
