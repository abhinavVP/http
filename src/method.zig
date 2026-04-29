const std = @import("std");
const Map = std.static_string_map;

pub const Method = enum {
    GET,
    POST,
    DELETE,

    pub fn method(input_method: []const u8) !Method{
        return map.get(input_method) orelse return error.UknownMethod;
    }
};

const map = Map.StaticStringMap(Method).initComptime(.{
    .{"GET", Method.GET},
    .{"POST", Method.POST},
    .{"DELETE", Method.DELETE}
});