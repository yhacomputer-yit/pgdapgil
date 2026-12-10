import AdminLayout, { PageHeading, Panel } from '@/layouts/admin-layout';
import { initials, inputClass, labelClass, money, primaryButtonClass, type AdminStudent } from '@/lib/admin';
import { Head, router, useForm } from '@inertiajs/react';
import { Pencil, RefreshCw, Search, Trash2, UserPlus, X } from 'lucide-react';
import type { FormEventHandler } from 'react';
import { useState } from 'react';

interface StudentForm {
    name: string;
    roll_no: string;
    balance: string;
    paid: string;
}

export default function Students({ students, search }: { students: AdminStudent[]; search: string }) {
    const [editingId, setEditingId] = useState<number | null>(null);
    const [query, setQuery] = useState(search);

    const { data, setData, post, put, processing, errors, reset } = useForm<StudentForm>({
        name: '',
        roll_no: '',
        balance: '',
        paid: '',
    });

    const clearForm = () => {
        reset();
        setEditingId(null);
    };

    const submit: FormEventHandler = (e) => {
        e.preventDefault();
        if (editingId !== null) {
            put(route('admin.students.update', editingId), {
                onSuccess: clearForm,
            });
        } else {
            post(route('admin.students.store'), {
                onSuccess: clearForm,
            });
        }
    };

    const startEditing = (student: AdminStudent) => {
        setEditingId(student.id);
        setData({
            name: student.name,
            roll_no: student.roll_no,
            balance: String(student.balance),
            paid: String(student.paid),
        });
    };

    const destroy = (student: AdminStudent) => {
        if (window.confirm(`Delete ${student.name} (${student.roll_no})? This also removes their login account and records.`)) {
            router.delete(route('admin.students.destroy', student.id));
        }
    };

    const applySearch: FormEventHandler = (e) => {
        e.preventDefault();
        router.get(route('admin.students.index'), { search: query }, { preserveState: true, replace: true });
    };

    return (
        <AdminLayout>
            <Head title="Students" />
            <PageHeading eyebrow="CLASS ROSTER" title="Students" subtitle="Create, update, and remove student accounts." />

            <Panel>
                <h2 className="mb-4 text-sm font-bold tracking-wide text-[#171629]">{editingId !== null ? 'EDIT STUDENT' : 'ADD STUDENT'}</h2>
                <form onSubmit={submit} className="space-y-4">
                    <div>
                        <label className={labelClass} htmlFor="student-name">
                            Full name
                        </label>
                        <input
                            id="student-name"
                            className={inputClass}
                            value={data.name}
                            onChange={(e) => setData('name', e.target.value)}
                            placeholder="Full name"
                        />
                        {errors.name && <p className="mt-1 text-xs font-medium text-red-600">{errors.name}</p>}
                    </div>
                    <div className="grid gap-4 sm:grid-cols-2">
                        <div>
                            <label className={labelClass} htmlFor="student-roll">
                                Roll number
                            </label>
                            <input
                                id="student-roll"
                                className={inputClass}
                                value={data.roll_no}
                                onChange={(e) => setData('roll_no', e.target.value)}
                                placeholder="e.g. STU-006"
                            />
                            {errors.roll_no && <p className="mt-1 text-xs font-medium text-red-600">{errors.roll_no}</p>}
                            {editingId === null && <p className="mt-1 text-[11px] text-zinc-500">Login username = roll number, password 123456.</p>}
                        </div>
                        <div>
                            <label className={labelClass} htmlFor="student-balance">
                                Balance (MMK)
                            </label>
                            <input
                                id="student-balance"
                                type="number"
                                min="0"
                                step="0.01"
                                className={inputClass}
                                value={data.balance}
                                onChange={(e) => setData('balance', e.target.value)}
                                placeholder="0.00"
                            />
                            {errors.balance && <p className="mt-1 text-xs font-medium text-red-600">{errors.balance}</p>}
                        </div>
                        <div>
                            <label className={labelClass} htmlFor="student-paid">
                                Paid (MMK)
                            </label>
                            <input
                                id="student-paid"
                                type="number"
                                min="0"
                                step="0.01"
                                className={inputClass}
                                value={data.paid}
                                onChange={(e) => setData('paid', e.target.value)}
                                placeholder="0.00"
                            />
                            {errors.paid && <p className="mt-1 text-xs font-medium text-red-600">{errors.paid}</p>}
                        </div>
                    </div>
                    <div className="flex flex-wrap gap-2 pt-1">
                        <button type="submit" disabled={processing} className={primaryButtonClass}>
                            {editingId !== null ? <RefreshCw className="size-4" /> : <UserPlus className="size-4" />}
                            {editingId !== null ? 'Update student' : 'Add student'}
                        </button>
                        {editingId !== null && (
                            <button
                                type="button"
                                onClick={clearForm}
                                className="inline-flex items-center gap-2 rounded-xl border border-[#171629] px-5 py-2.5 text-sm font-semibold text-[#171629] hover:bg-zinc-50"
                            >
                                <X className="size-4" /> Cancel
                            </button>
                        )}
                    </div>
                </form>
            </Panel>

            <form onSubmit={applySearch} className="mt-6 flex gap-2">
                <div className="relative flex-1">
                    <Search className="pointer-events-none absolute top-1/2 left-3.5 size-4 -translate-y-1/2 text-zinc-400" />
                    <input
                        className={`${inputClass} pl-10`}
                        value={query}
                        onChange={(e) => setQuery(e.target.value)}
                        placeholder="Search by name or roll number…"
                    />
                </div>
                <button type="submit" className={primaryButtonClass}>
                    Search
                </button>
            </form>

            <div className="mt-5 mb-3 flex items-baseline justify-between">
                <h2 className="text-base font-bold text-[#171629]">Student list</h2>
                <p className="text-xs text-zinc-500">{students.length} registered</p>
            </div>

            {students.length === 0 ? (
                <Panel>
                    <div className="py-8 text-center">
                        <p className="font-bold text-[#171629]">No students</p>
                        <p className="mt-1 text-sm text-zinc-500">Add a student to get started.</p>
                    </div>
                </Panel>
            ) : (
                <div className="scrollbar-none overflow-x-auto rounded-3xl bg-white shadow-sm ring-1 ring-zinc-950/5">
                    <table className="w-full min-w-[640px] text-left text-sm">
                        <thead>
                            <tr className="border-b border-zinc-100 text-[11px] tracking-wider text-zinc-500 uppercase">
                                <th className="px-5 py-3.5 font-bold">Student</th>
                                <th className="px-5 py-3.5 font-bold">Roll no</th>
                                <th className="px-5 py-3.5 text-right font-bold">Balance</th>
                                <th className="px-5 py-3.5 text-right font-bold">Paid</th>
                                <th className="px-5 py-3.5 text-right font-bold">Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            {students.map((student) => (
                                <tr key={student.id} className={`hover:bg-zinc-50 ${editingId === student.id ? 'bg-[#C6EC62]/20' : ''}`}>
                                    <td className="px-5 py-3.5">
                                        <div className="flex items-center gap-3">
                                            <div className="flex size-9 shrink-0 items-center justify-center rounded-full bg-[#C6EC62]/60 text-[11px] font-bold text-[#171629]">
                                                {initials(student.name)}
                                            </div>
                                            <span className="font-bold whitespace-nowrap">{student.name}</span>
                                        </div>
                                    </td>
                                    <td className="px-5 py-3.5 whitespace-nowrap text-zinc-600">{student.roll_no}</td>
                                    <td className="px-5 py-3.5 text-right font-bold whitespace-nowrap">{money(student.balance)}</td>
                                    <td className="px-5 py-3.5 text-right whitespace-nowrap text-zinc-600">{money(student.paid)}</td>
                                    <td className="px-5 py-3.5">
                                        <div className="flex justify-end gap-1">
                                            <button
                                                type="button"
                                                onClick={() => startEditing(student)}
                                                className="rounded-lg p-2 text-zinc-600 hover:bg-zinc-100 hover:text-[#171629]"
                                                title="Edit"
                                            >
                                                <Pencil className="size-4" />
                                            </button>
                                            <button
                                                type="button"
                                                onClick={() => destroy(student)}
                                                className="rounded-lg p-2 text-red-600 hover:bg-red-50"
                                                title="Delete"
                                            >
                                                <Trash2 className="size-4" />
                                            </button>
                                        </div>
                                    </td>
                                </tr>
                            ))}
                        </tbody>
                    </table>
                </div>
            )}
        </AdminLayout>
    );
}
