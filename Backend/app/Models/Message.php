<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;

class Message extends Model
{
    public const UPDATED_AT = null;

    protected $fillable = [
        'text',
    ];

    public function students(): BelongsToMany
    {
        return $this->belongsToMany(Student::class, 'message_recipients');
    }
}
