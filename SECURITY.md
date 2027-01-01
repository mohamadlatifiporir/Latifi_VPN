# Security

Latifi VPN binaries use release-mode Dart obfuscation and separate symbol files. Android enables code and resource shrinking with JNI keep rules. Android automatic backup/transfer of private app data is disabled; general cleartext HTTP is blocked except the local loopback service. Existing signed-update verification remains enabled.

Obfuscation is a best-effort defense, not encryption or a guarantee against reverse engineering. Do not embed private signing keys, user passwords, or privileged API tokens in the client. Configure production signing keys as GitHub Actions secrets, and store diagnostic symbols in a restricted private location, not in public artifacts.

The account catalog must return only non-secret, explicitly authorized display metadata; authentication remains a separate step. Never distribute raw passwords or long-lived tokens via the catalog.

Report a suspected vulnerability privately through the project maintainer. Do not submit passwords, tokens, or account data in a public issue.
