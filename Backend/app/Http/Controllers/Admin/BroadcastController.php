<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Message;
use App\Models\Student;
use App\Models\StudentResponse;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Inertia\Inertia;
use Inertia\Response;

class BroadcastController extends Controller
{
    public function index(): Response
    {
        return Inertia::render('admin/requests', [
            'students' => Student::query()->orderBy('roll_no')->get(['id', 'name', 'roll_no']),
            'messages' => Message::query()
                ->with('students:id,name,roll_no')
                ->withCount('students')
                ->latest('created_at')
                ->limit(20)
                ->get(),
            'responses' => StudentResponse::query()
                ->with('student:id,name,roll_no')
                ->latest('created_at')
                ->limit(20)
                ->get(),
        ]);
    }

    public function store(Request $request): RedirectResponse
    {
        $data = $request->validate([
            'text' => ['required', 'string'],
            'student_ids' => ['required', 'array', 'min:1'],
            'student_ids.*' => ['integer', 'exists:students,id'],
        ]);

        $message = Message::create(['text' => $data['text']]);
        $message->students()->sync(array_values(array_unique($data['student_ids'])));

        return back()->with('success', 'Message sent to '.count($data['student_ids']).' student(s).');
    }
}
