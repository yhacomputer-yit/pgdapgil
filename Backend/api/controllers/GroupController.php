<?php
// PGDA Phil - Groups controller

declare(strict_types=1);

require_once __DIR__ . '/../lib/Response.php';

class GroupController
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
            'SELECT g.id, g.name, g.created_at,
                    COUNT(gm.student_id) AS member_count
             FROM groups g
             LEFT JOIN group_members gm ON gm.group_id = g.id
             GROUP BY g.id, g.name, g.created_at
             ORDER BY g.name ASC'
        );
        $rows = $stmt->fetchAll();
        Response::ok(['groups' => array_map(fn($r) => [
            'id' => (int)$r['id'],
            'name' => $r['name'],
            'member_count' => (int)$r['member_count'],
            'created_at' => $r['created_at'],
        ], $rows)]);
    }

    public function get(int $id): void
    {
        $this->auth->requireAdmin();
        $stmt = $this->pdo->prepare(
            'SELECT g.id, g.name, g.created_at
             FROM groups g WHERE g.id = ? LIMIT 1'
        );
        $stmt->execute([$id]);
        $row = $stmt->fetch();
        if ($row === false) {
            Response::notFound('Group not found.');
        }
        // members
        $mstmt = $this->pdo->prepare(
            'SELECT s.id, s.name, s.roll_no
             FROM group_members gm
             JOIN students s ON s.id = gm.student_id
             WHERE gm.group_id = ?
             ORDER BY s.roll_no ASC'
        );
        $mstmt->execute([$id]);
        $members = $mstmt->fetchAll();
        Response::ok(['group' => [
            'id' => (int)$row['id'],
            'name' => $row['name'],
            'created_at' => $row['created_at'],
            'members' => array_map(fn($m) => [
                'id' => (int)$m['id'],
                'name' => $m['name'],
                'roll_no' => $m['roll_no'],
            ], $members),
        ]]);
    }

    public function create(): void
    {
        $this->auth->requireAdmin();
        $data = parseBody();
        $name = trim($data['name'] ?? '');
        if ($name === '') {
            Response::error('group name required.', 422);
        }
        $stmt = $this->pdo->prepare('INSERT INTO groups (name) VALUES (?)');
        $stmt->execute([$name]);
        Response::ok(['id' => (int)$this->pdo->lastInsertId()], 201);
    }

    public function update(int $id): void
    {
        $this->auth->requireAdmin();
        $data = parseBody();
        $name = trim($data['name'] ?? '');
        if ($name === '') {
            Response::error('group name required.', 422);
        }
        $stmt = $this->pdo->prepare('UPDATE groups SET name=? WHERE id=?');
        $stmt->execute([$name, $id]);
        Response::ok(['updated' => $stmt->rowCount()]);
    }

    public function delete(int $id): void
    {
        $this->auth->requireAdmin();
        $stmt = $this->pdo->prepare('DELETE FROM groups WHERE id=?');
        $stmt->execute([$id]);
        Response::ok(['deleted' => $stmt->rowCount()]);
    }

    public function members(int $id): void
    {
        $this->auth->requireAdmin();
        $data = parseBody();
        $studentIds = $data['student_ids'] ?? [];
        if (!is_array($studentIds)) {
            Response::error('student_ids must be an array.', 422);
        }
        // replace membership
        $this->pdo->beginTransaction();
        try {
            $del = $this->pdo->prepare('DELETE FROM group_members WHERE group_id=?');
            $del->execute([$id]);
            $ins = $this->pdo->prepare('INSERT INTO group_members (group_id, student_id) VALUES (?, ?)');
            foreach ($studentIds as $sid) {
                $ins->execute([$id, (int)$sid]);
            }
            $this->pdo->commit();
        } catch (Throwable $e) {
            $this->pdo->rollBack();
            throw $e;
        }
        Response::ok(['members' => count($studentIds)]);
    }
}
