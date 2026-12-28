<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('profiles', function (Blueprint $table) {
            $table->id();
            $table->string('firebase_uid', 128)->unique();
            $table->string('name', 50)->nullable();
            $table->string('avatar', 20)->default('shield');
            $table->unsignedTinyInteger('quiz_best')->nullable();
            $table->timestamps();
        });

        // Outcomes only. The checked text is never stored here.
        Schema::create('scans', function (Blueprint $table) {
            $table->id();
            $table->string('firebase_uid', 128);
            $table->string('history_id', 128)->nullable();
            $table->string('source', 10);
            $table->string('verdict', 20);
            $table->unsignedTinyInteger('score');
            $table->string('scam_type', 30);
            $table->boolean('partial');
            $table->boolean('was_correct')->nullable();
            $table->timestamps();
            $table->index(['firebase_uid', 'history_id']);
            $table->index('created_at');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('scans');
        Schema::dropIfExists('profiles');
    }
};
