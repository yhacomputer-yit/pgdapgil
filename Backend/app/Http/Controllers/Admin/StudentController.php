<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Student;
use App\Models\User;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\Rule;
use Inertia\Inertia;
use Inertia\Response;

class StudentController extends Controller
{
    public function index(Request $request): Response
    {
        $search = trim((string) $request->query('search', ''));

        $students = Student::query()
            ->with('user:id,username,role,roll_no')
            ->when($search !== '', fn ($query) => $query->where(fn ($q) => $q->where('name', 'like', "%{$search}%")->orWhere('roll_no', 'like', "%{$search}%")))
            ->orderBy('roll_no')
            ->get();

        return Inertia::render('admin/students', [
            'students' => $students,
            'search' => $search,
        ]);
    }

    public function store(Request $request): RedirectResponse
    {
        $data = $request->validate([
            'name' => ['required', 'string', 'max:100'],
            'roll_no' => ['required', 'string', 'max:20', 'unique:students,roll_no', 'unique:users,username'],
            'balance' => ['nullable', 'numeric', 'min:0'],
            'paid' => ['nullable', 'numeric', 'min:0'],
        ]);

        DB::transaction(function () use ($data) {
            $user = User::create([
                'username' => $data['roll_no'],
                'password_hash' => '123456',
                'role' => 'student',
                'roll_no' => $data['roll_no'],
            ]);

            Student::create([
                'user_id' => $user->id,
                'name' => $data['name'],
                'roll_no' => $data['roll_no'],
                'balance' => $data['balance'] ?? 0,
                'paid' => $data['paid'] ?? 0,
            ]);
        });

        return back()->with('success', 'Student added.');
    }

    public function update(Request $request, Student $student): RedirectResponse
    {
        $data = $request->validate([
            'name' => ['required', 'string', 'max:100'],
            'roll_no' => [
                'required',
                'string',
                'max:20',
                Rule::unique('students', 'roll_no')->ignore($student->id),
                Rule::unique('users', 'username')->ignore($student->user_id),
            ],
            'balance' => ['nullable', 'numeric', 'min:0'],
            'paid' => ['nullable', 'numeric', 'min:0'],
        ]);

        DB::transaction(function () use ($data, $student) {
            $student->update([
                'name' => $data['name'],
                'roll_no' => $data['roll_no'],
                'balance' => $data['balance'] ?? 0,
                'paid' => $data['paid'] ?? 0,
            ]);

            if ($student->user) {
                $student->user->update([
                    'username' => $data['roll_no'],
                    'roll_no' => $data['roll_no'],
                ]);
            }
        });

        return back()->with('success', 'Student updated.');
    }

    public function destroy(Student $student): RedirectResponse
    {
        DB::transaction(function () use ($student) {
            $userId = $student->user_id;
            $student->delete();

            if ($userId) {
                User::whereKey($userId)->where('role', 'student')->delete();
            }
        });

        return back()->with('success', 'Student deleted.');
    }
}
