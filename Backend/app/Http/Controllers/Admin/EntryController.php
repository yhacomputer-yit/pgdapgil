<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Expense;
use App\Models\Income;
use App\Models\MonthlyStatement;
use App\Models\Student;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\DB;
use Inertia\Inertia;
use Inertia\Response;

class EntryController extends Controller
{
    public function index(): Response
    {
        return Inertia::render('admin/entries', [
            'students' => Student::query()->orderBy('roll_no')->get(['id', 'name', 'roll_no']),
            'incomes' => Income::query()->with('student:id,name,roll_no')->latest('date')->latest('id')->limit(20)->get(),
            'expenses' => Expense::query()->latest('date')->latest('id')->limit(20)->get(),
        ]);
    }

    public function storeIncome(Request $request): RedirectResponse
    {
        $data = $request->validate([
            'student_id' => ['required', 'integer', 'exists:students,id'],
            'date' => ['required', 'date'],
            'amount' => ['required', 'numeric', 'gt:0'],
            'description' => ['required', 'string', 'max:255'],
        ]);

        DB::transaction(function () use ($data) {
            Income::create($data);

            Student::whereKey($data['student_id'])->increment('paid', (float) $data['amount']);

            $date = Carbon::parse($data['date']);
            MonthlyStatement::applyEntry($date->year, $date->month, (float) $data['amount'], 0);
        });

        return back()->with('success', 'Income added.');
    }

    public function storeExpense(Request $request): RedirectResponse
    {
        $data = $request->validate([
            'date' => ['required', 'date'],
            'amount' => ['required', 'numeric', 'gt:0'],
            'description' => ['required', 'string', 'max:255'],
            'voucher_image' => ['nullable', 'image', 'max:5120'],
        ]);

        $voucherImage = null;
        if ($request->hasFile('voucher_image')) {
            $voucherImage = $request->file('voucher_image')->store('vouchers', 'public');
        }

        DB::transaction(function () use ($data, $voucherImage) {
            Expense::create([
                'date' => $data['date'],
                'amount' => $data['amount'],
                'description' => $data['description'],
                'voucher_image' => $voucherImage,
            ]);

            $date = Carbon::parse($data['date']);
            MonthlyStatement::applyEntry($date->year, $date->month, 0, (float) $data['amount']);
        });

        return back()->with('success', 'Expense added.');
    }
}
