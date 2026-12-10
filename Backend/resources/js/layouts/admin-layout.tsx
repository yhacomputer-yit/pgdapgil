import { Link, router, usePage } from '@inertiajs/react';
import { BarChart3, LayoutGrid, LogOut, PlusCircle, Send, Users, UsersRound, Wallet } from 'lucide-react';
import type { ReactNode } from 'react';

const NAV = [
    { title: 'Overview', href: '/admin/dashboard', routeName: 'admin.dashboard', icon: LayoutGrid },
    { title: 'Students', href: '/admin/students', routeName: 'admin.students.index', icon: Users },
    { title: 'Groups', href: '/admin/groups', routeName: 'admin.groups.index', icon: UsersRound },
    { title: 'Entries', href: '/admin/entries', routeName: 'admin.entries', icon: PlusCircle },
    { title: 'Reports', href: '/admin/reports', routeName: 'admin.reports', icon: BarChart3 },
    { title: 'Requests', href: '/admin/requests', routeName: 'admin.requests', icon: Send },
];

export default function AdminLayout({ children }: { children: ReactNode }) {
    const { auth, flash } = usePage().props as unknown as {
        auth: { user: { username: string; role: string } | null };
        flash?: { success?: string | null };
    };
    const { url: pageUrl } = usePage() as { url: string };
    const currentPath = (() => {
        try {
            return new URL(pageUrl).pathname;
        } catch {
            return pageUrl;
        }
    })();

    const logout = () => router.post(route('logout'));

    return (
        <div className="min-h-screen overflow-x-hidden bg-[#F4F5F2] text-zinc-900">
            <div className="flex">
                <aside className="sticky top-0 hidden h-screen w-64 shrink-0 flex-col bg-[#171629] text-white md:flex">
                    <div className="flex items-center gap-3 px-5 py-6">
                        <div className="flex size-11 items-center justify-center rounded-2xl bg-[#C6EC62] text-[#171629]">
                            <Wallet className="size-5" />
                        </div>
                        <div>
                            <p className="text-base leading-tight font-extrabold">PGDA Phil</p>
                            <p className="text-[10px] font-bold tracking-[0.18em] text-white/60">ADMIN DASHBOARD</p>
                        </div>
                    </div>

                    <nav className="flex flex-col gap-1 px-3">
                        {NAV.map((item) => {
                            const Icon = item.icon;
                            const active = currentPath === item.href || (item.href === '/admin/dashboard' && currentPath === '');
                            return (
                                <Link
                                    key={item.href}
                                    href={item.href}
                                    className={`flex items-center gap-3 rounded-xl px-3.5 py-2.5 text-sm font-medium transition ${
                                        active ? 'bg-[#C6EC62] font-bold text-[#171629]' : 'text-white/75 hover:bg-white/10 hover:text-white'
                                    }`}
                                >
                                    <Icon className="size-[18px]" />
                                    {item.title}
                                </Link>
                            );
                        })}
                    </nav>

                    <div className="mt-auto border-t border-white/10 p-4">
                        <p className="truncate text-sm font-semibold">{auth.user?.username ?? 'admin'}</p>
                        <p className="text-[11px] font-bold tracking-widest text-white/50">ADMIN PORTAL</p>
                        <button
                            type="button"
                            onClick={logout}
                            className="mt-3 flex w-full items-center gap-2 rounded-xl border border-white/15 px-3.5 py-2.5 text-sm font-medium text-white/85 transition hover:bg-white/10"
                        >
                            <LogOut className="size-4" /> Sign out
                        </button>
                    </div>
                </aside>

                <div className="min-w-0 flex-1">
                    <header className="sticky top-0 z-10 border-b border-zinc-200/70 bg-[#F4F5F2]/90 backdrop-blur">
                        <div className="flex items-center gap-3 px-4 py-3 md:hidden">
                            <div className="flex size-9 items-center justify-center rounded-xl bg-[#171629] text-[#C6EC62]">
                                <Wallet className="size-4" />
                            </div>
                            <div className="min-w-0 flex-1">
                                <p className="truncate text-sm leading-tight font-extrabold">PGDA Phil</p>
                                <p className="text-[9px] font-bold tracking-[0.18em] text-zinc-500">ADMIN DASHBOARD</p>
                            </div>
                            <button type="button" onClick={logout} className="rounded-lg border border-zinc-300 bg-white p-2" aria-label="Sign out">
                                <LogOut className="size-4" />
                            </button>
                        </div>
                        <nav className="flex flex-wrap justify-center gap-1 px-4 pb-3 md:hidden">
                            {NAV.map((item) => {
                                const Icon = item.icon;
                                const active = currentPath === item.href;
                                return (
                                    <Link
                                        key={item.href}
                                        href={item.href}
                                        className={`flex shrink-0 items-center gap-1.5 rounded-full px-3 py-1.5 text-xs font-semibold ${
                                            active ? 'bg-[#171629] text-white' : 'bg-white text-zinc-600 ring-1 ring-zinc-200'
                                        }`}
                                    >
                                        <Icon className="size-3.5" /> {item.title}
                                    </Link>
                                );
                            })}
                        </nav>
                        <div className="hidden items-center justify-between px-6 py-3.5 md:flex">
                            <p className="text-[11px] font-bold tracking-[0.18em] text-zinc-500">STUDENT FUND MANAGEMENT</p>
                            <p className="text-xs font-semibold text-zinc-600">{auth.user?.username ?? 'admin'} · Admin</p>
                        </div>
                    </header>

                    <main className="mx-auto w-full max-w-6xl px-4 py-6 md:px-6 md:py-8">
                        {flash?.success && (
                            <div className="mb-5 rounded-2xl border border-[#171629]/10 bg-[#C6EC62]/40 px-4 py-3 text-sm font-semibold text-[#171629]">
                                {flash.success}
                            </div>
                        )}
                        {children}
                    </main>
                </div>
            </div>
        </div>
    );
}

export function PageHeading({ eyebrow, title, subtitle }: { eyebrow: string; title: string; subtitle: string }) {
    return (
        <div className="mb-6">
            <p className="text-[11px] font-bold tracking-[0.16em] text-zinc-500">{eyebrow}</p>
            <h1 className="mt-1.5 text-2xl font-extrabold tracking-tight text-[#171629] md:text-3xl">{title}</h1>
            <p className="mt-1 text-sm text-zinc-500">{subtitle}</p>
        </div>
    );
}

export function Panel({ children, className = '' }: { children: ReactNode; className?: string }) {
    return <section className={`rounded-3xl bg-white p-5 shadow-sm ring-1 ring-zinc-950/5 ${className}`}>{children}</section>;
}
