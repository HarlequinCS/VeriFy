<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('scam_patterns', function (Blueprint $table) {
            $table->id();
            $table->string('code', 50)->unique();
            $table->text('regex');
            $table->smallInteger('weight');
            $table->string('reason');
            $table->timestamps();
        });

        Schema::create('reports', function (Blueprint $table) {
            $table->id();
            $table->string('firebase_uid', 128);
            $table->string('scam_type', 30);
            $table->text('content');
            $table->char('content_hash', 64);
            $table->string('domain')->nullable()->index();
            $table->timestamps();
            $table->unique(['firebase_uid', 'content_hash']);
            $table->index('created_at');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('reports');
        Schema::dropIfExists('scam_patterns');
    }
};
