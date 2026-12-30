
/// Blocking HTTP POST with an Authorization header and a string body.
/// Writes the response body into `buf` and returns the number of bytes written,
/// or -1 on error.
#[no_mangle]
pub extern "C" fn rust_http_post(
    url: *const u8,
    url_len: usize,
    auth: *const u8,
    auth_len: usize,
    body: *const u8,
    body_len: usize,
    buf: *mut u8,
    cap: usize,
) -> i64 {
    if url.is_null() || body.is_null() || buf.is_null() {
        return -1;
    }
    let url = unsafe { std::str::from_utf8_unchecked(std::slice::from_raw_parts(url, url_len)) };
    let auth = if auth.is_null() || auth_len == 0 {
        ""
    } else {
        unsafe { std::str::from_utf8_unchecked(std::slice::from_raw_parts(auth, auth_len)) }
    };
    let body = unsafe { std::str::from_utf8_unchecked(std::slice::from_raw_parts(body, body_len)) };

    let resp = ureq::post(url)
        .set("Content-Type", "application/json")
        .set("Authorization", auth)
        .send_string(body);

    match resp {
        Ok(r) => {
            let text = r.into_string().unwrap_or_default();
            let bytes = text.as_bytes();
            let n = bytes.len().min(cap);
            unsafe { std::ptr::copy_nonoverlapping(bytes.as_ptr(), buf, n) };
            n as i64
        }
        Err(_) => -1,
    }
}
