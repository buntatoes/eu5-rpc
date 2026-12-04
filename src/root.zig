// SPDX-License-Identifier: GPL-3.0-only
const std = @import("std");

pub const toml = @import("toml.zig");
pub const config = @import("config.zig");
pub const logger = @import("logger.zig");
pub const game_state = @import("game_state.zig");
pub const country_lookup = @import("country_lookup.zig");
pub const save_inspector = @import("save_inspector.zig");
pub const eu5_files = @import("eu5_files.zig");
pub const process = @import("process.zig");
pub const steam_rp = @import("steam_rp.zig");
pub const log_watcher = @import("log_watcher.zig");
pub const discord_ipc = @import("discord_ipc.zig");
pub const updater = @import("updater.zig");
pub const tray = @import("tray.zig");

pub const VERSION = "4.1.1RC";
// Official public Discord detectable-application ID for Europa Universalis V (not user-specific).
pub const DEFAULT_DISCORD_APP_ID = "1435327845051400292";
pub const EU5_STEAM_APP_ID = "3450310";
pub const DEFAULT_LARGE_IMAGE_URL = "https://raw.githubusercontent.com/buntatoes/eu5-rpc/main/assets/icon.png";
pub const GITHUB_RELEASES_LATEST_URL = "https://github.com/buntatoes/eu5-rpc/releases/latest";

pub fn bufPrintZ(buf: []u8, comptime fmt: []const u8, args: anytype) error{NoSpaceLeft}![:0]u8 {
    if (buf.len == 0) return error.NoSpaceLeft;
    const s = std.fmt.bufPrint(buf[0 .. buf.len - 1], fmt, args) catch return error.NoSpaceLeft;
    buf[s.len] = 0;
    return buf[0..s.len :0];
}

/// Copies valid UTF-8 codepoints (excluding NUL) from `src` into `dst`, truncating only on codepoint boundaries.
pub fn copySanitizedUtf8(dst: []u8, src: []const u8) usize {
    var i: usize = 0;
    var pos: usize = 0;
    while (i < src.len) {
        const b = src[i];
        if (b == 0) {
            i += 1;
            continue;
        }
        const seq_len = std.unicode.utf8ByteSequenceLength(b) catch {
            i += 1;
            continue;
        };
        if (i + seq_len > src.len) break;
        _ = std.unicode.utf8Decode(src[i .. i + seq_len]) catch {
            i += 1;
            continue;
        };
        if (pos + seq_len > dst.len) break;
        @memcpy(dst[pos .. pos + seq_len], src[i .. i + seq_len]);
        pos += seq_len;
        i += seq_len;
    }
    return pos;
}

/// Copies sanitized UTF-8 into `dst` with a trailing NUL byte.
pub fn copySanitizedUtf8Z(dst: []u8, src: []const u8) [:0]u8 {
    std.debug.assert(dst.len > 0);
    const n = copySanitizedUtf8(dst[0 .. dst.len - 1], src);
    dst[n] = 0;
    return dst[0..n :0];
}

test "copySanitizedUtf8 preserves UTF-8 codepoint boundaries and strips invalid bytes" {
    // 3-byte Japanese characters ("日本語" = 9 bytes): truncating to 5 bytes keeps only 1st char (3 bytes)
    var out5: [5]u8 = undefined;
    const n1 = copySanitizedUtf8(&out5, "日本語");
    try std.testing.expectEqual(@as(usize, 3), n1);
    try std.testing.expect(std.unicode.utf8ValidateSlice(out5[0..n1]));
    try std.testing.expectEqualStrings("日", out5[0..n1]);

    // Invalid UTF-8 bytes and embedded NUL are stripped cleanly
    var out32: [32]u8 = undefined;
    const dirty = "Kyiv\x00\xFF\xFE \xC3\xA9\x80!";
    const n2 = copySanitizedUtf8(&out32, dirty);
    try std.testing.expect(std.unicode.utf8ValidateSlice(out32[0..n2]));
    try std.testing.expectEqualStrings("Kyiv é!", out32[0..n2]);
}

test {
    _ = toml;
    _ = config;
    _ = logger;
    _ = game_state;
    _ = country_lookup;
    _ = save_inspector;
    _ = eu5_files;
    _ = process;
    _ = steam_rp;
    _ = log_watcher;
    _ = discord_ipc;
    _ = updater;
    _ = tray;
}
