import AdminLayout, { PageHeading, Panel } from '@/layouts/admin-layout';
import { MONTHS, money, type MonthlyStatement } from '@/lib/admin';
import { Head, router } from '@inertiajs/react';
import { ArrowDownLeft, ArrowUpRight, ArrowLeftRight, FileText, Wallet } from 'lucide-react';
import type { LucideIcon } from 'lucide-react';

interface Totals {
    income: number;
    expenses: number;
    balance: number;
    remaining: number;
}

function MetricCard({ title, amount, icon: Icon, accent }: { title: string; amount: string; icon: LucideIcon; accent: boolean }) {
    return (
        <div className="rounded-3xl bg-white p-5 shadow-sm ring-1 ring-zinc-950/5">
            <div className={`mb-4 flex size-10 items-center justify-center rounded-2xl ${accent ? 'bg-[#C6EC62]/70 text-[#171629]' : 'bg-zinc-100 text-[#171629]'}`}>
                <Icon className="size-5" />
            </div>
            <p className="text-xs font-semibold tracking-wide text-zinc-500">{title}</p>
            <p className="mt-1 truncate text-lg font-extrabold text-[#171629] md:text-xl">{amount}</p>
        </div>
    );
}

export default function Reports({
    statements,
    selectedMonth,
    selectedYear,
    years,
    totals,
}: {
    statements: MonthlyStatement[];
    selectedMonth: number;
    selectedYear: number;
    years: number[];
    totals: Totals;
}) {
    const availableYears = years.length > 0 ? years : [selectedYear];
    const yearOptions = [...new Set([...availableYears, selectedYear])].sort((a, b) => a - b);

    const apply = (month: number, year: number) => {
        router.get(route('admin.reports'), { month, year }, { preserveState: true, replace: true });
    };

    return (
        <AdminLayout>
            <Head title="Reports" />
            <PageHeading eyebrow="FINANCIAL HISTORY" title="Reports & statements" subtitle="Browse income and expenses by month or year." />

            <Panel>
                <p className="mb-3 text-[13px] font-semibold text-zinc-800">Filter period</p>
                <div className="grid grid-cols-[1fr_auto] gap-2.5 sm:grid-cols-2">
                    <select
                        aria-label="Month"
                        className="w-full rounded-xl border border-zinc-200 bg-white px-3.5 py-2.5 text-sm focus:border-[#171629] focus:ring-2 focus:ring-[#C6EC62]/60 focus:outline-none"
                        value={selectedMonth}
                        onChange={(e) => apply(Number(e.target.value), selectedYear)}
                    >
                        <option value={0}>All months</option>
                        {MONTHS.map((name, index) => (
                            <option key={name} value={index + 1}>{name}</option>
                        ))}
                    </select>
                    <select
                        aria-label="Year"
                        className="w-full rounded-xl border border-zinc-200 bg-white px-3.5 py-2.5 text-sm focus:border-[#171629] focus:ring-2 focus:ring-[#C6EC62]/60 focus:outline-none"
                        value={selectedYear}
                        onChange={(e) => apply(selectedMonth, Number(e.target.value))}
                    >
                        {yearOptions.map((year) => (
                            <option key={year} value={year}>{year}</option>
                        ))}
                    </select>
                </div>
            </Panel>

            <div className="mt-4 grid grid-cols-2 gap-3 md:gap-4">
                <MetricCard title="Income" amount={money(totals.income)} icon={ArrowDownLeft} accent />
                <MetricCard title="Expenses" amount={money(totals.expenses)} icon={ArrowUpRight} accent={false} />
                <MetricCard title="Net balance" amount={money(totals.balance)} icon={ArrowLeftRight} accent={false} />
                <MetricCard title="Total remaining" amount={money(totals.remaining)} icon={Wallet} accent />
            </div>

            <div className="mt-6 mb-3 flex items-baseline justify-between">
                <h2 className="text-base font-bold text-[#171629]">Monthly statements</h2>
                <p className="text-xs text-zinc-500">{statements.length} records</p>
            </div>

            {statements.length === 0 ? (
                <Panel>
                    <div className="py-8 text-center">
                        <FileText className="mx-auto size-7 text-zinc-400" />
                        <p className="mt-2 font-bold text-[#171629]">No statements found</p>
                        <p className="mt-1 text-sm text-zinc-500">Try selecting a different month or year.</p>
                    </div>
                </Panel>
            ) : (
                <div className="overflow-x-auto rounded-3xl bg-white shadow-sm ring-1 ring-zinc-950/5">
                    <table className="w-full min-w-[560px] text-left text-sm">
                        <thead>
                            <tr className="border-b border-zinc-100 text-[11px] tracking-wider text-zinc-500 uppercase">
                                <th className="px-5 py-3.5 font-bold">Period</th>
                                <th className="px-5 py-3.5 text-right font-bold">Income</th>
                                <th className="px-5 py-3.5 text-right font-bold">Expenses</th>
                                <th className="px-5 py-3.5 text-right font-bold">Balance</th>
                                <th className="px-5 py-3.5 text-right font-bold">Total remaining</th>
                            </tr>
                        </thead>
                        <tbody>
                            {statements.map((statement) => (
                                <tr key={statement.id} className="hover:bg-zinc-50">
                                    <td className="px-5 py-3.5 font-bold whitespace-nowrap">
                                        {MONTHS[statement.month - 1]} {statement.year}
                                    </td>
                                    <td className="px-5 py-3.5 text-right whitespace-nowrap">{money(statement.income_amount)}</td>
                                    <td className="px-5 py-3.5 text-right whitespace-nowrap">{money(statement.expense_amount)}</td>
                                    <td className="px-5 py-3.5 text-right font-bold whitespace-nowrap">{money(statement.balance)}</td>
                                    <td className="px-5 py-3.5 text-right whitespace-nowrap">{money(statement.total_remaining)}</td>
                                </tr>
                            ))}
                        </tbody>
                    </table>
                </div>
            )}
        </AdminLayout>
    );
}
