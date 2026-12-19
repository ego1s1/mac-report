const std = @import("std");
const builtin = @import("builtin");

const c = struct {
    pub const AF_INET: c_int = 2;
    pub const INET_ADDRSTRLEN: usize = 16;
    pub const KERN_SUCCESS: c_int = 0;
    pub const HOST_VM_INFO64: c_int = 4;
    pub const CTL_KERN: c_int = 1;
    pub const KERN_BOOTTIME: c_int = 21;
    pub const USER_PROCESS: i16 = 7;

    pub const timeval = extern struct { tv_sec: c_long, tv_usec: i32 };
    pub const timezone = extern struct { tz_minuteswest: c_int, tz_dsttime: c_int };
    pub const loadavg = extern struct { ldavg: [3]u32, fscale: c_long };
    pub const ifaddrs = extern struct {
        ifa_next: ?*ifaddrs,
        ifa_name: [*:0]u8,
        ifa_flags: c_uint,
        ifa_addr: ?*sockaddr,
        ifa_netmask: ?*sockaddr,
        ifa_dstaddr: ?*sockaddr,
        ifa_data: ?*anyopaque,
    };
    pub const sockaddr = extern struct { sa_len: u8, sa_family: u8, sa_data: [14]u8 };
    pub const in_addr = extern struct { s_addr: u32 };
    pub const sockaddr_in = extern struct { sin_len: u8, sin_family: u8, sin_port: u16, sin_addr: in_addr, sin_zero: [8]u8 };
    pub const passwd = extern struct {
        pw_name: ?[*:0]u8,
        pw_passwd: ?[*:0]u8,
        pw_uid: c_uint,
        pw_gid: c_uint,
        pw_change: c_long,
        pw_class: ?[*:0]u8,
        pw_gecos: ?[*:0]u8,
        pw_dir: ?[*:0]u8,
        pw_shell: ?[*:0]u8,
        pw_expire: c_long,
        pw_fields: c_int,
    };
    pub const struct_statfs = extern struct {
        f_bsize: u32,
        f_iosize: i32,
        f_blocks: u64,
        f_bfree: u64,
        f_bavail: u64,
        f_files: u64,
        f_ffree: u64,
        f_fsid: [2]i32,
        f_owner: u32,
        f_type: u32,
        f_flags: u32,
        f_fssubtype: u32,
        f_fstypename: [16]u8,
        f_mntonname: [1024]u8,
        f_mntfromname: [1024]u8,
        f_flags_ext: u32,
        f_reserved: [7]u32,
    };
    pub const mach_port_t = c_uint;
    pub const vm_size_t = c_ulong;
    pub const natural_t = c_uint;
    pub const mach_msg_type_number_t = natural_t;
    pub const kern_return_t = c_int;
    pub const host_t = mach_port_t;
    pub const host_info64_t = *anyopaque;
    pub const vm_statistics64_data_t = extern struct {
        free_count: natural_t,
        active_count: natural_t,
        inactive_count: natural_t,
        wire_count: natural_t,
        zero_fill_count: u64,
        reactivations: u64,
        pageins: u64,
        pageouts: u64,
        faults: u64,
        cow_faults: u64,
        lookups: u64,
        hits: u64,
        purges: u64,
        purgeable_count: natural_t,
        speculative_count: natural_t,
        decompressions: u64,
        compressions: u64,
        swapins: u64,
        swapouts: u64,
        compressor_page_count: natural_t,
        throttled_count: natural_t,
        external_page_count: natural_t,
        internal_page_count: natural_t,
        total_uncompressed_pages_in_compressor: u64,
    };

    pub const tm = extern struct {
        tm_sec: c_int,
        tm_min: c_int,
        tm_hour: c_int,
        tm_mday: c_int,
        tm_mon: c_int,
        tm_year: c_int,
        tm_wday: c_int,
        tm_yday: c_int,
        tm_isdst: c_int,
        tm_gmtoff: c_long,
        tm_zone: ?[*:0]const u8,
    };
    pub const utmpx = extern struct {
        ut_user: [256]u8,
        ut_id: [4]u8,
        ut_line: [32]u8,
        ut_pid: c_int,
        ut_type: i16,
        ut_tv: timeval,
        ut_host: [256]u8,
        ut_pad: [16]u32,
    };

    pub extern "c" fn sysctlbyname(name: [*:0]const u8, oldp: ?*anyopaque, oldlenp: ?*usize, newp: ?*anyopaque, newlen: usize) c_int;
    pub extern "c" fn sysctl(name: [*]c_int, namelen: c_uint, oldp: ?*anyopaque, oldlenp: ?*usize, newp: ?*anyopaque, newlen: usize) c_int;
    pub extern "c" fn gethostname(name: [*]u8, namelen: usize) c_int;
    pub extern "c" fn getifaddrs(ifap: *?*ifaddrs) c_int;
    pub extern "c" fn freeifaddrs(ifa: ?*ifaddrs) void;
    pub extern "c" fn inet_ntop(af: c_int, src: *const anyopaque, dst: [*]u8, size: u32) ?[*:0]u8;
    pub extern "c" fn getenv(name: [*:0]const u8) ?[*:0]u8;
    pub extern "c" fn getuid() c_uint;
    pub extern "c" fn getpwuid(uid: c_uint) ?*passwd;
    pub extern "c" fn mach_host_self() host_t;
    pub extern "c" fn host_page_size(host: host_t, out_page_size: *vm_size_t) kern_return_t;
    pub extern "c" fn host_statistics64(host: host_t, flavor: c_int, host_info_out: host_info64_t, host_info_outCnt: *mach_msg_type_number_t) kern_return_t;
    pub extern "c" fn statfs(path: [*:0]const u8, buf: *struct_statfs) c_int;
    pub extern "c" fn gettimeofday(tv: *timeval, tz: ?*timezone) c_int;
    pub extern "c" fn localtime(timer: *const c_long) ?*tm;
    pub extern "c" fn setutxent() void;
    pub extern "c" fn endutxent() void;
    pub extern "c" fn getutxent() ?*utmpx;
    pub extern "c" fn popen(command: [*:0]const u8, mode: [*:0]const u8) ?*anyopaque;
    pub extern "c" fn pclose(stream: ?*anyopaque) c_int;
    pub extern "c" fn fgets(s: [*]u8, n: c_int, stream: ?*anyopaque) ?[*]u8;
    pub extern "c" fn write(fd: c_int, buf: [*]const u8, count: usize) isize;
};


const PINK = "\x1b[38;5;213m";
const CYAN = "\x1b[38;5;159m";
const PURPLE = "\x1b[38;5;183m";
const YELLOW = "\x1b[38;5;229m";
const GREEN = "\x1b[38;5;156m";
const BLUE = "\x1b[38;5;117m";
const RESET = "\x1b[0m";
const BOLD = "\x1b[1m";

const JAPANESE_CPU = "しょり";
const JAPANESE_MEM = "きおく";
const JAPANESE_DISK = "きおくいき";
const JAPANESE_TIME = "じこく";

const MIN_NAME_LEN: usize = 5;
const MAX_NAME_LEN: usize = 13;
const MIN_DATA_LEN: usize = 20;
const MAX_DATA_LEN: usize = 32;
const BORDERS_AND_PADDING: usize = 7;

const CpuInfo = struct {
    model: []const u8,
    cores_physical: i32,
    cores_logical: i32,
    load_1: f64,
    load_5: f64,
    load_15: f64,
};

const MemInfo = struct {
    total: u64,
    used: u64,
    percent: f64,
};

const DiskInfo = struct {
    total: u64,
    used: u64,
    percent: f64,
};

const LoginInfo = struct {
    time: []const u8,
    uptime: []const u8,
};

fn getDisplayWidth(str: []const u8) usize {
    var width: usize = 0;
    var i: usize = 0;
    while (i < str.len) {
        const b = str[i];
        if (b == 0x1B) {
                    var j = i + 1;
            if (j < str.len and str[j] == '[') {
                j += 1;
                while (j < str.len) {
                    const ch = str[j];
                    if (ch >= 0x40 and ch <= 0x7E) {
                        i = j + 1;
                        break;
                    }
                    if (ch < 0x20 or ch > 0x3F) break;
                    j += 1;
                } else {
                    i = str.len;
                }
                continue;
            }
            width += 1;
            i += 1;
        } else if ((b & 0x80) == 0) {
            width += 1;
            i += 1;
        } else if ((b & 0xE0) == 0xC0) {
            if (i + 1 < str.len) {
                const b1 = str[i + 1];
                if ((b == 0xC2 and b1 >= 0xA1 and b1 <= 0xAF) or (b == 0xC3 and b1 >= 0x80 and b1 <= 0xBF)) {
                    width += 1;
                } else {
                    width += 2;
                }
            } else {
                width += 2;
            }
            i += 2;
        } else if ((b & 0xF0) == 0xE0) {
            width += 1;
            i += 3;
        } else if ((b & 0xF8) == 0xF0) {
            width += 2;
            i += 4;
        } else {
            width += 1;
            i += 1;
        }
    }
    return width;
}

fn toLowerBuf(buf: []u8, src: []const u8) []const u8 {
    const n = @min(buf.len, src.len);
    for (src[0..n], 0..) |ch, i| {
        buf[i] = std.ascii.toLower(ch);
    }
    return buf[0..n];
}

fn maxLength(strings: []const []const u8) usize {
    var max_len: usize = MIN_DATA_LEN;
    for (strings) |s| {
        const len = getDisplayWidth(s);
        if (len > max_len) max_len = len;
    }
    if (max_len > MAX_DATA_LEN) max_len = MAX_DATA_LEN;
    if (max_len < MIN_DATA_LEN) max_len = MIN_DATA_LEN;
    return max_len;
}

fn formatGiB(buf: []u8, bytes: u64) []const u8 {
    const gib = @as(f64, @floatFromInt(bytes)) / (1024.0 * 1024.0 * 1024.0);
    const v: i64 = @intFromFloat(gib + 0.5);
    return std.fmt.bufPrint(buf, "{d}", .{v}) catch "0";
}

fn formatBytesGB(buf: []u8, bytes: u64) []const u8 {
    const gb = @as(f64, @floatFromInt(bytes)) / (1024.0 * 1024.0 * 1024.0);
    const v: i64 = @intFromFloat(gb + 0.5);
    return std.fmt.bufPrint(buf, "{d}", .{v}) catch "0";
}

fn drawBarGraph(buf: []u8, percent: f64, width: usize) []const u8 {
    var pos: usize = 0;
    const num_blocks: usize = @intFromFloat((percent / 100.0) * @as(f64, @floatFromInt(width)));
    const bar_color = if (percent < 50.0) GREEN else if (percent < 75.0) YELLOW else PINK;
    const append = struct {
        fn f(b: []u8, p: *usize, s: []const u8) void {
            const n = @min(s.len, b.len - p.*);
            if (n == 0) return;
            @memcpy(b[p.* .. p.* + n], s[0..n]);
            p.* += n;
        }
    }.f;
    append(buf, &pos, bar_color);
    for (0..num_blocks) |_| append(buf, &pos, "▰");
    append(buf, &pos, RESET);
    append(buf, &pos, "\x1b[2m");
    for (num_blocks..width) |_| append(buf, &pos, "▱");
    append(buf, &pos, RESET);
    return buf[0..pos];
}

fn writeAll(w: anytype, s: []const u8) void {
    w.writeAll(s);
}

fn printHeader(w: anytype, current_len: usize) void {
    const length = current_len + MAX_NAME_LEN + BORDERS_AND_PADDING;
    writeAll(w, PINK);
    writeAll(w, "╭");
    for (0..length - 2) |_| writeAll(w, "─");
    writeAll(w, "╮");
    writeAll(w, RESET);
    writeAll(w, "\n");
}

fn printCenteredData(w: anytype, text: []const u8, current_len: usize, color: []const u8) void {
    const max_len = current_len + MAX_NAME_LEN - BORDERS_AND_PADDING;
    const total_width: isize = @as(isize, @intCast(max_len)) + 12;
    const text_w: isize = @intCast(getDisplayWidth(text));
    var padding_left: isize = @divTrunc(total_width - text_w, 2);
    var padding_right: isize = total_width - text_w - padding_left;
    if (padding_left < 0) padding_left = 0;
    if (padding_right < 0) padding_right = 0;
    writeAll(w, PURPLE);
    writeAll(w, "│");
    writeAll(w, RESET);
    for (0..@intCast(padding_left)) |_| writeAll(w, " ");
    writeAll(w, color);
    writeAll(w, BOLD);
    writeAll(w, text);
    writeAll(w, RESET);
    for (0..@intCast(padding_right)) |_| writeAll(w, " ");
    writeAll(w, PURPLE);
    writeAll(w, "│");
    writeAll(w, RESET);
    writeAll(w, "\n");
}

fn printDivider(w: anytype, side: []const u8, current_len: usize) void {
    const left_symbol: []const u8 = if (std.mem.eql(u8, side, "top")) "├" else if (std.mem.eql(u8, side, "bottom")) "╰" else "├";
    const right_symbol: []const u8 = if (std.mem.eql(u8, side, "top")) "┤" else if (std.mem.eql(u8, side, "bottom")) "╯" else "┤";
    const length = current_len + MAX_NAME_LEN + BORDERS_AND_PADDING;
    writeAll(w, CYAN);
    writeAll(w, left_symbol);
    for (0..length - 2) |_| writeAll(w, "─");
    writeAll(w, right_symbol);
    writeAll(w, RESET);
    writeAll(w, "\n");
}

fn printData(w: anytype, name_in: []const u8, data_in: []const u8, current_len: usize, color: []const u8, emoji: []const u8) void {
    var name_buf: [64]u8 = undefined;
    var name: []const u8 = name_in;
    if (name_in.len > MAX_NAME_LEN) {
        // truncate roughly (ASCII names in practice)
        const cut = MAX_NAME_LEN - 3;
        @memcpy(name_buf[0..cut], name_in[0..cut]);
        @memcpy(name_buf[cut .. cut + 3], "...");
        name = name_buf[0 .. cut + 3];
    }

    const is_graph = std.mem.indexOf(u8, data_in, "█") != null or
        std.mem.indexOf(u8, data_in, "░") != null or
        std.mem.indexOf(u8, data_in, "▰") != null;

    const name_display_width = getDisplayWidth(name);
    const label_width: usize = MAX_NAME_LEN;
    const name_padding: usize = if (name_display_width < label_width) label_width - name_display_width else 0;

    var japanese_buf: [64]u8 = undefined;
    var japanese_str: []const u8 = "";
    if (emoji.len > 0) {
        japanese_str = std.fmt.bufPrint(&japanese_buf, "{s} ", .{emoji}) catch emoji;
    }
    const japanese_display_width: usize = if (emoji.len > 0) getDisplayWidth(japanese_str) else 0;

    const left_border: usize = 2;
    const right_border: usize = 2;
    const colon: usize = 1;
    const spacing: usize = 2;
    const total_box_width = current_len + MAX_NAME_LEN + BORDERS_AND_PADDING;
    const fixed_elements_width = left_border + name_display_width + colon + name_padding + spacing + japanese_display_width;
    const target_data_width = if (total_box_width > fixed_elements_width + right_border) total_box_width - fixed_elements_width - right_border else 0;
    _ = target_data_width;

    var data: []const u8 = data_in;
    var data_buf: [MAX_DATA_LEN + 8]u8 = undefined;
    if (!is_graph) {
        const data_display_width = getDisplayWidth(data);
        if (data_display_width >= MAX_DATA_LEN) {
            // truncate to MAX_DATA_LEN-4 visible chars (approx by bytes for ASCII)
            var visible: usize = 0;
            var cut_i: usize = 0;
            var i: usize = 0;
            while (i < data.len and visible < MAX_DATA_LEN - 4) {
                const b = data[i];
                const step: usize = if ((b & 0x80) == 0) 1 else if ((b & 0xE0) == 0xC0) 2 else if ((b & 0xF0) == 0xE0) 3 else 4;
                i += step;
                cut_i = i;
                visible += 1;
            }
            @memcpy(data_buf[0..cut_i], data[0..cut_i]);
            @memcpy(data_buf[cut_i .. cut_i + 3], "...");
            data = data_buf[0 .. cut_i + 3];
        }
    }

    const graph_display_width = getDisplayWidth(data);
    const total_content_width = left_border + name_display_width + colon + name_padding + spacing + japanese_display_width + graph_display_width + right_border;
    const data_padding: usize = if (total_content_width < total_box_width) total_box_width - total_content_width else 0;

    writeAll(w, PURPLE);
    writeAll(w, "│ ");
    writeAll(w, RESET);
    writeAll(w, color);
    writeAll(w, BOLD);
    writeAll(w, name);
    writeAll(w, RESET);
    writeAll(w, ":");
    for (0..name_padding) |_| writeAll(w, " ");
    writeAll(w, "  ");
    writeAll(w, japanese_str);
    writeAll(w, data);
    for (0..data_padding) |_| writeAll(w, " ");
    writeAll(w, PURPLE);
    writeAll(w, " │");
    writeAll(w, RESET);
    writeAll(w, "\n");
}

fn sysctlString(name: [*:0]const u8, buf: []u8) []const u8 {
    var size: usize = buf.len;
    if (c.sysctlbyname(name, buf.ptr, &size, null, 0) != 0 or size == 0) return "";
    var n: usize = size;
    if (n > 0 and buf[n - 1] == 0) n -= 1;
    while (n > 0 and (buf[n - 1] == '\n' or buf[n - 1] == '\r')) n -= 1;
    return buf[0..n];
}

fn sysctlU64(name: [*:0]const u8) u64 {
    var val: u64 = 0;
    var size: usize = @sizeOf(u64);
    if (c.sysctlbyname(name, &val, &size, null, 0) != 0) return 0;
    return val;
}

fn sysctlI32(name: [*:0]const u8) i32 {
    var val: i32 = 0;
    var size: usize = @sizeOf(i32);
    if (c.sysctlbyname(name, &val, &size, null, 0) != 0) return 0;
    return val;
}

fn getOSName(buf: []u8) []const u8 {
    // Prefer kern.osproductversion (no subprocess)
    var ver_buf: [64]u8 = undefined;
    const ver = sysctlString("kern.osproductversion", &ver_buf);
    if (ver.len > 0) {
        return std.fmt.bufPrint(buf, "macOS {s}", .{ver}) catch "macOS";
    }
    var type_buf: [64]u8 = undefined;
    var rel_buf: [64]u8 = undefined;
    const os_type = sysctlString("kern.ostype", &type_buf);
    const os_rel = sysctlString("kern.osrelease", &rel_buf);
    if (os_type.len > 0) {
        return std.fmt.bufPrint(buf, "{s} {s}", .{ os_type, os_rel }) catch os_type;
    }
    return "macOS";
}

fn getKernelVersion(buf: []u8) []const u8 {
    const v = sysctlString("kern.version", buf);
    if (v.len == 0) return "unknown";
    if (std.mem.indexOfScalar(u8, v, '\n')) |nl| return v[0..nl];
    return v;
}

fn getHostname(buf: []u8) []const u8 {
    var tmp: [256]u8 = undefined;
    if (c.gethostname(&tmp, tmp.len) != 0) return "unknown";
    const z = std.mem.sliceTo(&tmp, 0);
    const n = @min(z.len, buf.len);
    @memcpy(buf[0..n], z[0..n]);
    return buf[0..n];
}

fn getMachineIP(buf: []u8) []const u8 {
    var ifaddrs_ptr: ?*c.ifaddrs = null;
    if (c.getifaddrs(&ifaddrs_ptr) != 0) return "unknown";
    defer c.freeifaddrs(ifaddrs_ptr);

    var it = ifaddrs_ptr;
    while (it) |ifa| : (it = ifa.*.ifa_next) {
        const addr = ifa.*.ifa_addr orelse continue;
        if (addr.*.sa_family != c.AF_INET) continue;
        const name = std.mem.sliceTo(ifa.*.ifa_name, 0);
        if (std.mem.startsWith(u8, name, "lo")) continue;
        const sin: *const c.sockaddr_in = @ptrCast(@alignCast(addr));
        var ip_str: [c.INET_ADDRSTRLEN]u8 = undefined;
        if (c.inet_ntop(c.AF_INET, &sin.*.sin_addr, &ip_str, c.INET_ADDRSTRLEN) != null) {
            const z = std.mem.sliceTo(&ip_str, 0);
            const n = @min(z.len, buf.len);
            @memcpy(buf[0..n], z[0..n]);
            return buf[0..n];
        }
    }
    return "unknown";
}

fn getClientIP(buf: []u8) []const u8 {
    const ssh = c.getenv("SSH_CLIENT") orelse return "N/A";
    const z = std.mem.sliceTo(ssh, 0);
    if (std.mem.indexOfScalar(u8, z, ' ')) |sp| {
        const n = @min(sp, buf.len);
        @memcpy(buf[0..n], z[0..n]);
        return buf[0..n];
    }
    const n = @min(z.len, buf.len);
    @memcpy(buf[0..n], z[0..n]);
    return buf[0..n];
}

fn getCurrentUser(buf: []u8) []const u8 {
    const pw = c.getpwuid(c.getuid()) orelse return "unknown";
    const name_ptr = pw.pw_name orelse return "unknown";
    const z = std.mem.sliceTo(name_ptr, 0);
    const n = @min(z.len, buf.len);
    @memcpy(buf[0..n], z[0..n]);
    return buf[0..n];
}

fn getCpuInfo() CpuInfo {
    var info: CpuInfo = .{
        .model = "Unknown CPU",
        .cores_physical = 0,
        .cores_logical = 0,
        .load_1 = 0,
        .load_5 = 0,
        .load_15 = 0,
    };

    var model_buf: [256]u8 = undefined;
    var size: usize = model_buf.len;
    if (c.sysctlbyname("machdep.cpu.brand_string", &model_buf, &size, null, 0) == 0 and size > 0) {
        var n = size;
        if (n > 0 and model_buf[n - 1] == 0) n -= 1;
            const S = struct {
            var buf: [256]u8 = undefined;
            var len: usize = 0;
        };
        @memcpy(S.buf[0..n], model_buf[0..n]);
        S.len = n;
        info.model = S.buf[0..S.len];
    }

    info.cores_physical = sysctlI32("hw.physicalcpu");
    info.cores_logical = sysctlI32("hw.logicalcpu");

    var load: c.loadavg = undefined;
    var lsize: usize = @sizeOf(c.loadavg);
    if (c.sysctlbyname("vm.loadavg", &load, &lsize, null, 0) == 0) {
        const fscale: f64 = @floatFromInt(load.fscale);
        info.load_1 = @as(f64, @floatFromInt(load.ldavg[0])) / fscale;
        info.load_5 = @as(f64, @floatFromInt(load.ldavg[1])) / fscale;
        info.load_15 = @as(f64, @floatFromInt(load.ldavg[2])) / fscale;
    }
    return info;
}

fn getMemInfo() MemInfo {
    var info: MemInfo = .{ .total = 0, .used = 0, .percent = 0 };
    var page_size: c.vm_size_t = 0;
    _ = c.host_page_size(c.mach_host_self(), &page_size);

    var vm_stat: c.vm_statistics64_data_t = undefined;
    var count: c.mach_msg_type_number_t = @intCast(@sizeOf(c.vm_statistics64_data_t) / @sizeOf(c.natural_t));
    const kr = c.host_statistics64(c.mach_host_self(), c.HOST_VM_INFO64, @ptrCast(&vm_stat), &count);
    if (kr == c.KERN_SUCCESS) {
        const total_mem = sysctlU64("hw.memsize");
        const used_mem: u64 = (@as(u64, vm_stat.active_count) + @as(u64, vm_stat.wire_count)) * @as(u64, page_size);
        info.total = total_mem;
        info.used = used_mem;
        if (total_mem > 0) {
            info.percent = (@as(f64, @floatFromInt(used_mem)) / @as(f64, @floatFromInt(total_mem))) * 100.0;
        }
    }
    return info;
}

fn getDiskInfo() DiskInfo {
    var info: DiskInfo = .{ .total = 0, .used = 0, .percent = 0 };
    var fs: c.struct_statfs = undefined;
    if (c.statfs("/", &fs) == 0) {
        const bsize: u64 = @intCast(fs.f_bsize);
        const total_bytes: u64 = @as(u64, @intCast(fs.f_blocks)) * bsize;
        const free_bytes: u64 = @as(u64, @intCast(fs.f_bavail)) * bsize;
        const used_bytes = if (total_bytes > free_bytes) total_bytes - free_bytes else 0;
        info.total = total_bytes;
        info.used = used_bytes;
        if (total_bytes > 0) {
            info.percent = (@as(f64, @floatFromInt(used_bytes)) / @as(f64, @floatFromInt(total_bytes))) * 100.0;
        }
    }
    return info;
}

fn fmt2(buf: []u8, v: i64) []const u8 {
    const n: u8 = @intCast(@mod(v, 100));
    buf[0] = '0' + (n / 10);
    buf[1] = '0' + (n % 10);
    return buf[0..2];
}

fn getUptime(buf: []u8) []const u8 {
    var boottime: c.timeval = undefined;
    var size: usize = @sizeOf(c.timeval);
    var mib = [2]c_int{ c.CTL_KERN, c.KERN_BOOTTIME };
    if (c.sysctl(&mib, 2, &boottime, &size, null, 0) != 0) return "N/A";

    var now: c.timeval = undefined;
    _ = c.gettimeofday(&now, null);
    var secs: i64 = @as(i64, now.tv_sec) - @as(i64, boottime.tv_sec);
    if (secs < 0) secs = 0;
    const days: i64 = @divTrunc(secs, 86400);
    const hours: i64 = @divTrunc(@mod(secs, 86400), 3600);
    const mins: i64 = @divTrunc(@mod(secs, 3600), 60);
    var mb: [2]u8 = undefined;
    const mm = fmt2(&mb, mins);

    if (days > 0) {
        if (days == 1) return "1 day";
        return std.fmt.bufPrint(buf, "{d} days", .{days}) catch "N/A";
    }
    return std.fmt.bufPrint(buf, "{d}:{s}", .{ hours, mm }) catch "N/A";
}

fn getLastLoginTime(buf: []u8) []const u8 {
    c.setutxent();
    defer c.endutxent();

    var last_ts: c_long = 0;
    var found = false;
    while (c.getutxent()) |ent| {
        // USER_PROCESS = 7 on macOS
        if (ent.*.ut_type != c.USER_PROCESS) continue;
        const line = std.mem.sliceTo(&ent.*.ut_line, 0);
        if (!std.mem.eql(u8, line, "console")) continue;
        const ts = ent.*.ut_tv.tv_sec;
        if (ts >= last_ts) {
            last_ts = ts;
            found = true;
        }
    }
    if (!found) return "N/A";

    const t: c_long = @intCast(last_ts);
    const lt = c.localtime(&t) orelse return "N/A";
    const tm = lt.*;

    const weekdays = [_][]const u8{ "Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat" };
    const wday_idx: usize = @intCast(@mod(tm.tm_wday, 7));
    const day = weekdays[wday_idx];

    var hour: i32 = @intCast(tm.tm_hour);
    const minute: i32 = @intCast(tm.tm_min);
    const period: []const u8 = if (hour < 12) "AM" else "PM";
    if (hour == 0) {
        hour = 12;
    } else if (hour > 12) {
        hour -= 12;
    }

    var mb: [2]u8 = undefined;
    const mm = fmt2(&mb, @intCast(minute));
    return std.fmt.bufPrint(buf, "{s} {d}:{s} {s}", .{ day, hour, mm, period }) catch "N/A";
}

fn getDNS(out: *[3][]const u8, storage: *[3][128]u8) usize {
    const stream = c.popen("/usr/sbin/scutil --dns 2>/dev/null", "r") orelse {
        out[0] = "N/A";
        return 1;
    };
    defer _ = c.pclose(stream);

    var line_buf: [512]u8 = undefined;
    var count: usize = 0;
    while (count < 3) {
        const got = c.fgets(&line_buf, @intCast(line_buf.len), stream);
        if (got == null) break;
        const line = std.mem.sliceTo(&line_buf, 0);
        if (std.mem.indexOf(u8, line, "nameserver[0]") == null) continue;
        const colon = std.mem.indexOfScalar(u8, line, ':') orelse continue;
        var ip = line[colon + 1 ..];
        while (ip.len > 0 and (ip[0] == ' ' or ip[0] == '\t')) ip = ip[1..];
        while (ip.len > 0 and (ip[ip.len - 1] == '\n' or ip[ip.len - 1] == '\r' or ip[ip.len - 1] == ' ')) ip = ip[0 .. ip.len - 1];
        if (ip.len == 0) continue;
        const n = @min(ip.len, storage[count].len);
        @memcpy(storage[count][0..n], ip[0..n]);
        out[count] = storage[count][0..n];
        count += 1;
    }
    if (count == 0) {
        out[0] = "N/A";
        return 1;
    }
    return count;
}

fn writeStdout(bytes: []const u8) void {
    var off: usize = 0;
    while (off < bytes.len) {
        const rc = c.write(1, bytes.ptr + off, bytes.len - off);
        if (rc <= 0) return;
        off += @intCast(rc);
    }
}

const FixedBuf = struct {
    buf: []u8,
    pos: usize = 0,
    pub fn writeAll(self: *FixedBuf, bytes: []const u8) void {
        const n = @min(bytes.len, self.buf.len - self.pos);
        if (n == 0) return;
        @memcpy(self.buf[self.pos .. self.pos + n], bytes[0..n]);
        self.pos += n;
    }
    pub fn getWritten(self: *const FixedBuf) []const u8 {
        return self.buf[0..self.pos];
    }
};

pub fn main() void {
    var os_buf: [128]u8 = undefined;
    var kernel_buf: [512]u8 = undefined;
    var host_buf: [256]u8 = undefined;
    var ip_buf: [64]u8 = undefined;
    var client_buf: [128]u8 = undefined;
    var user_buf: [128]u8 = undefined;
    var uptime_buf: [64]u8 = undefined;
    var login_buf: [64]u8 = undefined;
    var dns_storage: [3][128]u8 = undefined;
    var dns_ptrs: [3][]const u8 = .{ "N/A", "N/A", "N/A" };

    const dns_count = getDNS(&dns_ptrs, &dns_storage);

    const os_name_raw = getOSName(&os_buf);
    var os_lower_buf: [128]u8 = undefined;
    const os_name = toLowerBuf(&os_lower_buf, os_name_raw);

    var kernel_lower_buf: [512]u8 = undefined;
    const os_kernel = toLowerBuf(&kernel_lower_buf, getKernelVersion(&kernel_buf));

    var host_lower_buf: [256]u8 = undefined;
    const net_hostname = toLowerBuf(&host_lower_buf, getHostname(&host_buf));

    const net_machine_ip = getMachineIP(&ip_buf);

    var client_lower_buf: [128]u8 = undefined;
    const net_client_ip = toLowerBuf(&client_lower_buf, getClientIP(&client_buf));

    var user_lower_buf: [128]u8 = undefined;
    const net_current_user = toLowerBuf(&user_lower_buf, getCurrentUser(&user_buf));

    const cpu = getCpuInfo();
    const mem = getMemInfo();
    const disk = getDiskInfo();

    const login_time_raw = getLastLoginTime(&login_buf);
    var login_lower_buf: [64]u8 = undefined;
    const login_time = toLowerBuf(&login_lower_buf, login_time_raw);
    const uptime = getUptime(&uptime_buf);

    var cpu_cores_buf: [32]u8 = undefined;
    const cpu_cores_str = std.fmt.bufPrint(&cpu_cores_buf, "{d} cores", .{cpu.cores_physical}) catch "0 cores";

    const usage_percent: f64 = if (cpu.cores_logical > 0) (cpu.load_1 / @as(f64, @floatFromInt(cpu.cores_logical))) * 100.0 else 0.0;
    var cpu_usage_buf: [16]u8 = undefined;
    const cpu_usage_str = std.fmt.bufPrint(&cpu_usage_buf, "{d}%", .{@as(i64, @intFromFloat(usage_percent + 0.5))}) catch "0%";

    var mem_used_buf: [16]u8 = undefined;
    var mem_total_buf: [16]u8 = undefined;
    var mem_str_buf: [64]u8 = undefined;
    const mem_usage_str = std.fmt.bufPrint(&mem_str_buf, "{s}/{s} gib [{d}%]", .{
        formatGiB(&mem_used_buf, mem.used),
        formatGiB(&mem_total_buf, mem.total),
        @as(i64, @intFromFloat(mem.percent + 0.5)),
    }) catch "0/0 gib [0%]";

    var disk_used_buf: [16]u8 = undefined;
    var disk_total_buf: [16]u8 = undefined;
    var disk_str_buf: [64]u8 = undefined;
    const disk_usage_str = std.fmt.bufPrint(&disk_str_buf, "{s}/{s} gb [{d}%]", .{
        formatBytesGB(&disk_used_buf, disk.used),
        formatBytesGB(&disk_total_buf, disk.total),
        @as(i64, @intFromFloat(disk.percent + 0.5)),
    }) catch "0/0 gb [0%]";

    var cpu_model_lower_buf: [256]u8 = undefined;
    const cpu_model_lower = toLowerBuf(&cpu_model_lower_buf, cpu.model);

    var out_buf: [16384]u8 = undefined;
    var fbs = FixedBuf{ .buf = &out_buf };
    const w = &fbs;

    const all_strings = [_][]const u8{
        "SYSTEM STATUS REPORT",
        os_name,
        os_kernel,
        net_hostname,
        net_machine_ip,
        net_client_ip,
        net_current_user,
        cpu_model_lower,
        cpu_cores_str,
        "Bare Metal",
        cpu_usage_str,
        mem_usage_str,
        disk_usage_str,
        login_time,
        "N/A",
        uptime,
    };
    const current_len = maxLength(&all_strings);

    var graph_width: usize = current_len;
    if (graph_width > MAX_DATA_LEN - 3) graph_width = MAX_DATA_LEN - 3;

    var cpu1_buf: [1024]u8 = undefined;
    var cpu5_buf: [1024]u8 = undefined;
    var cpu15_buf: [1024]u8 = undefined;
    var mem_graph_buf: [1024]u8 = undefined;
    var disk_graph_buf: [1024]u8 = undefined;

    const load1_pct: f64 = if (cpu.cores_logical > 0) (cpu.load_1 / @as(f64, @floatFromInt(cpu.cores_logical))) * 100.0 else 0.0;
    const load5_pct: f64 = if (cpu.cores_logical > 0) (cpu.load_5 / @as(f64, @floatFromInt(cpu.cores_logical))) * 100.0 else 0.0;
    const load15_pct: f64 = if (cpu.cores_logical > 0) (cpu.load_15 / @as(f64, @floatFromInt(cpu.cores_logical))) * 100.0 else 0.0;

    const cpu_1_graph = drawBarGraph(&cpu1_buf, load1_pct, graph_width);
    const cpu_5_graph = drawBarGraph(&cpu5_buf, load5_pct, graph_width);
    const cpu_15_graph = drawBarGraph(&cpu15_buf, load15_pct, graph_width);
    const mem_graph = drawBarGraph(&mem_graph_buf, mem.percent, graph_width);
    const disk_graph = drawBarGraph(&disk_graph_buf, disk.percent, graph_width);

    printHeader(w, current_len);
    printCenteredData(w, "✧･ﾟ: *✧･ﾟ:* SYSTEM STATUS REPORT *:･ﾟ✧*:･ﾟ✧", current_len, PINK);
    printCenteredData(w, "uwu TR-1000 Machine Report (◕‿◕✿)", current_len, CYAN);
    printDivider(w, "top", current_len);

    printData(w, "os", os_name, current_len, CYAN, "");
    printData(w, "kernel", os_kernel, current_len, CYAN, "");
    printDivider(w, "", current_len);

    printData(w, "hostname", net_hostname, current_len, BLUE, "");
    printData(w, "machine ip", net_machine_ip, current_len, BLUE, "");
    printData(w, "client ip", net_client_ip, current_len, BLUE, "");
    var i: usize = 0;
    while (i < dns_count) : (i += 1) {
        var dns_label_buf: [32]u8 = undefined;
        const dns_label = std.fmt.bufPrint(&dns_label_buf, "dns ip {d}", .{i + 1}) catch "dns ip";
        printData(w, dns_label, dns_ptrs[i], current_len, BLUE, "");
    }
    printData(w, "user", net_current_user, current_len, PURPLE, "");
    printDivider(w, "", current_len);

    printData(w, "processor", cpu_model_lower, current_len, YELLOW, JAPANESE_CPU);
    printData(w, "cores", cpu_cores_str, current_len, YELLOW, "");
    printData(w, "hypervisor", "bare metal", current_len, YELLOW, "");
    printData(w, "cpu usage", cpu_usage_str, current_len, YELLOW, "");
    printData(w, "load 1m", cpu_1_graph, current_len, GREEN, "");
    printData(w, "load 5m", cpu_5_graph, current_len, GREEN, "");
    printData(w, "load 15m", cpu_15_graph, current_len, GREEN, "");
    printDivider(w, "", current_len);

    printData(w, "volume", disk_usage_str, current_len, PINK, JAPANESE_DISK);
    printData(w, "disk usage", disk_graph, current_len, PINK, "");
    printDivider(w, "", current_len);

    printData(w, "memory", mem_usage_str, current_len, PURPLE, JAPANESE_MEM);
    printData(w, "usage", mem_graph, current_len, PURPLE, "");
    printDivider(w, "", current_len);

    printData(w, "last login", login_time, current_len, CYAN, JAPANESE_TIME);
    var uptime_lower_buf: [64]u8 = undefined;
    const uptime_lower = toLowerBuf(&uptime_lower_buf, uptime);
    printData(w, "uptime", uptime_lower, current_len, GREEN, "");

    printDivider(w, "bottom", current_len);

    writeStdout(fbs.getWritten());
}
