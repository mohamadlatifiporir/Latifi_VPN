import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';

const accountCatalogUrl =
    'https://latifi.isfpardaz.ir/net/accounts.php';

Future<List<String>> fetchLatifiAccounts() async {
  final client = HttpClient()
    ..connectionTimeout = const Duration(seconds: 12);
  try {
    final uri = Uri.parse(accountCatalogUrl);
    final request = await client.getUrl(uri).timeout(const Duration(seconds: 12));
    request.followRedirects = false;
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    final response = await request.close().timeout(const Duration(seconds: 12));
    if (response.statusCode != 200) {
      throw const FormatException('Account catalog unavailable');
    }
    final bytes = <int>[];
    await for (final chunk in response.timeout(const Duration(seconds: 12))) {
      if (bytes.length + chunk.length > 256 * 1024) {
        throw const FormatException('Account catalog is too large');
      }
      bytes.addAll(chunk);
    }
    final data = jsonDecode(utf8.decode(bytes));
    if (data is! List) throw const FormatException('Invalid catalog');
    final emails = <String>{};
    for (final item in data) {
      if (item is! Map || item.keys.any((key) =>
          !const ['email', 'label', 'created_at'].contains(key))) {
        throw const FormatException('Unsafe account catalog');
      }
      final email = item['email'];
      if (email is String && email.length <= 254 &&
          RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
        emails.add(email);
      }
    }
    return emails.toList(growable: false);
  } finally {
    client.close(force: true);
  }
}

Future<String?> showLatifiAccountPicker(BuildContext context) =>
    showDialog<String>(
      context: context,
      builder: (_) => const _AccountPicker(),
    );

class _AccountPicker extends StatefulWidget {
  const _AccountPicker();

  @override
  State<_AccountPicker> createState() => _AccountPickerState();
}

class _AccountPickerState extends State<_AccountPicker> {
  late Future<List<String>> _accounts = fetchLatifiAccounts();

  @override
  Widget build(BuildContext context) {
    final fa = Localizations.localeOf(context).languageCode == 'fa';
    return AlertDialog(
      title: Text(fa ? 'انتخاب حساب' : 'Choose an account'),
      content: SizedBox(
        width: 420,
        child: FutureBuilder<List<String>>(
          future: _accounts,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const SizedBox(
                height: 100,
                child: Center(child: CircularProgressIndicator()),
              );
            }
            if (snapshot.hasError) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.cloud_off_rounded, size: 36),
                  const SizedBox(height: 12),
                  Text(fa ? 'دریافت فهرست امن حساب‌ها ممکن نیست.' :
                    'The secure account catalog is unavailable.'),
                  const SizedBox(height: 10),
                  FilledButton.tonalIcon(
                    onPressed: () => setState(() => _accounts = fetchLatifiAccounts()),
                    icon: const Icon(Icons.refresh_rounded),
                    label: Text(fa ? 'تلاش مجدد' : 'Retry'),
                  ),
                ],
              );
            }
            final accounts = snapshot.data ?? const <String>[];
            if (accounts.isEmpty) {
              return Text(fa ? 'حسابی در دسترس نیست.' : 'No accounts available.');
            }
            return ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 360),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: accounts.length,
                separatorBuilder: (_, _) => const SizedBox(height: 6),
                itemBuilder: (context, index) => Card(
                  margin: EdgeInsets.zero,
                  child: ListTile(
                    leading: const Icon(Icons.account_circle_outlined),
                    title: Text(accounts[index], textDirection: TextDirection.ltr),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => Navigator.pop(context, accounts[index]),
                  ),
                ),
              ),
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(fa ? 'بستن' : 'Close'),
        ),
      ],
    );
  }
}
