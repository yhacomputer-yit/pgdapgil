import AdminLayout, { PageHeading, Panel } from '@/layouts/admin-layout';
import { inputClass, labelClass, money, primaryButtonClass, shortDate, type AdminExpense, type AdminIncome, type AdminStudent } from '@/lib/admin';
import { Head, useForm } from '@inertiajs/react';
import { ArrowDownLeft, ArrowUpRight, ImagePlus, Plus, X } from 'lucide-react';
import type { FormEventHandler } from 'react';
import { useState } from 'react';

interface IncomeForm {
    student_id: string;
    date: string;
    amount: string;
    description: string;
}

interface ExpenseForm {
    date: string;
    amount: string;
    description: string;
    voucher_image: File | null;
}

const today = () => new Date().toISOString().slice(0, 10);

export default function Entries({
    students,
    incomes,
    expenses,
}: {
    students: AdminStudent[];
    incomes: AdminIncome[];
    expenses: AdminExpense[];
}) {
    const [isIncome, setIsIncome] = useState(true);

    const incomeForm = useForm<IncomeForm>({
        student_id: students[0] ? String(students[0].id) : '',
        date: today(),
        amount: '',
        description: '',
    });

    const expenseForm = useForm<ExpenseForm>({
        date: today(),
        amount: '',
        description: '',
        voucher_image: null,
    });

    const submitIncome: FormEventHandler = (e) => {
        e.preventDefault();
        incomeForm.transform((data) => ({
            student_id: data.student_id,
            date: data.date,
            amount: data.amount,
            description: data.description,
        }));
        incomeForm.post(route('admin.entries.income'), {
            forceFormData: true,
            onSuccess: () => incomeForm.reset('amount', 'description'),
        });
    };

    const submitExpense: FormEventHandler = (e) => {
        e.preventDefault();
        expenseForm.post(route('admin.entries.expense'), {
            forceFormData: true,
            onSuccess: () => expenseForm.reset('amount', 'description', 'voucher_image'),
        });
    };

    return (
        <AdminLayout>
            <Head title="Entries" />
            <PageHeading eyebrow="FUND TRANSACTIONS" title="Income & expenses" subtitle="Record contributions and fund spending." />

            <div className="mb-4 grid grid-cols-2 gap-1 rounded-2xl bg-zinc-200/70 p-1">
                <button
                    type="button"
                    onClick={() => setIsIncome(true)}
                    className={`flex items-center justify-center gap-2 rounded-xl px-4 py-2.5 text-sm font-bold transition ${
                        isIncome ? 'bg-[#171629] text-white shadow-sm' : 'text-zinc-600 hover:text-[#171629]'
                    }`}
                >
                    <ArrowDownLeft className="size-4" /> Income
                </button>
                <button
                    type="button"
                    onClick={() => setIsIncome(false)}
                    className={`flex items-center justify-center gap-2 rounded-xl px-4 py-2.5 text-sm font-bold transition ${
                        !isIncome ? 'bg-[#171629] text-white shadow-sm' : 'text-zinc-600 hover:text-[#171629]'
                    }`}
                >
                    <ArrowUpRight className="size-4" /> Expense
                </button>
            </div>

            <Panel>
                <h2 className="mb-4 text-base font-bold text-[#171629]">{isIncome ? 'Add income' : 'Add expense'}</h2>

                {isIncome ? (
                    <form onSubmit={submitIncome} className="space-y-4">
                        <div>
                            <label className={labelClass} htmlFor="income-student">Student</label>
                            <select
                                id="income-student"
                                className={inputClass}
                                value={incomeForm.data.student_id}
                                onChange={(e) => incomeForm.setData('student_id', e.target.value)}
                            >
                                <option value="">Select a student</option>
                                {students.map((student) => (
                                    <option key={student.id} value={student.id}>
                                        {student.name} · {student.roll_no}
                                    </option>
                                ))}
                            </select>
                            {incomeForm.errors.student_id && <p className="mt-1 text-xs font-medium text-red-600">{incomeForm.errors.student_id}</p>}
                        </div>
                        <div className="grid gap-4 sm:grid-cols-2">
                            <div>
                                <label className={labelClass} htmlFor="income-date">Date</label>
                                <input id="income-date" type="date" className={inputClass} value={incomeForm.data.date} onChange={(e) => incomeForm.setData('date', e.target.value)} />
                                {incomeForm.errors.date && <p className="mt-1 text-xs font-medium text-red-600">{incomeForm.errors.date}</p>}
                            </div>
                            <div>
                                <label className={labelClass} htmlFor="income-amount">Amount (MMK)</label>
                                <input id="income-amount" type="number" min="0.01" step="0.01" className={inputClass} placeholder="Enter amount" value={incomeForm.data.amount} onChange={(e) => incomeForm.setData('amount', e.target.value)} />
                                {incomeForm.errors.amount && <p className="mt-1 text-xs font-medium text-red-600">{incomeForm.errors.amount}</p>}
                            </div>
                        </div>
                        <div>
                            <label className={labelClass} htmlFor="income-description">Description</label>
                            <textarea id="income-description" rows={3} className={inputClass} placeholder="e.g. Monthly contribution" value={incomeForm.data.description} onChange={(e) => incomeForm.setData('description', e.target.value)} />
                            {incomeForm.errors.description && <p className="mt-1 text-xs font-medium text-red-600">{incomeForm.errors.description}</p>}
                        </div>
                        <button type="submit" disabled={incomeForm.processing || students.length === 0} className={`${primaryButtonClass} w-full sm:w-auto`}>
                            <Plus className="size-4" /> Add income
                        </button>
                        {students.length === 0 && <p className="text-xs text-zinc-500">Add a student first before recording income.</p>}
                    </form>
                ) : (
                    <form onSubmit={submitExpense} className="space-y-4">
                        <div className="grid gap-4 sm:grid-cols-2">
                            <div>
                                <label className={labelClass} htmlFor="expense-date">Date</label>
                                <input id="expense-date" type="date" className={inputClass} value={expenseForm.data.date} onChange={(e) => expenseForm.setData('date', e.target.value)} />
                                {expenseForm.errors.date && <p className="mt-1 text-xs font-medium text-red-600">{expenseForm.errors.date}</p>}
                            </div>
                            <div>
                                <label className={labelClass} htmlFor="expense-amount">Amount (MMK)</label>
                                <input id="expense-amount" type="number" min="0.01" step="0.01" className={inputClass} placeholder="Enter amount" value={expenseForm.data.amount} onChange={(e) => expenseForm.setData('amount', e.target.value)} />
                                {expenseForm.errors.amount && <p className="mt-1 text-xs font-medium text-red-600">{expenseForm.errors.amount}</p>}
                            </div>
                        </div>
                        <div>
                            <label className={labelClass} htmlFor="expense-description">Description</label>
                            <textarea id="expense-description" rows={3} className={inputClass} placeholder="e.g. Class event supplies" value={expenseForm.data.description} onChange={(e) => expenseForm.setData('description', e.target.value)} />
                            {expenseForm.errors.description && <p className="mt-1 text-xs font-medium text-red-600">{expenseForm.errors.description}</p>}
                        </div>
                        <div>
                            <span className={labelClass}>Voucher image (optional)</span>
                            <div className="flex flex-wrap items-center gap-2">
                                <label className="inline-flex cursor-pointer items-center gap-2 rounded-xl border border-zinc-200 bg-white px-4 py-2.5 text-sm font-semibold text-zinc-700 hover:border-[#171629]">
                                    <ImagePlus className="size-4" />
                                    {expenseForm.data.voucher_image ? expenseForm.data.voucher_image.name : 'Choose voucher image'}
                                    <input
                                        type="file"
                                        accept="image/*"
                                        className="hidden"
                                        onChange={(e) => expenseForm.setData('voucher_image', e.target.files?.[0] ?? null)}
                                    />
                                </label>
                                {expenseForm.data.voucher_image && (
                                    <button
                                        type="button"
                                        onClick={() => expenseForm.setData('voucher_image', null)}
                                        className="inline-flex items-center gap-1 rounded-xl bg-[#171629] px-3.5 py-2.5 text-sm font-semibold text-white"
                                    >
                                        <X className="size-4" /> Remove
                                    </button>
                                )}
                            </div>
                            <p className="mt-1.5 text-[11px] text-zinc-500">Voucher receipt image for this expense.</p>
                            {expenseForm.errors.voucher_image && <p className="mt-1 text-xs font-medium text-red-600">{expenseForm.errors.voucher_image}</p>}
                        </div>
                        <button type="submit" disabled={expenseForm.processing} className={`${primaryButtonClass} w-full sm:w-auto`}>
                            <Plus className="size-4" /> Add expense
                        </button>
                    </form>
                )}
            </Panel>

            <div className="mt-6 mb-3 flex items-baseline justify-between">
                <h2 className="text-base font-bold text-[#171629]">{isIncome ? 'Recent income' : 'Recent expenses'}</h2>
                <p className="text-xs text-zinc-500">{isIncome ? `${incomes.length} entries` : `${expenses.length} entries`}</p>
            </div>

            <div className="space-y-2.5">
                {isIncome ? (
                    incomes.length === 0 ? (
                        <Panel><p className="py-4 text-center text-sm text-zinc-500">No income entries yet.</p></Panel>
                    ) : (
                        incomes.map((income) => (
                            <Panel key={income.id} className="!px-5 !py-4">
                                <div className="flex items-center gap-3">
                                    <ArrowDownLeft className="size-4 shrink-0 text-[#171629]" />
                                    <div className="min-w-0 flex-1">
                                        <p className="truncate text-sm font-bold">{income.description}</p>
                                        <p className="text-[11px] text-zinc-500">
                                            {income.student ? `${income.student.name} · ` : ''}{shortDate(income.date)}
                                        </p>
                                    </div>
                                    <p className="text-xs font-bold whitespace-nowrap text-emerald-700">+ {money(income.amount)}</p>
                                </div>
                            </Panel>
                        ))
                    )
                ) : expenses.length === 0 ? (
                    <Panel><p className="py-4 text-center text-sm text-zinc-500">No expense entries yet.</p></Panel>
                ) : (
                    expenses.map((expense) => (
                        <Panel key={expense.id} className="!px-5 !py-4">
                            <div className="flex items-center gap-3">
                                <ArrowUpRight className="size-4 shrink-0 text-[#171629]" />
                                <div className="min-w-0 flex-1">
                                    <p className="truncate text-sm font-bold">{expense.description}</p>
                                    <p className="text-[11px] text-zinc-500">
                                        {shortDate(expense.date)}
                                        {expense.voucher_image?.startsWith('vouchers/') ? ' · ' : ''}
                                        {expense.voucher_image?.startsWith('vouchers/') && (
                                            <a className="font-semibold text-[#171629] underline underline-offset-2" href={`/storage/${expense.voucher_image}`} target="_blank" rel="noreferrer">
                                                Voucher attached
                                            </a>
                                        )}
                                    </p>
                                </div>
                                <p className="text-xs font-bold whitespace-nowrap">- {money(expense.amount)}</p>
                            </div>
                        </Panel>
                    ))
                )}
            </div>
        </AdminLayout>
    );
}
