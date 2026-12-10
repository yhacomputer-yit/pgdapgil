<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Expense extends Model
{
    public const UPDATED_AT = null;

    protected $fillable = [
        'date',
        'amount',
        'description',
        'voucher_image',
    ];

    protected function casts(): array
    {
        return [
            'date' => 'date:Y-m-d',
            'amount' => 'float',
        ];
    }
}
