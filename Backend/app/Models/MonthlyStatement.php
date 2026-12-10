<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class MonthlyStatement extends Model
{
    public const CREATED_AT = null;

    public const UPDATED_AT = null;

    protected $fillable = [
        'year',
        'month',
        'income_amount',
        'expense_amount',
        'balance',
        'total_remaining',
    ];

    protected function casts(): array
    {
        return [
            'income_amount' => 'float',
            'expense_amount' => 'float',
            'balance' => 'float',
            'total_remaining' => 'float',
        ];
    }

    public static function applyEntry(int $year, int $month, float $incomeAmount, float $expenseAmount): void
    {
        $statement = static::firstOrNew(['year' => $year, 'month' => $month]);

        if (! $statement->exists) {
            $statement->total_remaining = (float) (static::where(function ($query) use ($year, $month) {
                $query->where('year', '<', $year)
                    ->orWhere(fn ($q) => $q->where('year', $year)->where('month', '<', $month));
            })->orderByDesc('year')->orderByDesc('month')->value('total_remaining') ?? 0);
        }

        $delta = $incomeAmount - $expenseAmount;
        $statement->income_amount = (float) $statement->income_amount + $incomeAmount;
        $statement->expense_amount = (float) $statement->expense_amount + $expenseAmount;
        $statement->balance = $statement->income_amount - $statement->expense_amount;
        $statement->total_remaining = (float) $statement->total_remaining + $delta;
        $statement->save();
    }
}
