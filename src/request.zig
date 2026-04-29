const std = @import("std");
const net = std.Io.net;
const Method = @import("method.zig").Method;

const Request = struct {
    method: Method,
    uri: []const u8,
    version: []const u8,

    fn init(method: Method, uri: []const u8, version: []const u8) Request{
        return Request{
            .method = method,
            .uri = uri,
            .version = version
        };
    }

    pub fn respond(self: Request, io: std.Io, conn: std.Io.net.Stream) !void {
        var resp_buffer :[1024]u8 = undefined;
        var resp_writer = conn.writer(io, &resp_buffer);
        const writer = &resp_writer.interface;

        const message = if (self.method == .GET and std.mem.eql(u8, self.uri, "/"))
            "HTTP/1.1 200 OK\nContent-Length: 43"
            ++ "\nContent-Type: text/html\n"
            ++ "Connection: Closed\n\n<html><body>"
            ++ "<h1>siuuu</h1></body></html>"
        else 
            "HTTP/1.1 404 Not Found\nContent-Length: 50"
            ++ "\nContent-Type: text/html\n"
            ++ "Connection: Closed\n\n<html><body>"
            ++ "<h1>File not found!</h1></body></html>";

        _ = try writer.write(message);
        try writer.flush();
    }
};


pub fn parse_request_top_level(input: []const u8) !Request{
    const nline = std.mem.find(u8, input, "\n") orelse return error.InvalidRequest;
    var it = std.mem.splitScalar(u8, input[0..nline], ' ');

    const method = try Method.method(it.next().?);
    const uri = it.next().?;
    const version = it.next().?;

    const req = Request.init(method, uri, version);

    return req;
}   
pub fn read_request(io: std.Io, conn: net.Stream, buffer: []u8) !void{
    var recv_buffer: [1024]u8 = undefined;
    var recv_reader = conn.reader(io, &recv_buffer);
    const reader = &recv_reader.interface;
    var si: usize = 0;
    for (0..5) |_| {
        const n = try read_line(reader, buffer, si);
        si += n;
    }
}

fn read_line(reader: *std.Io.Reader, buffer: []u8, si: usize) !usize{
    const line = try reader.takeDelimiterInclusive('\n');
    @memcpy(buffer[si..(si+line.len)], line[0..]);

    return line.len;
}