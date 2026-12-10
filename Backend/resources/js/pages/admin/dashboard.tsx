import AdminLayout, { PageHeading, Panel } from '@/layouts/admin-layout';
import { initials, money, shortDate, type AdminExpense, type AdminIncome, type AdminStudent } from '@/lib/admin';
import { Head, Link } from '@inertiajs/react';
import { ArrowDownLeft, ArrowUpRight, BellPlus, Info, Users, Wallet } from 'lucide-react';
import type { LucideIcon } from 'lucide-react';

interface Metrics {
    totalIncome: number;
    totalExpenses: number;
    remaining: number;
    netBalance: number;
    recordedIncome: number;
    studentsCount: number;
    messagesCount: number;
}

function MetricCard({ title, amount, icon: Icon, accent }: { title: string; amount: string; icon: LucideIcon; accent: boolean }) {
    return (
        <div className="rounded-3xl bg-white p-5 shadow-sm ring-1 ring-zinc-950/5">
            <div className={`mb-4 flex size-10 items-center justify-center rounded-2xl ${accent ? 'bg-[#C6EC62]/70 text-[#171629]' : 'bg-zinc-100 text-[#171629]'}`}>
                <Icon className="size-5" />
            </div>
            <p className="text-xs font-semibold tracking-wide text-zinc-500">{title}</p>
            <p className="mt-1 truncate text-xl font-extrabold text-[#171629] md:text-2xl">{amount}</p>
        </div>
    );
}

export default function Dashboard({
    metrics,
    recentStudents,
    recentIncomes,
    recentExpenses,
}: {
    metrics: Metrics;
    recentStudents: AdminStudent[];
    recentIncomes: AdminIncome[];
    recentExpenses: AdminExpense[];
}) {
    const today = new Date().toLocaleDateString('en-GB', { weekday: 'long', day: 'numeric', month: 'long', year: 'numeric' }).toUpperCase();

    return (
        <AdminLayout>
            <Head title="Overview" />
            <PageHeading eyebrow={today} title="Good morning, Admin" subtitle="Here is your student fund at a glance." />

            <div className="grid grid-cols-2 gap-3 md:gap-4">
                <MetricCard title="Total income" amount={money(metrics.totalIncome)} icon={ArrowDownLeft} accent />
                <MetricCard title="Remaining" amount={money(metrics.remaining)} icon={Wallet} accent={false} />
                <MetricCard title="Students" amount={String(metrics.studentsCount)} icon={Users} accent={false} />
                <MetricCard title="Requests sent" amount={String(metrics.messagesCount)} icon={BellPlus} accent />
            </div>

            <div className="mt-4 grid grid-cols-2 gap-3 md:gap-4">
                <MetricCard title="Recorded income" amount={money(metrics.recordedIncome)} icon={ArrowDownLeft} accent={false} />
                <MetricCard title="Total expenses" amount={money(metrics.totalExpenses)} icon={ArrowUpRight} accent={false} />
            </div>

            <div className="mt-8 grid gap-6 lg:grid-cols-2">
                <section>
                    <div className="mb-3 flex items-baseline justify-between">
                        <h2 className="text-base font-bold text-[#171629]">Recent activity</h2>
                        <Link href="/admin/students" className="text-xs font-semibold text-zinc-500 hover:text-[#171629]">
                            {metrics.studentsCount} students
                        </Link>
                    </div>
                    <Panel className="!p-0 overflow-hidden">
                        {recentStudents.length === 0 ? (
                            <p className="p-5 text-sm text-zinc-500">No students yet.</p>
                        ) : (
                            recentStudents.map((student, index) => (
                                <div key={student.id} className={`flex items-center gap-3 px-5 py-4 ${index < recentStudents.length - 1 ? 'border-b border-zinc-100' : ''}`}>
                                    <div className="flex size-10 shrink-0 items-center justify-center rounded-full bg-[#C6EC62]/60 text-xs font-bold text-[#171629]">
                                        {initials(student.name)}
                                    </div>
                                    <div className="min-w-0 flex-1">
                                        <p className="truncate text-sm font-bold">{student.name}</p>
                                        <p className="text-xs text-zinc-500">{student.roll_no}</p>
                                    </div>
                                    <div className="text-right">
                                        <p className="text-sm font-bold">{money(student.balance)}</p>
                                        <p className="text-[11px] text-zinc-500">{money(student.paid)} paid</p>
                                    </div>
                                </div>
                            ))
                        )}
                    </Panel>
                </section>

                <section>
                    <div className="mb-3 flex items-baseline justify-between">
                        <h2 className="text-base font-bold text-[#171629]">Recent entries</h2>
                        <Link href="/admin/entries" className="text-xs font-semibold text-zinc-500 hover:text-[#171629]">
                            View all
                        </Link>
                    </div>
                    <Panel className="!p-0 overflow-hidden">
                        {recentIncomes.length === 0 && recentExpenses.length === 0 ? (
                            <p className="p-5 text-sm text-zinc-500">No entries yet.</p>
                        ) : (
                            <>
                                {recentIncomes.map((income) => (
                                    <div key={`income-${income.id}`} className="flex items-center gap-3 border-b border-zinc-100 px-5 py-3.5">
                                        <ArrowDownLeft className="size-4 shrink-0 text-emerald-700" />
                                        <div className="min-w-0 flex-1">
                                            <p className="truncate text-sm font-semibold">{income.description}</p>
                                            <p className="text-[11px] text-zinc-500">
                                                {income.student?.name ?? 'Student'} · {shortDate(income.date)}
                                            </p>
                                        </div>
                                        <p className="text-xs font-bold text-emerald-700">+ {money(income.amount)}</p>
                                    </div>
                                ))}
                                {recentExpenses.map((expense) => (
                                    <div key={`expense-${expense.id}`} className="flex items-center gap-3 border-b border-zinc-100 px-5 py-3.5 last:border-b-0">
                                        <ArrowUpRight className="size-4 shrink-0 text-[#171629]" />
                                        <div className="min-w-0 flex-1">
                                            <p className="truncate text-sm font-semibold">{expense.description}</p>
                                            <p className="text-[11px] text-zinc-500">{shortDate(expense.date)}</p>
                                        </div>
                                        <p className="text-xs font-bold">- {money(expense.amount)}</p>
                                    </div>
                                ))}
                            </>
                        )}
                    </Panel>
                </section>
            </div>

            <div className="mt-6 flex items-start gap-3 rounded-3xl bg-[#ECEFDF] p-5">
                <Info className="mt-0.5 size-5 shrink-0 text-[#171629]" />
                <div>
                    <p className="text-sm font-bold text-[#171629]">Keep everyone in the loop</p>
                    <p className="mt-1 text-sm text-zinc-600">Send a request to one student or your whole class.</p>
                    <Link href="/admin/requests" className="mt-2 inline-block text-sm font-bold text-[#171629] underline underline-offset-4">
                        Send a request
                    </Link>
                </div>
            </div>
        </AdminLayout>
    );
}
