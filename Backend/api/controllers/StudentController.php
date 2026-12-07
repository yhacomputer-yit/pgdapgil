<?php
// PGDA Phil - Students controller

declare(strict_types=1);

require_once __DIR__ . '/../lib/Response.php';

class StudentController
{
    private PDO $pdo;
    private Auth $auth;
    private array $user;

    public function __construct(PDO $pdo, Auth $auth, array $user)
    {
        $this->pdo = $pdo;
        $this->auth = $auth;
        $this->user = $user;
    }

    public function list(): void
    {
        $this->auth->requireAdmin();
        $stmt = $this->pdo->query(
            'SELECT s.id, s.name, s.roll_no, s.balance, s.paid,
                    sr.response IS NOT NULL AS has_responded, sr.response
             FROM students s
             LEFT JOIN student_responses sr ON sr.student_id = s.id
             ORDER BY s.roll_no ASC'
        );
        $rows = $stmt->fetchAll();
        Response::ok(['students' => array_map(fn($r) => [
            'id' => (int)$r['id'],
            'name' => $r['name'],
            'roll_no' => $r['roll_no'],
            'balance' => (float)$r['balance'],
            'paid' => (float)$r['paid'],
            'has_responded' => (bool)($r['has_responded'] ?? false),
            'response' => $r['response'],
        ], $rows)]);
    }

    public function get(int $id): void
    {
        $this->auth->requireAdmin();
        $stmt = $this->pdo->prepare(
            'SELECT id, name, roll_no, balance, paid FROM students WHERE id = ? LIMIT 1'
        );
        $stmt->execute([$id]);
        $row = $stmt->fetch();
        if ($row === false) {
            Response::notFound('Student not found.');
        }
        Response::ok(['student' => [
            'id' => (int)$row['id'],
            'name' => $row['name'],
            'roll_no' => $row['roll_no'],
            'balance' => (float)$row['balance'],
            'paid' => (float)$row['paid'],
        ]]);
    }

    public function create(): void
    {
        $this->auth->requireAdmin();
        $data = parseBody();
        $name = trim($data['name'] ?? '');
        $rollNo = trim($data['roll_no'] ?? '');
        $balance = (float)($data['balance'] ?? 0);
        $paid = (float)($data['paid'] ?? 0);
        if ($name === '' || $rollNo === '') {
            Response::error('name and roll_no required.', 422);
        }
        $stmt = $this->pdo->prepare('INSERT INTO students (name, roll_no, balance, paid) VALUES (?, ?, ?, ?)');
        $stmt->execute([$name, $rollNo, $balance, $paid]);
        Response::ok(['id' => (int)$this->pdo->lastInsertId()], 201);
    }

    public function update(int $id): void
    {
        $this->auth->requireAdmin();
        $data = parseBody();
        $name = trim($data['name'] ?? '');
        $rollNo = trim($data['roll_no'] ?? '');
        $balance = (float)($data['balance'] ?? 0);
        $paid = (float)($data['paid'] ?? 0);
        $stmt = $this->pdo->prepare('UPDATE students SET name=?, roll_no=?, balance=?, paid=? WHERE id=?');
        $stmt->execute([$name, $rollNo, $balance, $paid, $id]);
        Response::ok(['updated' => $stmt->rowCount()]);
    }

    public function me(): void
    {
        $this->auth->requireAuth();
        if ($this->user['role'] !== 'student') {
            Response::forbidden('Student access required.');
        }
        $stmt = $this->pdo->prepare(
            'SELECT s.id, s.name, s.roll_no, s.balance, s.paid,
                    sr.response IS NOT NULL AS has_responded, sr.response
             FROM students s
             LEFT JOIN student_responses sr ON sr.student_id = s.id
             WHERE s.user_id = ? LIMIT 1'
        );
        $stmt->execute([$this->user['id']]);
        $row = $stmt->fetch();
        if ($row === false) {
            Response::notFound('Student profile not found.');
        }
        Response::ok(['student' => [
            'id' => (int)$row['id'],
            'name' => $row['name'],
            'roll_no' => $row['roll_no'],
            'balance' => (float)$row['balance'],
            'paid' => (float)$row['paid'],
            'has_responded' => (bool)($row['has_responded'] ?? false),
            'response' => $row['response'],
        ]]);
    }

    public function delete(int $id): void
    {
        $this->auth->requireAdmin();
        $stmt = $this->pdo->prepare('DELETE FROM students WHERE id=?');
        $stmt->execute([$id]);
        Response::ok(['deleted' => $stmt->rowCount()]);
    }
}