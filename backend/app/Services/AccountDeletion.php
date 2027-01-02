<?php

namespace App\Services;

use App\Models\User;
use Illuminate\Support\Facades\DB;

/**
 * Deletes an account and everything that belongs to it, permanently. Phase 1.8
 * uses it too, when an admin deletes a user.
 *
 * Every table with a parent's or a child's data needs a foreign key with
 * cascadeOnDelete that leads back to users, so that the database deletes its
 * rows here. Its phase adds a test for that.
 */
class AccountDeletion
{
    public function delete(User $user): void
    {
        DB::transaction(function () use ($user) {
            // Sanctum's tokens have no foreign key to users.
            $user->tokens()->delete();
            $user->delete();
        });
    }
}
