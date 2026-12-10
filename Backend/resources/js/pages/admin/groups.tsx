import AdminLayout, { PageHeading, Panel } from '@/layouts/admin-layout';
import { inputClass, labelClass, primaryButtonClass, type AdminGroup, type AdminStudent } from '@/lib/admin';
import { Head, router, useForm } from '@inertiajs/react';
import { CheckCheck, Pencil, RefreshCw, Trash2, UserPlus, UsersRound, X } from 'lucide-react';
import type { FormEventHandler } from 'react';
import { useState } from 'react';

interface GroupForm {
    name: string;
    student_ids: number[];
}

export default function Groups({ groups, students }: { groups: AdminGroup[]; students: AdminStudent[] }) {
    const [editingId, setEditingId] = useState<number | null>(null);

    const { data, setData, post, put, processing, errors, reset } = useForm<GroupForm>({
        name: '',
        student_ids: [],
    });

    const clearForm = () => {
        reset();
        setEditingId(null);
    };

    const toggleMember = (id: number) => {
        setData('student_ids', data.student_ids.includes(id) ? data.student_ids.filter((memberId) => memberId !== id) : [...data.student_ids, id]);
    };

    const submit: FormEventHandler = (e) => {
        e.preventDefault();
        if (editingId !== null) {
            put(route('admin.groups.update', editingId), { onSuccess: clearForm });
        } else {
            post(route('admin.groups.store'), { onSuccess: clearForm });
        }
    };

    const startEditing = (group: AdminGroup) => {
        setEditingId(group.id);
        setData({ name: group.name, student_ids: group.member_ids });
    };

    const destroy = (group: AdminGroup) => {
        if (window.confirm(`Delete group "${group.name}"?`)) {
            router.delete(route('admin.groups.destroy', group.id));
        }
    };

    return (
        <AdminLayout>
            <Head title="Groups" />
            <PageHeading eyebrow="GROUPS" title="Student groups" subtitle="Create groups and assign students." />

            <Panel>
                <h2 className="mb-4 text-sm font-bold tracking-wide text-[#171629]">{editingId !== null ? 'EDIT GROUP' : 'ADD GROUP'}</h2>
                <form onSubmit={submit} className="space-y-4">
                    <div>
                        <label className={labelClass} htmlFor="group-name">Group name</label>
                        <input id="group-name" className={inputClass} value={data.name} onChange={(e) => setData('name', e.target.value)} placeholder="Group name" />
                        {errors.name && <p className="mt-1 text-xs font-medium text-red-600">{errors.name}</p>}
                    </div>

                    <div>
                        <p className={labelClass}>Members ({data.student_ids.length} selected)</p>
                        {students.length === 0 ? (
                            <p className="text-sm text-zinc-500">No students available. Add students first.</p>
                        ) : (
                            <div className="flex flex-wrap gap-2">
                                {students.map((student) => {
                                    const selected = data.student_ids.includes(student.id);
                                    return (
                                        <button
                                            key={student.id}
                                            type="button"
                                            onClick={() => toggleMember(student.id)}
                                            className={`rounded-full px-3.5 py-1.5 text-xs font-semibold ring-1 transition ${
                                                selected ? 'bg-[#171629] text-white ring-[#171629]' : 'bg-white text-zinc-700 ring-zinc-200 hover:ring-[#171629]'
                                            }`}
                                        >
                                            {student.name} · {student.roll_no}
                                        </button>
                                    );
                                })}
                            </div>
                        )}
                        {errors.student_ids && <p className="mt-1 text-xs font-medium text-red-600">{errors.student_ids}</p>}
                    </div>

                    <div className="flex flex-wrap gap-2 pt-1">
                        <button type="submit" disabled={processing} className={primaryButtonClass}>
                            {editingId !== null ? <RefreshCw className="size-4" /> : <UserPlus className="size-4" />}
                            {editingId !== null ? 'Update group' : 'Add group'}
                        </button>
                        {editingId !== null && (
                            <>
                                <span className="inline-flex items-center gap-1.5 px-1 text-xs font-medium text-zinc-500">
                                    <CheckCheck className="size-4" /> Members are saved with Update
                                </span>
                                <button
                                    type="button"
                                    onClick={clearForm}
                                    className="inline-flex items-center gap-2 rounded-xl border border-[#171629] px-5 py-2.5 text-sm font-semibold text-[#171629] hover:bg-zinc-50"
                                >
                                    <X className="size-4" /> Cancel
                                </button>
                            </>
                        )}
                    </div>
                </form>
            </Panel>

            <div className="mt-6 mb-3 flex items-baseline justify-between">
                <h2 className="text-base font-bold text-[#171629]">Group list</h2>
                <p className="text-xs text-zinc-500">{groups.length} groups</p>
            </div>

            {groups.length === 0 ? (
                <Panel>
                    <div className="py-8 text-center">
                        <UsersRound className="mx-auto size-7 text-zinc-400" />
                        <p className="mt-2 font-bold text-[#171629]">No groups</p>
                        <p className="mt-1 text-sm text-zinc-500">Create a group to get started.</p>
                    </div>
                </Panel>
            ) : (
                <div className="space-y-3">
                    {groups.map((group) => (
                        <Panel key={group.id} className={`!py-4 ${editingId === group.id ? 'ring-2 !ring-[#171629]/60' : ''}`}>
                            <div className="flex items-start gap-3">
                                <div className="mt-0.5 flex size-10 shrink-0 items-center justify-center rounded-2xl bg-zinc-100 text-[#171629]">
                                    <UsersRound className="size-5" />
                                </div>
                                <div className="min-w-0 flex-1">
                                    <p className="font-bold text-[#171629]">{group.name}</p>
                                    <p className="text-xs text-zinc-500">
                                        {group.member_count} member{group.member_count === 1 ? '' : 's'}
                                    </p>
                                    {group.students && group.students.length > 0 && (
                                        <div className="mt-2 flex flex-wrap gap-1.5">
                                            {group.students.map((student) => (
                                                <span key={student.id} className="rounded-full bg-[#C6EC62]/45 px-2.5 py-1 text-[11px] font-semibold text-[#171629]">
                                                    {student.name} · {student.roll_no}
                                                </span>
                                            ))}
                                        </div>
                                    )}
                                </div>
                                <button type="button" onClick={() => startEditing(group)} className="rounded-lg p-2 text-zinc-600 hover:bg-zinc-100 hover:text-[#171629]" title="Edit">
                                    <Pencil className="size-4" />
                                </button>
                                <button type="button" onClick={() => destroy(group)} className="rounded-lg p-2 text-red-600 hover:bg-red-50" title="Delete">
                                    <Trash2 className="size-4" />
                                </button>
                            </div>
                        </Panel>
                    ))}
                </div>
            )}
        </AdminLayout>
    );
}
