---
title: "Hashing and encryption"
lead: SHA-256, Base64, AES, secure random numbers and a salted password hash.
---

## What you will learn

- `MessageDigest` and hexadecimal text,
- `Base64`,
- AES encryption with `Cipher` and `SecretKeySpec`,
- `SecureRandom` and PBKDF2 for passwords.

## The program

{{file:samples/UsingJava/tutorials/ch11_security.ring}}

{{output:samples/UsingJava/tutorials/ch11_security.ring}}

## How it works

A hash always gives the same bytes for the same text and cannot be reversed. Base64 writes bytes as text. AES uses one key to encrypt and decrypt. A password is never stored as is: a *salt* (random bytes) and many iterations of PBKDF2 make it expensive to guess.

## Exercises

1. Hash a file instead of a text.
2. Show that the same text with two different salts gives two hashes.
3. Encrypt and decrypt a longer text.

## Next

[A database](tut-12-database.html)
