use std::hash::{Hash, Hasher};

#[no_mangle]
pub extern "C" fn rust_hash(input: *const u8, len: usize) -> u64 {
    if input.is_null() {
        return 0;
    }
    let bytes = unsafe { std::slice::from_raw_parts(input, len) };
    let mut hasher = std::collections::hash_map::DefaultHasher::new();
    bytes.hash(&mut hasher);
    hasher.finish()
}
