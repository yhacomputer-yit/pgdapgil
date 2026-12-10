<?php

namespace Database\Seeders;

use App\Models\Expense;
use App\Models\Group;
use App\Models\Income;
use App\Models\Message;
use App\Models\MonthlyStatement;
use App\Models\Student;
use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        DB::transaction(function () {
            $admin = User::updateOrCreate(
                ['username' => 'admin'],
                ['password_hash' => '123456', 'role' => 'admin', 'roll_no' => null]
            );

            $studentsData = [
                ['Aye Chan', 'STU-001', 2450.00, 1800.00],
                ['Thiri Win', 'STU-002', 1950.00, 2300.00],
                ['Mg Mg', 'STU-003', 1200.00, 1500.00],
                ['Su Su', 'STU-004', 850.00, 2100.00],
                ['Htet Aung', 'STU-005', 3000.00, 900.00],
            ];

            $students = [];
            foreach ($studentsData as [$name, $rollNo, $balance, $paid]) {
                $user = User::updateOrCreate(
                    ['username' => $rollNo],
                    ['password_hash' => '123456', 'role' => 'student', 'roll_no' => $rollNo]
                );

                $students[$rollNo] = Student::updateOrCreate(
                    ['roll_no' => $rollNo],
                    ['user_id' => $user->id, 'name' => $name, 'balance' => $balance, 'paid' => $paid]
                );
            }

            $incomes = [
                [$students['STU-001']->id, '2026-12-02', 250000.00, 'Monthly contribution'],
                [$students['STU-001']->id, '2026-12-05', 50000.00, 'Class activity contribution'],
                [$students['STU-002']->id, '2026-12-03', 250000.00, 'Monthly contribution'],
                [$students['STU-003']->id, '2026-11-28', 150000.00, 'Class event contribution'],
            ];

            foreach ($incomes as [$studentId, $date, $amount, $description]) {
                Income::firstOrCreate(
                    ['student_id' => $studentId, 'date' => $date, 'amount' => $amount, 'description' => $description]
                );
            }

            foreach ([
                ['2026-12-01', 85000.00, 'Class event supplies', 'supplies_receipt.jpg'],
                ['2026-11-20', 45000.00, 'Printing and copies', null],
            ] as [$date, $amount, $description, $voucher]) {
                Expense::firstOrCreate(
                    ['date' => $date, 'amount' => $amount, 'description' => $description],
                    ['voucher_image' => $voucher]
                );
            }

            $classA = Group::firstOrCreate(['name' => 'Class A']);
            $classA->students()->sync([$students['STU-001']->id, $students['STU-002']->id, $students['STU-003']->id]);

            $classB = Group::firstOrCreate(['name' => 'Class B']);
            $classB->students()->sync([$students['STU-004']->id, $students['STU-005']->id]);

            $message = Message::firstOrCreate(['text' => 'Please check your monthly contribution statement.']);
            $message->students()->sync(collect($students)->pluck('id')->all());

            for ($year = 2024; $year <= 2030; $year++) {
                for ($month = 1; $month <= 12; $month++) {
                    $incomeAmount = 1250000.00 + $month * 25000.00 + ($year - 2024) * 140000.00;
                    $expenseAmount = 850000.00 + $month * 18000.00 + ($year - 2024) * 75000.00;
                    $balance = $incomeAmount - $expenseAmount;

                    MonthlyStatement::updateOrCreate(
                        ['year' => $year, 'month' => $month],
                        [
                            'income_amount' => $incomeAmount,
                            'expense_amount' => $expenseAmount,
                            'balance' => $balance,
                            'total_remaining' => 4500000.00 + ($year - 2024) * 1200000.00 + $month * $balance,
                        ]
                    );
                }
            }
        });
    }
}
