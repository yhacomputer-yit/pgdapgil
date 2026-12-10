export interface AdminStudent {
    id: number;
    user_id: number | null;
    name: string;
    roll_no: string;
    balance: number;
    paid: number;
    created_at?: string;
    user?: { id: number; username: string; role: string; roll_no: string | null } | null;
}

export interface AdminIncome {
    id: number;
    student_id: number;
    student?: AdminStudent;
    date: string;
    amount: number;
    description: string;
    created_at?: string;
}

export interface AdminExpense {
    id: number;
    date: string;
    amount: number;
    description: string;
    voucher_image: string | null;
    created_at?: string;
}

export interface AdminGroup {
    id: number;
    name: string;
    created_at?: string;
    member_count: number;
    member_ids: number[];
    students?: AdminStudent[];
}

export interface AdminMessage {
    id: number;
    text: string;
    created_at?: string;
    students_count?: number;
    students?: AdminStudent[];
}

export interface AdminResponse {
    student_id: number;
    response: string;
    created_at?: string;
    student?: AdminStudent;
}

export interface MonthlyStatement {
    id: number;
    year: number;
    month: number;
    income_amount: number;
    expense_amount: number;
    balance: number;
    total_remaining: number;
}

export const MONTHS = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
];

export function money(amount: number | string): string {
    const value = Number(amount) || 0;
    const [whole, fraction] = value.toFixed(2).split('.');
    const grouped = whole.replace(/\B(?=(\d{3})+(?!\d))/g, ',');
    return `${grouped}.${fraction} MMK`;
}

export function shortDate(date: string): string {
    const parsed = new Date(`${date.slice(0, 10)}T00:00:00`);
    if (Number.isNaN(parsed.getTime())) return date;
    return parsed.toLocaleDateString('en-GB', { day: '2-digit', month: 'short', year: 'numeric' });
}

export function initials(name: string): string {
    return name
        .split(' ')
        .filter(Boolean)
        .slice(0, 2)
        .map((part) => part[0]!.toUpperCase())
        .join('');
}

export const inputClass =
    'w-full rounded-xl border border-zinc-200 bg-white px-3.5 py-2.5 text-sm text-zinc-900 placeholder:text-zinc-400 focus:border-[#171629] focus:outline-none focus:ring-2 focus:ring-[#C6EC62]/60';

export const labelClass = 'mb-1.5 block text-[13px] font-semibold text-zinc-800';

export const primaryButtonClass =
    'inline-flex items-center justify-center gap-2 rounded-xl bg-[#171629] px-5 py-2.5 text-sm font-semibold text-white transition hover:bg-[#262344] disabled:cursor-not-allowed disabled:opacity-50';
