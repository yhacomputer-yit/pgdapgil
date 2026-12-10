<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Group;
use App\Models\Student;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Inertia\Inertia;
use Inertia\Response;

class GroupController extends Controller
{
    public function index(): Response
    {
        $groups = Group::query()
            ->with('students:id,name,roll_no')
            ->withCount('students')
            ->orderBy('name')
            ->get()
            ->map(fn (Group $group) => [
                'id' => $group->id,
                'name' => $group->name,
                'created_at' => $group->created_at,
                'member_count' => $group->students_count,
                'member_ids' => $group->students->pluck('id')->all(),
                'students' => $group->students,
            ]);

        return Inertia::render('admin/groups', [
            'groups' => $groups,
            'students' => Student::query()->orderBy('roll_no')->get(['id', 'name', 'roll_no']),
        ]);
    }

    public function store(Request $request): RedirectResponse
    {
        $data = $request->validate([
            'name' => ['required', 'string', 'max:100'],
            'student_ids' => ['nullable', 'array'],
            'student_ids.*' => ['integer', 'exists:students,id'],
        ]);

        $group = Group::create(['name' => $data['name']]);
        $group->students()->sync($data['student_ids'] ?? []);

        return back()->with('success', 'Group added.');
    }

    public function update(Request $request, Group $group): RedirectResponse
    {
        $data = $request->validate([
            'name' => ['required', 'string', 'max:100'],
            'student_ids' => ['nullable', 'array'],
            'student_ids.*' => ['integer', 'exists:students,id'],
        ]);

        $group->update(['name' => $data['name']]);

        if ($request->has('student_ids')) {
            $group->students()->sync($data['student_ids'] ?? []);
        }

        return back()->with('success', 'Group updated.');
    }

    public function destroy(Group $group): RedirectResponse
    {
        $group->delete();

        return back()->with('success', 'Group deleted.');
    }
}
