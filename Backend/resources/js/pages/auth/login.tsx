import { Head, useForm } from '@inertiajs/react';
import { LoaderCircle, Lock, User, Wallet } from 'lucide-react';
import type { FormEventHandler } from 'react';

interface LoginForm {
    username: string;
    password: string;
    remember: boolean;
}

export default function Login() {
    const { data, setData, post, processing, errors, reset } = useForm<LoginForm>({
        username: '',
        password: '',
        remember: false,
    });

    const submit: FormEventHandler = (e) => {
        e.preventDefault();
        post(route('login'), {
            onFinish: () => reset('password'),
        });
    };

    return (
        <div className="flex min-h-screen items-center justify-center bg-[#171629] px-4 py-10">
            <Head title="Log in" />
            <div className="w-full max-w-md">
                <div className="mb-6 flex flex-col items-center text-center">
                    <div className="flex size-16 items-center justify-center rounded-3xl bg-[#C6EC62] text-[#171629]">
                        <Wallet className="size-7" />
                    </div>
                    <h1 className="mt-4 text-2xl font-extrabold text-white">PGDA Phil</h1>
                    <p className="mt-1 text-[11px] font-bold tracking-[0.2em] text-white/60">STUDENT FUND · ADMIN</p>
                </div>

                <form onSubmit={submit} className="rounded-3xl bg-white p-6 shadow-xl md:p-8">
                    <h2 className="text-lg font-extrabold text-[#171629]">Good morning, Admin</h2>
                    <p className="mt-1 text-sm text-zinc-500">Sign in to the administrator dashboard.</p>

                    <div className="mt-6 space-y-4">
                        <div>
                            <label className="mb-1.5 block text-[13px] font-semibold text-zinc-800" htmlFor="username">
                                Username
                            </label>
                            <div className="relative">
                                <User className="pointer-events-none absolute top-1/2 left-3.5 size-4 -translate-y-1/2 text-zinc-400" />
                                <input
                                    id="username"
                                    className="w-full rounded-xl border border-zinc-200 bg-white py-2.5 pr-3.5 pl-10 text-sm placeholder:text-zinc-400 focus:border-[#171629] focus:ring-2 focus:ring-[#C6EC62]/60 focus:outline-none"
                                    value={data.username}
                                    onChange={(e) => setData('username', e.target.value)}
                                    placeholder="admin"
                                    autoComplete="username"
                                    autoFocus
                                />
                            </div>
                            {errors.username && <p className="mt-1 text-xs font-medium text-red-600">{errors.username}</p>}
                        </div>

                        <div>
                            <label className="mb-1.5 block text-[13px] font-semibold text-zinc-800" htmlFor="password">
                                Password
                            </label>
                            <div className="relative">
                                <Lock className="pointer-events-none absolute top-1/2 left-3.5 size-4 -translate-y-1/2 text-zinc-400" />
                                <input
                                    id="password"
                                    type="password"
                                    className="w-full rounded-xl border border-zinc-200 bg-white py-2.5 pr-3.5 pl-10 text-sm placeholder:text-zinc-400 focus:border-[#171629] focus:ring-2 focus:ring-[#C6EC62]/60 focus:outline-none"
                                    value={data.password}
                                    onChange={(e) => setData('password', e.target.value)}
                                    placeholder="Password"
                                    autoComplete="current-password"
                                />
                            </div>
                            {errors.password && <p className="mt-1 text-xs font-medium text-red-600">{errors.password}</p>}
                        </div>

                        <label className="flex cursor-pointer items-center gap-2 text-sm text-zinc-600">
                            <input
                                type="checkbox"
                                className="size-4 accent-[#171629]"
                                checked={data.remember}
                                onChange={(e) => setData('remember', e.target.checked)}
                            />
                            Remember me
                        </label>

                        <button
                            type="submit"
                            disabled={processing}
                            className="flex w-full items-center justify-center gap-2 rounded-xl bg-[#171629] py-3 text-sm font-bold text-white transition hover:bg-[#262344] disabled:opacity-50"
                        >
                            {processing && <LoaderCircle className="size-4 animate-spin" />}
                            Sign in
                        </button>
                    </div>

                    <p className="mt-4 text-center text-xs text-zinc-400">Demo admin: admin / 123456</p>
                </form>
            </div>
        </div>
    );
}
