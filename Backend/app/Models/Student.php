<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;

class Student extends Model
{
    public const UPDATED_AT = null;

    protected $fillable = [
        'user_id',
        'name',
        'roll_no',
        'balance',
        'paid',
    ];

    protected function casts(): array
    {
        return [
            'balance' => 'float',
            'paid' => 'float',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function incomes(): HasMany
    {
        return $this->hasMany(Income::class);
    }

    public function groups(): BelongsToMany
    {
        return $this->belongsToMany(Group::class, 'group_members');
    }

    public function messages(): BelongsToMany
    {
        return $this->belongsToMany(Message::class, 'message_recipients');
    }

    public function response(): HasOne
    {
        return $this->hasOne(StudentResponse::class);
    }
}
