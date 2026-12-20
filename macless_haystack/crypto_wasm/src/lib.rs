use aes::Aes128;
use aes_gcm::{
    aead::{Aead, KeyInit},
    AesGcm, Nonce,
};
use p224::{ecdh::diffie_hellman, PublicKey, SecretKey};
use sha2::{Digest, Sha256};
use std::{ptr, slice};
use typenum::U16;

const REPORT_PAYLOAD_LENGTH: usize = 88;
const PRIVATE_KEY_LENGTH: usize = 28;
const DECRYPTED_PAYLOAD_LENGTH: usize = 10;

type Aes128GcmWith16ByteNonce = AesGcm<Aes128, U16>;

const INVALID_INPUT: i32 = 1;
const INVALID_PRIVATE_KEY: i32 = 2;
const INVALID_EPHEMERAL_KEY: i32 = 3;
const DECRYPTION_FAILED: i32 = 4;

#[no_mangle]
pub extern "C" fn alloc_buffer(length: usize) -> *mut u8 {
    Box::into_raw(vec![0_u8; length].into_boxed_slice()) as *mut u8
}

#[no_mangle]
pub unsafe extern "C" fn free_buffer(pointer: *mut u8, length: usize) {
    if !pointer.is_null() {
        drop(Box::from_raw(ptr::slice_from_raw_parts_mut(
            pointer, length,
        )));
    }
}

#[no_mangle]
pub unsafe extern "C" fn decrypt_report(
    private_key_pointer: *const u8,
    private_key_length: usize,
    payload_pointer: *const u8,
    payload_length: usize,
    output_pointer: *mut u8,
    output_length: usize,
) -> i32 {
    if private_key_pointer.is_null()
        || payload_pointer.is_null()
        || output_pointer.is_null()
        || private_key_length != PRIVATE_KEY_LENGTH
        || payload_length != REPORT_PAYLOAD_LENGTH
        || output_length < DECRYPTED_PAYLOAD_LENGTH
    {
        return INVALID_INPUT;
    }

    let private_key = slice::from_raw_parts(private_key_pointer, private_key_length);
    let payload = slice::from_raw_parts(payload_pointer, payload_length);

    match decrypt(private_key, payload) {
        Ok(plaintext) => {
            ptr::copy_nonoverlapping(plaintext.as_ptr(), output_pointer, DECRYPTED_PAYLOAD_LENGTH);
            0
        }
        Err(error_code) => error_code,
    }
}

fn decrypt(private_key_bytes: &[u8], payload: &[u8]) -> Result<Vec<u8>, i32> {
    if private_key_bytes.len() != PRIVATE_KEY_LENGTH || payload.len() != REPORT_PAYLOAD_LENGTH {
        return Err(INVALID_INPUT);
    }

    let private_key = SecretKey::from_slice(private_key_bytes).map_err(|_| INVALID_PRIVATE_KEY)?;
    let ephemeral_key_bytes = &payload[5..62];
    let ephemeral_public_key =
        PublicKey::from_sec1_bytes(ephemeral_key_bytes).map_err(|_| INVALID_EPHEMERAL_KEY)?;
    let shared_secret = diffie_hellman(
        private_key.to_nonzero_scalar(),
        ephemeral_public_key.as_affine(),
    );

    let mut hasher = Sha256::new();
    hasher.update(shared_secret.raw_secret_bytes());
    hasher.update(1_u32.to_be_bytes());
    hasher.update(ephemeral_key_bytes);
    let symmetric_key = hasher.finalize();

    let cipher = Aes128GcmWith16ByteNonce::new_from_slice(&symmetric_key[..16])
        .map_err(|_| DECRYPTION_FAILED)?;
    let nonce = Nonce::<U16>::try_from(&symmetric_key[16..]).map_err(|_| DECRYPTION_FAILED)?;
    let mut ciphertext_and_tag = Vec::with_capacity(26);
    ciphertext_and_tag.extend_from_slice(&payload[62..72]);
    ciphertext_and_tag.extend_from_slice(&payload[72..88]);

    cipher
        .decrypt(&nonce, ciphertext_and_tag.as_ref())
        .map_err(|_| DECRYPTION_FAILED)
}

#[cfg(test)]
mod tests {
    use super::*;
    use aes_gcm::aead::Aead;
    use p224::elliptic_curve::sec1::ToEncodedPoint;

    #[test]
    fn decrypts_a_valid_find_my_payload() {
        let private_key_bytes = {
            let mut bytes = [0_u8; PRIVATE_KEY_LENGTH];
            bytes[PRIVATE_KEY_LENGTH - 1] = 1;
            bytes
        };
        let private_key = SecretKey::from_slice(&private_key_bytes).unwrap();
        let ephemeral_secret = {
            let mut bytes = [0_u8; PRIVATE_KEY_LENGTH];
            bytes[PRIVATE_KEY_LENGTH - 1] = 2;
            SecretKey::from_slice(&bytes).unwrap()
        };
        let ephemeral_public_key = ephemeral_secret.public_key();
        let ephemeral_key_bytes = ephemeral_public_key.to_encoded_point(false);
        let shared_secret = diffie_hellman(
            private_key.to_nonzero_scalar(),
            ephemeral_public_key.as_affine(),
        );

        let mut hasher = Sha256::new();
        hasher.update(shared_secret.raw_secret_bytes());
        hasher.update(1_u32.to_be_bytes());
        hasher.update(ephemeral_key_bytes.as_bytes());
        let symmetric_key = hasher.finalize();
        let cipher = Aes128GcmWith16ByteNonce::new_from_slice(&symmetric_key[..16]).unwrap();
        let nonce = Nonce::<U16>::try_from(&symmetric_key[16..]).unwrap();
        let expected_plaintext = [
            0x16, 0x83, 0xfe, 0x68, // 377487976 scaled latitude
            0xb7, 0x0d, 0x53, 0x10, // -1223865584 scaled longitude
            50, 1, // accuracy and status
        ];
        let ciphertext_and_tag = cipher.encrypt(&nonce, expected_plaintext.as_ref()).unwrap();

        let mut payload = [0_u8; REPORT_PAYLOAD_LENGTH];
        payload[4] = 1;
        payload[5..62].copy_from_slice(ephemeral_key_bytes.as_bytes());
        payload[62..72].copy_from_slice(&ciphertext_and_tag[..10]);
        payload[72..88].copy_from_slice(&ciphertext_and_tag[10..]);

        let plaintext = decrypt(&private_key_bytes, &payload).unwrap();
        assert_eq!(plaintext, expected_plaintext);

        payload[REPORT_PAYLOAD_LENGTH - 1] ^= 1;
        assert_eq!(
            decrypt(&private_key_bytes, &payload),
            Err(DECRYPTION_FAILED)
        );
    }
}
