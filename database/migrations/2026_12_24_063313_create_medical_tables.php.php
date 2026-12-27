<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('consultations', function (Blueprint $table) {
            $table->id();
            $table->foreignId('appointment_id')->unique()->constrained();
            $table->string('room_id', 100)->unique();
            $table->dateTime('started_at')->nullable();
            $table->dateTime('ended_at')->nullable();
            // The model will encrypt notes and diagnosis.
            $table->text('notes')->nullable();
            $table->text('diagnosis')->nullable();
            $table->text('advice')->nullable();
            $table->timestamps();
        });

        Schema::create('messages', function (Blueprint $table) {
            $table->id();
            $table->foreignId('appointment_id')->constrained();
            $table->foreignId('sender_id')->constrained('users');
            $table->text('body')->nullable();
            $table->string('attachment_path')->nullable();
            $table->dateTime('read_at')->nullable();
            $table->timestamps();
        });

        Schema::create('medicines', function (Blueprint $table) {
            $table->id();
            $table->string('brand_name')->index();
            $table->string('generic_name')->index();
            $table->string('strength', 50);
            $table->string('form', 50);
            $table->timestamps();
        });

        Schema::create('prescriptions', function (Blueprint $table) {
            $table->id();
            $table->foreignId('consultation_id')->constrained();
            $table->unsignedSmallInteger('version')->default(1);
            $table->string('verify_code', 64)->unique();
            $table->enum('status', ['active', 'replaced'])->default('active');
            $table->dateTime('issued_at');
            $table->timestamps();
            $table->unique(['consultation_id', 'version']);
        });

        Schema::create('prescription_items', function (Blueprint $table) {
            $table->id();
            $table->foreignId('prescription_id')->constrained();
            $table->foreignId('medicine_id')->constrained();
            $table->string('dose', 100);
            $table->string('frequency', 50);
            $table->unsignedSmallInteger('duration_days');
            $table->string('instructions')->nullable();
            $table->timestamps();
        });

        Schema::create('patient_allergies', function (Blueprint $table) {
            $table->id();
            $table->foreignId('patient_profile_id')->constrained();
            $table->string('substance');
            $table->string('reaction')->nullable();
            $table->timestamps();
        });

        Schema::create('vitals', function (Blueprint $table) {
            $table->id();
            $table->foreignId('patient_profile_id')->constrained();
            $table->enum('type', ['blood_pressure', 'glucose', 'weight', 'temperature']);
            $table->string('value', 50);
            $table->string('unit', 20);
            $table->dateTime('recorded_at');
            $table->timestamps();
        });

        Schema::create('medical_files', function (Blueprint $table) {
            $table->id();
            $table->foreignId('patient_profile_id')->constrained();
            $table->foreignId('appointment_id')->nullable()->constrained();
            $table->foreignId('uploaded_by')->constrained('users');
            $table->enum('type', ['lab_report', 'imaging', 'prescription', 'other']);
            $table->string('file_path');
            $table->timestamps();
        });

        Schema::create('record_consents', function (Blueprint $table) {
            $table->id();
            $table->foreignId('patient_profile_id')->constrained();
            $table->foreignId('doctor_id')->constrained('doctor_profiles');
            $table->foreignId('appointment_id')->nullable()->constrained();
            $table->dateTime('expires_at');
            $table->dateTime('revoked_at')->nullable();
            $table->timestamps();
        });

        Schema::create('access_logs', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained();
            $table->foreignId('patient_profile_id')->constrained();
            $table->string('action', 50);
            $table->string('ip_address', 45);
            $table->timestamps();
        });

        Schema::create('emergency_cards', function (Blueprint $table) {
            $table->id();
            $table->foreignId('patient_profile_id')->unique()->constrained();
            $table->string('public_code', 64)->unique();
            $table->json('visible_fields');
            $table->string('contact_name');
            $table->string('contact_phone', 20);
            $table->boolean('is_active')->default(false);
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('emergency_cards');
        Schema::dropIfExists('access_logs');
        Schema::dropIfExists('record_consents');
        Schema::dropIfExists('medical_files');
        Schema::dropIfExists('vitals');
        Schema::dropIfExists('patient_allergies');
        Schema::dropIfExists('prescription_items');
        Schema::dropIfExists('prescriptions');
        Schema::dropIfExists('medicines');
        Schema::dropIfExists('messages');
        Schema::dropIfExists('consultations');
    }
};