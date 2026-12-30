use std::io::{Read, Write};
use std::net::TcpStream;
use std::time::Duration;

/// Minimal blocking HTTP GET. Writes the response body into `buf` and returns
/// the number of bytes written, or -1 on error.
#[no_mangle]
pub extern "C" fn rust_http_get(
    host: *const u8,
    host_len: usize,
    port: u16,
    path: *const u8,
    path_len: usize,
    buf: *mut u8,
    cap: usize,
) -> i64 {
    if host.is_null() || path.is_null() || buf.is_null() {
        return -1;
    }
    let host = unsafe { std::str::from_utf8_unchecked(std::slice::from_raw_parts(host, host_len)) };
    let path = unsafe { std::str::from_utf8_unchecked(std::slice::from_raw_parts(path, path_len)) };

    let addr = format!("{}:{}", host, port);
    let mut stream = match TcpStream::connect(&addr) {
        Ok(s) => s,
        Err(_) => return -1,
    };
    let _ = stream.set_read_timeout(Some(Duration::from_secs(10)));
    let _ = stream.set_write_timeout(Some(Duration::from_secs(10)));

    let req = format!(
        "GET {} HTTP/1.1\r\nHost: {}\r\nConnection: close\r\nUser-Agent: aplix-harness/0.1\r\n\r\n",
        path, host
    );
    if stream.write_all(req.as_bytes()).is_err() {
        return -1;
    }

    let mut raw = Vec::new();
    let mut tmp = [0u8; 4096];
    loop {
        match stream.read(&mut tmp) {
            Ok(0) => break,
            Ok(n) => raw.extend_from_slice(&tmp[..n]),
            Err(_) => break,
        }
    }

    // Split headers and body.
    let sep = b"\r\n\r\n";
    let body_start = match raw.windows(4).position(|w| w == sep) {
        Some(i) => i + 4,
        None => return -1,
    };
    let body = &raw[body_start..];
    let n = body.len().min(cap);
    unsafe { std::ptr::copy_nonoverlapping(body.as_ptr(), buf, n) };
    n as i64
}
