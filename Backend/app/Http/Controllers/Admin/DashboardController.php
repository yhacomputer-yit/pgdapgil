<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Expense;
use App\Models\Income;
use App\Models\Message;
use App\Models\Student;
use Illuminate\Http\Request;
use Inertia\Inertia;
use Inertia\Response;

class DashboardController extends Controller
{
    public function __invoke(Request $request): Response
    {
        $totalIncome = (float) Income::sum('amount');
        $totalExpenses = (float) Expense::sum('amount');

        return Inertia::render('admin/dashboard', [
            'metrics' => [
                'totalIncome' => (float) Student::sum('paid'),
                'totalExpenses' => $totalExpenses,
                'remaining' => (float) Student::sum('balance'),
                'netBalance' => $totalIncome - $totalExpenses,
                'recordedIncome' => $totalIncome,
                'studentsCount' => Student::count(),
                'messagesCount' => Message::count(),
            ],
            'recentStudents' => Student::query()->oldest('id')->limit(4)->get(),
            'recentIncomes' => Income::query()->with('student:id,name,roll_no')->latest('date')->latest('id')->limit(4)->get(),
            'recentExpenses' => Expense::query()->latest('date')->latest('id')->limit(4)->get(),
        ]);
    }
}
