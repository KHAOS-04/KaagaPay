import 'dart:convert';

import 'package:crypto/crypto.dart';

// Turns a password or PIN into a SHA-256 hex string, for example
// "123456" -> "8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92".
// The database only stores this hash, never the real password or PIN.
// To check a login, hash what the user typed and compare the two hashes.
String hashText(String text) {
  return sha256.convert(utf8.encode(text)).toString();
}
