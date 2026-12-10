import AdminLayout, { PageHeading, Panel } from '@/layouts/admin-layout';
import { labelClass, primaryButtonClass, shortDate, type AdminMessage, type AdminResponse, type AdminStudent } from '@/lib/admin';
import { Head, useForm } from '@inertiajs/react';
import { Inbox, Send } from 'lucide-react';
import type { FormEventHandler } from 'react';

interface BroadcastForm {
    text: string;
    student_ids: number[];
}

export default function Requests({
    students,
    messages,
    responses,
}: {
    students: AdminStudent[];
    messages: AdminMessage[];
    responses: AdminResponse[];
}) {
    const { data, setData, post, processing, errors, reset } = useForm<BroadcastForm>({
        text: '',
        student_ids: [],
    });

    const allSelected = students.length > 0 && data.student_ids.length === students.length;

    const toggle = (id: number, checked: boolean) => {
        setData('student_ids', checked ? [...data.student_ids, id] : data.student_ids.filter((studentId) => studentId !== id));
    };

    const submit: FormEventHandler = (e) => {
        e.preventDefault();
        post(route('admin.requests.store'), {
            onSuccess: () => reset(),
        });
    };

    return (
        <AdminLayout>
            <Head title="Requests" />
            <PageHeading eyebrow="STUDENT COMMUNICATION" title="Send a request" subtitle="Choose who receives your message." />

            <div className="grid gap-6 lg:grid-cols-5">
                <Panel className="lg:col-span-3">
                    <form onSubmit={submit} className="space-y-4">
                        <div>
                            <label className={labelClass} htmlFor="broadcast-text">Message</label>
                            <textarea
                                id="broadcast-text"
                                rows={5}
                                className="w-full rounded-xl border border-zinc-200 bg-white px-3.5 py-2.5 text-sm placeholder:text-zinc-400 focus:border-[#171629] focus:ring-2 focus:ring-[#C6EC62]/60 focus:outline-none"
                                placeholder="Write a request or announcement..."
                                value={data.text}
                                onChange={(e) => setData('text', e.target.value)}
                            />
                            {errors.text && <p className="mt-1 text-xs font-medium text-red-600">{errors.text}</p>}
                        </div>

                        <div className="flex items-center justify-between">
                            <p className="text-sm font-bold text-[#171629]">Send to students</p>
                            <button
                                type="button"
                                onClick={() => setData('student_ids', allSelected ? [] : students.map((student) => student.id))}
                                className="text-sm font-semibold text-[#171629] hover:underline"
                                disabled={students.length === 0}
                            >
                                {allSelected ? 'Clear all' : 'Select all'}
                            </button>
                        </div>

                        {students.length === 0 ? (
                            <p className="text-sm text-zinc-500">No students to send to yet.</p>
                        ) : (
                            <div className="max-h-80 space-y-1 overflow-y-auto pr-1">
                                {students.map((student) => (
                                    <label key={student.id} className="flex cursor-pointer items-center gap-3 rounded-xl px-2 py-2 hover:bg-zinc-50">
                                        <input
                                            type="checkbox"
                                            className="size-4 shrink-0 accent-[#171629]"
                                            checked={data.student_ids.includes(student.id)}
                                            onChange={(e) => toggle(student.id, e.target.checked)}
                                        />
                                        <span className="min-w-0">
                                            <span className="block truncate text-sm font-semibold">{student.name}</span>
                                            <span className="block text-[11px] text-zinc-500">{student.roll_no}</span>
                                        </span>
                                    </label>
                                ))}
                            </div>
                        )}
                        {errors.student_ids && <p className="text-xs font-medium text-red-600">{errors.student_ids}</p>}

                        <button type="submit" disabled={processing || data.student_ids.length === 0} className={`${primaryButtonClass} w-full`}>
                            <Send className="size-4" /> Send to {data.student_ids.length} student{data.student_ids.length === 1 ? '' : 's'}
                        </button>
                    </form>
                </Panel>

                <div className="space-y-6 lg:col-span-2">
                    <section>
                        <h2 className="mb-3 text-base font-bold text-[#171629]">Sent requests</h2>
                        <div className="space-y-2.5">
                            {messages.length === 0 ? (
                                <Panel><p className="py-4 text-center text-sm text-zinc-500">No messages sent yet.</p></Panel>
                            ) : (
                                messages.map((message) => (
                                    <Panel key={message.id} className="!px-5 !py-4">
                                        <div className="flex items-center justify-between gap-2">
                                            <p className="text-[11px] font-bold tracking-wide text-zinc-400 uppercase">Admin request</p>
                                            <p className="text-[11px] text-zinc-500">{message.created_at ? shortDate(message.created_at) : ''}</p>
                                        </div>
                                        <p className="mt-1.5 text-sm leading-relaxed">{message.text}</p>
                                        <p className="mt-2 text-[11px] font-semibold text-zinc-500">
                                            To {message.students_count ?? message.students?.length ?? 0} student{(message.students_count ?? 0) === 1 ? '' : 's'}
                                            {message.students && message.students.length > 0 ? ` · ${message.students.map((s) => s.roll_no).join(', ')}` : ''}
                                        </p>
                                    </Panel>
                                ))
                            )}
                        </div>
                    </section>

                    <section>
                        <h2 className="mb-3 flex items-center gap-2 text-base font-bold text-[#171629]">
                            <Inbox className="size-4" /> Student responses
                        </h2>
                        <div className="space-y-2.5">
                            {responses.length === 0 ? (
                                <Panel><p className="py-4 text-center text-sm text-zinc-500">No responses yet.</p></Panel>
                            ) : (
                                responses.map((response) => (
                                    <Panel key={response.student_id} className="!px-5 !py-4">
                                        <p className="text-[11px] font-bold tracking-wide text-zinc-400 uppercase">
                                            {response.student ? `${response.student.name} · ${response.student.roll_no}` : 'Student'}
                                            {response.created_at ? ` · ${shortDate(response.created_at)}` : ''}
                                        </p>
                                        <p className="mt-1.5 text-sm leading-relaxed">{response.response}</p>
                                    </Panel>
                                ))
                            )}
                        </div>
                    </section>
                </div>
            </div>
        </AdminLayout>
    );
}
