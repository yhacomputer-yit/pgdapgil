<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Relations\HasOne;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;

class User extends Authenticatable
{
    use HasFactory, Notifiable;

    public const UPDATED_AT = null;

    protected $fillable = [
        'username',
        'password_hash',
        'role',
        'roll_no',
    ];

    protected $hidden = [
        'password_hash',
        'remember_token',
    ];

    protected function casts(): array
    {
        return [
            'password_hash' => 'hashed',
        ];
    }

    public function getAuthPassword(): string
    {
        return $this->password_hash;
    }

    public function isAdmin(): bool
    {
        return $this->role === 'admin';
    }

    public function student(): HasOne
    {
        return $this->hasOne(Student::class);
    }

    public function apiTokens(): HasOne
    {
        return $this->hasOne(ApiToken::class)->latestOfMany('id');
    }
}
