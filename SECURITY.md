# QuietLock Native — security notes

## Scope of this prototype

This is a development prototype, not a security-audited product. It creates an encrypted copy of a selected folder. It does **not** lock, hide, rename, or encrypt the original folder in place. Anyone who can access the original folder can still read it.

Never remove the original data until the future Explorer integration is complete, thoroughly tested, and you have verified independent backups.

## Cryptographic design in this phase

- Argon2id derives a 256-bit master key from the UTF-8 password using a random 16-byte salt (64 MiB memory, 3 iterations, 1 lane).
- HKDF-SHA-256 derives a separate key for the manifest and a separate key for each randomly identified file object.
- AES-256-GCM encrypts the manifest and each file chunk with a 128-bit authentication tag.
- File data is streamed in 1 MiB chunks. Each file object uses a random nonce prefix combined with a monotonically increasing chunk counter.
- Authenticated additional data binds encrypted chunks to the vault identifier, object identifier, chunk counter, and chunk length.
- File/folder names and the directory tree are stored only in the encrypted manifest.
- The password is not written to the vault.
- Key and plaintext buffers are zeroized where supported by the Rust code, but this is not a guarantee that every transient copy or cryptographic-library internal state is erased from process memory.

## Important limitations and risks

- The original selected folder stays plaintext and accessible.
- Restored files are ordinary plaintext files at the destination.
- Windows, applications, backup tools, antivirus, indexing, pagefile, crash dumps, and caches may retain plaintext copies in later workflows.
- The encrypted object lengths reveal approximate file sizes.
- There is no recovery key, password reset, secure deletion, inactivity locking, or Explorer virtual-folder integration.
- The program does not preserve NTFS ACLs, ownership, alternate data streams, sparse allocation, hard-link topology, or every file attribute.
- Reparse points (including symlinks/junctions) are rejected. This avoids following them but means some folders cannot be protected in this phase.
- The file enumeration/encryption sequence is not a filesystem snapshot; close applications that may modify selected files while creating a vault.
- No independent cryptographic review, fuzzing, threat-model review, Windows compatibility test, or installer-signing process has been completed.
- The Win32 password edit is masked on screen, but a Windows process running under the same user may still have broad access to the application's memory. This phase is not designed to defend against malware or an administrator controlling the machine.

## Safe use

1. Use disposable copies first.
2. Keep the original data unchanged.
3. Use a unique passphrase that you can retain safely.
4. Store a second backup of the entire encrypted `.qlvault` folder on separate storage.
5. Test the Verify and Restore operations before trusting any backup.
6. Never assume an encrypted vault is recoverable until a restore test succeeds.

If the password is lost, the data may be permanently unrecoverable.
