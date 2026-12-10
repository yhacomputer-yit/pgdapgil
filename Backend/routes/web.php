<?php

use App\Http\Controllers\Admin\BroadcastController;
use App\Http\Controllers\Admin\DashboardController;
use App\Http\Controllers\Admin\EntryController;
use App\Http\Controllers\Admin\GroupController;
use App\Http\Controllers\Admin\ReportController;
use App\Http\Controllers\Admin\StudentController;
use Illuminate\Support\Facades\Route;

Route::get('/', function () {
    return redirect()->route('admin.dashboard');
});

Route::middleware(['auth', 'admin'])->prefix('admin')->name('admin.')->group(function () {
    Route::get('dashboard', DashboardController::class)->name('dashboard');

    Route::resource('students', StudentController::class)->only(['index', 'store', 'update', 'destroy']);

    Route::resource('groups', GroupController::class)->only(['index', 'store', 'update', 'destroy']);

    Route::get('entries', [EntryController::class, 'index'])->name('entries');
    Route::post('entries/income', [EntryController::class, 'storeIncome'])->name('entries.income');
    Route::post('entries/expense', [EntryController::class, 'storeExpense'])->name('entries.expense');

    Route::get('requests', [BroadcastController::class, 'index'])->name('requests');
    Route::post('requests', [BroadcastController::class, 'store'])->name('requests.store');

    Route::get('reports', [ReportController::class, 'index'])->name('reports');
});

require __DIR__.'/auth.php';
