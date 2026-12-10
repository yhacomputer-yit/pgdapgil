<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class StudentResponse extends Model
{
    public const UPDATED_AT = null;

    protected $primaryKey = 'student_id';

    public $incrementing = false;

    protected $fillable = [
        'student_id',
        'response',
    ];

    public function student(): BelongsTo
    {
        return $this->belongsTo(Student::class);
    }
}
