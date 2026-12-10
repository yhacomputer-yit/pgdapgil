<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('students', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->nullable()->constrained('users')->nullOnDelete();
            $table->string('name', 100);
            $table->string('roll_no', 20)->unique();
            $table->decimal('balance', 12, 2)->default(0);
            $table->decimal('paid', 12, 2)->default(0);
            $table->timestamp('created_at')->useCurrent();
        });

        Schema::create('incomes', function (Blueprint $table) {
            $table->id();
            $table->foreignId('student_id')->constrained('students')->cascadeOnDelete();
            $table->date('date');
            $table->decimal('amount', 12, 2);
            $table->string('description');
            $table->timestamp('created_at')->useCurrent();
            $table->index(['student_id', 'date']);
        });

        Schema::create('expenses', function (Blueprint $table) {
            $table->id();
            $table->date('date');
            $table->decimal('amount', 12, 2);
            $table->string('description');
            $table->string('voucher_image')->nullable();
            $table->timestamp('created_at')->useCurrent();
            $table->index('date');
        });

        Schema::create('groups', function (Blueprint $table) {
            $table->id();
            $table->string('name', 100);
            $table->timestamp('created_at')->useCurrent();
        });

        Schema::create('group_members', function (Blueprint $table) {
            $table->foreignId('group_id')->constrained('groups')->cascadeOnDelete();
            $table->foreignId('student_id')->constrained('students')->cascadeOnDelete();
            $table->primary(['group_id', 'student_id']);
        });

        Schema::create('messages', function (Blueprint $table) {
            $table->id();
            $table->text('text');
            $table->timestamp('created_at')->useCurrent();
        });

        Schema::create('message_recipients', function (Blueprint $table) {
            $table->foreignId('message_id')->constrained('messages')->cascadeOnDelete();
            $table->foreignId('student_id')->constrained('students')->cascadeOnDelete();
            $table->primary(['message_id', 'student_id']);
        });

        Schema::create('student_responses', function (Blueprint $table) {
            $table->foreignId('student_id')->primary()->constrained('students')->cascadeOnDelete();
            $table->text('response');
            $table->timestamp('created_at')->useCurrent();
        });

        Schema::create('api_tokens', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained('users')->cascadeOnDelete();
            $table->string('token', 64)->unique();
            $table->dateTime('expires_at');
            $table->timestamp('created_at')->useCurrent();
            $table->index('token');
        });

        Schema::create('monthly_statements', function (Blueprint $table) {
            $table->id();
            $table->unsignedSmallInteger('year');
            $table->unsignedTinyInteger('month');
            $table->decimal('income_amount', 12, 2)->default(0);
            $table->decimal('expense_amount', 12, 2)->default(0);
            $table->decimal('balance', 12, 2)->default(0);
            $table->decimal('total_remaining', 12, 2)->default(0);
            $table->unique(['year', 'month']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('monthly_statements');
        Schema::dropIfExists('api_tokens');
        Schema::dropIfExists('student_responses');
        Schema::dropIfExists('message_recipients');
        Schema::dropIfExists('messages');
        Schema::dropIfExists('group_members');
        Schema::dropIfExists('groups');
        Schema::dropIfExists('expenses');
        Schema::dropIfExists('incomes');
        Schema::dropIfExists('students');
    }
};
