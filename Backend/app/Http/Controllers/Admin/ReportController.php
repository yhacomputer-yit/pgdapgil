<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\MonthlyStatement;
use Illuminate\Http\Request;
use Inertia\Inertia;
use Inertia\Response;

class ReportController extends Controller
{
    public function index(Request $request): Response
    {
        $month = (int) $request->query('month', 0);
        $year = (int) $request->query('year', now()->year);

        $query = MonthlyStatement::query()->orderBy('year')->orderBy('month');
        if ($year > 0) {
            $query->where('year', $year);
        }
        if ($month > 0) {
            $query->where('month', $month);
        }

        $statements = $query->get();
        $latest = $statements->last();

        return Inertia::render('admin/reports', [
            'statements' => $statements->reverse()->values(),
            'selectedMonth' => $month,
            'selectedYear' => $year,
            'years' => MonthlyStatement::query()->distinct()->orderBy('year')->pluck('year'),
            'totals' => [
                'income' => (float) $statements->sum('income_amount'),
                'expenses' => (float) $statements->sum('expense_amount'),
                'balance' => (float) $statements->sum('balance'),
                'remaining' => $latest ? (float) $latest->total_remaining : 0.0,
            ],
        ]);
    }
}
