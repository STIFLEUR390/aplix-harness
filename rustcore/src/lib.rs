#[no_mangle]
pub extern "C" fn rust_add(a: i32, b: i32) -> i32 {
    a + b
}

#[no_mangle]
pub extern "C" fn rust_greet(buf: *mut u8, cap: usize) -> usize {
    let msg = b"hello from rust\n";
    let n = msg.len().min(cap);
    unsafe { std::ptr::copy_nonoverlapping(msg.as_ptr(), buf, n); }
    n
}

mod http;
mod http_post;
mod crypto;
