<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('patient_profiles', function (Blueprint $table) {
            $table->id();
            $table->foreignId('account_user_id')->constrained('users');
            $table->string('name');
            $table->enum('relation', ['self', 'parent', 'child', 'spouse', 'other'])->default('self');
            $table->date('date_of_birth');
            $table->string('gender', 20);
            $table->string('blood_group', 5)->nullable();
            $table->timestamps();
        });

        Schema::create('doctor_profiles', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->unique()->constrained();
            $table->string('bmdc_no', 50)->unique();
            $table->string('gender', 20)->nullable();
            $table->text('qualifications')->nullable();
            $table->json('languages')->nullable();
            $table->unsignedTinyInteger('experience_years')->default(0);
            // Money is stored in poisha. 50000 means 500 BDT.
            $table->unsignedInteger('fee')->default(0);
            $table->unsignedTinyInteger('followup_days')->default(7);
            $table->enum('verification_status', ['pending', 'approved', 'rejected'])->default('pending')->index();
            $table->text('rejection_reason')->nullable();
            $table->timestamps();
        });

        Schema::create('doctor_documents', function (Blueprint $table) {
            $table->id();
            $table->foreignId('doctor_id')->constrained('doctor_profiles');
            $table->enum('type', ['bmdc_certificate', 'degree', 'identity']);
            $table->string('file_path');
            $table->foreignId('reviewed_by')->nullable()->constrained('users');
            $table->enum('status', ['pending', 'approved', 'rejected'])->default('pending');
            $table->timestamps();
        });

        Schema::create('specialties', function (Blueprint $table) {
            $table->id();
            $table->string('name_en')->unique();
            $table->string('name_bn')->nullable();
            $table->timestamps();
        });

        Schema::create('doctor_specialty', function (Blueprint $table) {
            $table->foreignId('doctor_id')->constrained('doctor_profiles')->cascadeOnDelete();
            $table->foreignId('specialty_id')->constrained()->cascadeOnDelete();
            $table->primary(['doctor_id', 'specialty_id']);
        });

        Schema::create('symptoms', function (Blueprint $table) {
            $table->id();
            $table->string('name_en')->unique();
            $table->string('name_bn')->nullable();
            $table->boolean('is_emergency')->default(false);
            $table->timestamps();
        });

        Schema::create('specialty_symptom', function (Blueprint $table) {
            $table->foreignId('specialty_id')->constrained()->cascadeOnDelete();
            $table->foreignId('symptom_id')->constrained()->cascadeOnDelete();
            $table->unsignedTinyInteger('weight')->default(1);
            $table->primary(['specialty_id', 'symptom_id']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('specialty_symptom');
        Schema::dropIfExists('symptoms');
        Schema::dropIfExists('doctor_specialty');
        Schema::dropIfExists('specialties');
        Schema::dropIfExists('doctor_documents');
        Schema::dropIfExists('doctor_profiles');
        Schema::dropIfExists('patient_profiles');
    }
};