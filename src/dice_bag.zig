const std = @import("std");

var prng: std.Random.Xoshiro256 = undefined;
var rng: std.Random = undefined;
var has_been_initialized: bool = false;

pub fn init(
    start_seed: u64,
) void {
    prng = std.Random.DefaultPrng.init(start_seed);
    rng = prng.random();
    has_been_initialized = true;
}

/// Rolls an unknown type of dice a specified number of times.
/// This function simulates rolling a custom dice with a given range and bonus.
/// `Returns` The total sum of all rolls including bonuses.
/// `Panics if the module has not been initialized.`
pub fn unknown_dice(
    ///The minimum possible value of the dice (inclusive).
    min: isize,
    ///The maximum possible value of the dice (inclusive).
    max: isize,
    ///An bonus added to each roll.
    bonus: isize,
    ///The number of dice to roll.
    amount: usize,
) isize {
    if (!has_been_initialized) {
        @panic("The dice bag has not been initialized");
    }
    var total: isize = 0;
    for (0..amount) |_| {
        const rol = rng.intRangeAtMost(isize, min, max);
        total += rol + bonus;
    }
    return total;
}

/// Rolls an `d4` type of dice a specified number of times.
/// This function simulates rolling a custom dice with a given range and bonus.
/// `Returns` The total sum of all rolls including bonuses.
/// `Panics if the module has not been initialized.`
pub fn d4(
    ///An bonus added to each roll.
    bonus: isize,
    ///The number of dice to roll.
    amount: usize,
) isize {
    return unknown_dice(1, 4, bonus, amount);
}

/// Rolls an `d6` type of dice a specified number of times.
/// This function simulates rolling a custom dice with a given range and bonus.
/// `Returns` The total sum of all rolls including bonuses.
/// `Panics if the module has not been initialized.`
pub fn d6(
    ///An bonus added to each roll.
    bonus: isize,
    ///The number of dice to roll.
    amount: usize,
) isize {
    return unknown_dice(1, 6, bonus, amount);
}

/// Rolls an `d8` type of dice a specified number of times.
/// This function simulates rolling a custom dice with a given range and bonus.
/// `Returns` The total sum of all rolls including bonuses.
/// `Panics if the module has not been initialized.`
pub fn d8(
    ///An bonus added to each roll.
    bonus: isize,
    ///The number of dice to roll.
    amount: usize,
) isize {
    return unknown_dice(1, 8, bonus, amount);
}

/// Rolls an `d10` type of dice a specified number of times.
/// This function simulates rolling a custom dice with a given range and bonus.
/// `Returns` The total sum of all rolls including bonuses.
/// `Panics if the module has not been initialized.`
pub fn d10(
    ///An bonus added to each roll.
    bonus: isize,
    ///The number of dice to roll.
    amount: usize,
) isize {
    return unknown_dice(1, 10, bonus, amount);
}

/// Rolls an `d12` type of dice a specified number of times.
/// This function simulates rolling a custom dice with a given range and bonus.
/// `Returns` The total sum of all rolls including bonuses.
/// `Panics if the module has not been initialized.`
pub fn d12(
    ///An bonus added to each roll.
    bonus: isize,
    ///The number of dice to roll.
    amount: usize,
) isize {
    return unknown_dice(1, 12, bonus, amount);
}

/// Rolls an `d20` type of dice a specified number of times.
/// This function simulates rolling a custom dice with a given range and bonus.
/// `Returns` The total sum of all rolls including bonuses.
/// `Panics if the module has not been initialized.`
pub fn d20(
    ///An bonus added to each roll.
    bonus: isize,
    ///The number of dice to roll.
    amount: usize,
) isize {
    return unknown_dice(1, 20, bonus, amount);
}

/// Rolls an `d100` type of dice a specified number of times.
/// This function simulates rolling a custom dice with a given range and bonus.
/// `Returns` The total sum of all rolls including bonuses.
/// `Panics if the module has not been initialized.`
pub fn d100(
    ///An bonus added to each roll.
    bonus: isize,
    ///The number of dice to roll.
    amount: usize,
) isize {
    return unknown_dice(1, 100, bonus, amount);
}

test "Test dice" {
    if (!has_been_initialized) {
        init(0);
    }
    var results = std.mem.zeroes([100]usize);
    for (0..10000) |_| {
        const res = d100(-1, 1);
        results[@intCast(res)] += 1;
    }
    var all_options = true;
    for (0..results.len) |i| {
        all_options = all_options and results[i] > 0;
    }
    try std.testing.expect(all_options);
}
