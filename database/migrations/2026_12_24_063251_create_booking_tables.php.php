<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('doctor_schedules', function (Blueprint $table) {
            $table->id();
            $table->foreignId('doctor_id')->constrained('doctor_profiles');
            // 0 is Sunday and 6 is Saturday.
            $table->unsignedTinyInteger('weekday');
            $table->time('start_time');
            $table->time('end_time');
            $table->unsignedSmallInteger('slot_minutes')->default(15);
            $table->timestamps();
        });

        Schema::create('schedule_exceptions', function (Blueprint $table) {
            $table->id();
            $table->foreignId('doctor_id')->constrained('doctor_profiles');
            $table->date('date');
            $table->enum('type', ['leave', 'extra']);
            $table->time('start_time')->nullable();
            $table->time('end_time')->nullable();
            $table->timestamps();
        });

        Schema::create('slots', function (Blueprint $table) {
            $table->id();
            $table->foreignId('doctor_id')->constrained('doctor_profiles');
            $table->dateTime('starts_at');
            $table->dateTime('ends_at');
            $table->enum('status', ['open', 'held', 'booked', 'blocked'])->default('open');
            $table->dateTime('held_until')->nullable();
            $table->timestamps();
            $table->unique(['doctor_id', 'starts_at']);
            $table->index(['status', 'held_until']);
        });

        Schema::create('appointments', function (Blueprint $table) {
            $table->id();
            $table->foreignId('patient_profile_id')->constrained();
            $table->foreignId('doctor_id')->constrained('doctor_profiles');
            $table->foreignId('slot_id')->constrained();
            $table->foreignId('booked_by_user_id')->constrained('users');
            $table->foreignId('parent_appointment_id')->nullable()->constrained('appointments');
            $table->enum('type', ['new', 'followup'])->default('new');
            $table->enum('status', [
                'pending_payment', 'confirmed', 'in_progress', 'completed',
                'cancelled', 'expired', 'patient_no_show', 'doctor_no_show',
            ])->default('pending_payment')->index();
            $table->unsignedInteger('fee_snapshot');
            $table->unsignedTinyInteger('commission_percent')->default(15);
            $table->unsignedTinyInteger('reschedule_count')->default(0);
            $table->timestamps();
        });

        Schema::create('appointment_status_logs', function (Blueprint $table) {
            $table->id();
            $table->foreignId('appointment_id')->constrained();
            $table->string('from_status', 30)->nullable();
            $table->string('to_status', 30);
            $table->foreignId('changed_by')->nullable()->constrained('users');
            $table->string('reason')->nullable();
            $table->timestamps();
        });

        Schema::create('appointment_intakes', function (Blueprint $table) {
            $table->id();
            $table->foreignId('appointment_id')->unique()->constrained();
            $table->text('symptoms');
            $table->string('duration', 100);
            $table->text('current_medicines')->nullable();
            $table->timestamps();
        });

        Schema::create('payments', function (Blueprint $table) {
            $table->id();
            $table->foreignId('appointment_id')->constrained();
            $table->string('gateway', 50);
            $table->string('transaction_id')->unique();
            $table->unsignedInteger('amount');
            $table->enum('status', ['initiated', 'paid', 'failed'])->default('initiated');
            $table->dateTime('verified_at')->nullable();
            $table->json('gateway_response')->nullable();
            $table->timestamps();
        });

        Schema::create('refunds', function (Blueprint $table) {
            $table->id();
            $table->foreignId('payment_id')->constrained();
            $table->unsignedInteger('amount');
            $table->string('reason');
            $table->enum('status', ['requested', 'processed', 'failed'])->default('requested');
            $table->foreignId('processed_by')->nullable()->constrained('users');
            $table->timestamps();
        });

        Schema::create('reviews', function (Blueprint $table) {
            $table->id();
            $table->foreignId('appointment_id')->unique()->constrained();
            $table->unsignedTinyInteger('rating');
            $table->text('comment')->nullable();
            $table->boolean('is_visible')->default(true);
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('reviews');
        Schema::dropIfExists('refunds');
        Schema::dropIfExists('payments');
        Schema::dropIfExists('appointment_intakes');
        Schema::dropIfExists('appointment_status_logs');
        Schema::dropIfExists('appointments');
        Schema::dropIfExists('slots');
        Schema::dropIfExists('schedule_exceptions');
        Schema::dropIfExists('doctor_schedules');
    }
};