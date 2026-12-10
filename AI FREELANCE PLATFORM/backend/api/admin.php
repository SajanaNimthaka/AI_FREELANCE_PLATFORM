<?php
require __DIR__ . '/../db.php';
require __DIR__ . '/../auth.php';

run(function () {
    require_role(['admin']);
    $method = $_SERVER['REQUEST_METHOD'] ?? 'GET';

    if ($method === 'GET') {
        $admins = db_all("SELECT admin_id, full_name, email, role, status, created_at FROM Admin ORDER BY admin_id");
        $clients = db_all("SELECT client_id, organization_name, contact_name, email, industry, company_size, status
                           FROM Client ORDER BY organization_name");
        $freelancers = db_all("SELECT freelancer_id, full_name, email, hourly_rate, location, availability, status
                               FROM Freelancer ORDER BY full_name");
        $payments = db_all("SELECT py.payment_id, py.assignment_id, py.amount, py.payment_date, py.payment_method,
                                   py.status, py.transaction_ref, pr.title AS project_title,
                                   c.organization_name AS client_name, f.full_name AS freelancer_name
                            FROM Payment py
                            JOIN Assignment a ON py.assignment_id = a.assignment_id
                            JOIN Project pr ON a.project_id = pr.project_id
                            JOIN Client c ON pr.client_id = c.client_id
                            JOIN Freelancer f ON a.freelancer_id = f.freelancer_id
                            ORDER BY py.payment_date DESC, py.payment_id DESC");
        $activeAssignments = db_all("SELECT a.assignment_id, pr.title, c.organization_name AS client_name,
                                            f.full_name AS freelancer_name, a.agreed_amount,
                                            COALESCE((SELECT SUM(amount) FROM Payment p
                                                      WHERE p.assignment_id = a.assignment_id AND p.status = 'Completed'), 0) AS paid_amount
                                     FROM Assignment a
                                     JOIN Project pr ON a.project_id = pr.project_id
                                     JOIN Client c ON pr.client_id = c.client_id
                                     JOIN Freelancer f ON a.freelancer_id = f.freelancer_id
                                     WHERE a.status = 'Active'
                                     ORDER BY a.assignment_id");

        return [
            'admins'             => $admins,
            'clients'            => $clients,
            'freelancers'        => $freelancers,
            'payments'           => $payments,
            'active_assignments' => $activeAssignments,
        ];
    }

    if ($method === 'POST') {
        $body = read_json();
        $action = (string) ($body['action'] ?? '');

        if ($action === 'set_client_status') {
            $id = (int) ($body['client_id'] ?? 0);
            $status = (string) ($body['status'] ?? '');
            if (!in_array($status, ['Active', 'Suspended', 'Pending'], true)) {
                json_out(['error' => 'Invalid client status.'], 400);
            }
            db_exec("UPDATE Client SET status = ?, updated_at = ? WHERE client_id = ?", [$status, date('Y-m-d H:i:s'), $id]);
            return ['ok' => true];
        }

        if ($action === 'set_freelancer_status') {
            $id = (int) ($body['freelancer_id'] ?? 0);
            $status = (string) ($body['status'] ?? '');
            if (!in_array($status, ['Active', 'Suspended', 'Pending'], true)) {
                json_out(['error' => 'Invalid freelancer status.'], 400);
            }
            db_exec("UPDATE Freelancer SET status = ?, updated_at = ? WHERE freelancer_id = ?", [$status, date('Y-m-d H:i:s'), $id]);
            return ['ok' => true];
        }

        if ($action === 'complete_payment') {
            $paymentId = (int) ($body['payment_id'] ?? 0);
            $pay = db_one("SELECT payment_id, assignment_id, status FROM Payment WHERE payment_id = ?", [$paymentId]);
            if (!$pay) json_out(['error' => 'Payment not found.'], 404);
            if ($pay['status'] === 'Completed') return ['ok' => true];

            db_exec("UPDATE Payment SET status = 'Completed' WHERE payment_id = ?", [$paymentId]);

            $assign = db_one("SELECT assignment_id, project_id, agreed_amount FROM Assignment WHERE assignment_id = ?", [$pay['assignment_id']]);
            if ($assign) {
                $paidTotal = (float) db_value(
                    "SELECT COALESCE(SUM(amount), 0) FROM Payment WHERE assignment_id = ? AND status = 'Completed'",
                    [$assign['assignment_id']]
                );
                if ($paidTotal >= (float) $assign['agreed_amount']) {
                    db_exec("UPDATE Assignment SET status = 'Completed', actual_end_date = ? WHERE assignment_id = ?", [date('Y-m-d'), $assign['assignment_id']]);
                    db_exec("UPDATE Project SET status = 'Completed', updated_at = ? WHERE project_id = ?", [date('Y-m-d H:i:s'), $assign['project_id']]);
                }
            }
            return ['ok' => true];
        }

        if ($action === 'record_payment') {
            $assignId = (int) ($body['assignment_id'] ?? 0);
            $amount = (float) ($body['amount'] ?? 0);
            $method = (string) ($body['payment_method'] ?? 'Bank Transfer');
            $ref = trim((string) ($body['transaction_ref'] ?? ''));

            if ($amount <= 0) {
                json_out(['error' => 'Payment amount must be positive.'], 400);
            }
            if (!in_array($method, ['Bank Transfer', 'PayPal', 'Credit Card', 'Stripe', 'Other'], true)) {
                $method = 'Bank Transfer';
            }
            $assign = db_one("SELECT assignment_id FROM Assignment WHERE assignment_id = ?", [$assignId]);
            if (!$assign) json_out(['error' => 'Assignment not found.'], 404);

            $pid = db_insert(
                "INSERT INTO Payment (assignment_id, amount, payment_date, payment_method, status, transaction_ref)
                 VALUES (?, ?, ?, ?, 'Completed', ?)",
                [$assignId, $amount, date('Y-m-d H:i:s'), $method, $ref !== '' ? $ref : null]
            );
            json_out(['payment_id' => $pid, 'message' => 'Payment recorded.'], 201);
        }

        json_out(['error' => 'Unsupported admin action.'], 400);
    }

    json_out(['error' => 'Method not allowed'], 405);
});
