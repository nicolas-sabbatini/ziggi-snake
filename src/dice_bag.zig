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

pub fn unknown_dice(min: isize, max: isize, bonus: isize, amount: usize) isize {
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

pub fn d4(bonus: isize, amount: usize) isize {
    return unknown_dice(1, 4, bonus, amount);
}

pub fn d6(bonus: isize, amount: usize) isize {
    return unknown_dice(1, 6, bonus, amount);
}

pub fn d8(bonus: isize, amount: usize) isize {
    return unknown_dice(1, 8, bonus, amount);
}

pub fn d10(bonus: isize, amount: usize) isize {
    return unknown_dice(1, 10, bonus, amount);
}

pub fn d12(bonus: isize, amount: usize) isize {
    return unknown_dice(1, 12, bonus, amount);
}

pub fn d20(bonus: isize, amount: usize) isize {
    return unknown_dice(1, 20, bonus, amount);
}

pub fn d100(bonus: isize, amount: usize) isize {
    return unknown_dice(1, 100, bonus, amount);
}
