import 'package:iris_payment/iris_payment.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(const ExampleApp());

class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'iris_payment example',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0B5FA5)),
      ),
      home: const ExamplePage(),
    );
  }
}

class ExamplePage extends StatefulWidget {
  const ExamplePage({super.key});

  @override
  State<ExamplePage> createState() => _ExamplePageState();
}

class _ExamplePageState extends State<ExamplePage> {
  // A valid test AFM. Type another one in the field to see the QR change.
  final _afm = TextEditingController(text: '090000045');

  // A dynamic QR normally comes from your payment gateway.
  final _gatewayQr = IrisData.fromTransactionId(
    '52bb5e73-2ebd-4299-9ccf-e9714b9873fc',
  );

  int? _pngBytes;

  @override
  void dispose() {
    _afm.dispose();
    super.dispose();
  }

  Future<void> _exportPng() async {
    final data = IrisData.tryFromAfm(_afm.text);
    if (data == null) return;
    final bytes = await data.toPngBytes(size: 1024);
    // Save, print or share the bytes here.
    if (!mounted) return;
    setState(() => _pngBytes = bytes.length);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final pngBytes = _pngBytes;

    return Scaffold(
      backgroundColor: colors.surfaceContainerLow,
      appBar: AppBar(
        title: const Text('IRIS Payment'),
        centerTitle: true,
        backgroundColor: colors.surfaceContainerLow,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
            children: [
              // Static QR from the AFM, in a card with Greek labels.
              IrisPaymentCard(
                afm: _afm.text,
                businessName: 'Καφέ Το Στέκι',
                title: 'Πληρωμή με IRIS',
                afmLabel: 'ΑΦΜ',
                scanLabel: 'Σκανάρετε για πληρωμή',
                invalidText: 'Μη έγκυρο ΑΦΜ',
                qrSize: 240,
              ),

              const _SectionTitle('AFM'),
              TextFormField(
                controller: _afm,
                keyboardType: TextInputType.number,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: AfmValidator.formValidator,
                decoration: const InputDecoration(
                  labelText: 'AFM (Tax ID)',
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => setState(() => _pngBytes = null),
              ),

              const _SectionTitle('Plain QR code'),
              Center(child: IrisQrCode(afm: _afm.text, size: 200)),
              const SizedBox(height: 16),
              Center(
                child: FilledButton.icon(
                  onPressed: _exportPng,
                  icon: const Icon(Icons.download),
                  label: const Text('Export PNG'),
                ),
              ),
              if (pngBytes != null) ...[
                const SizedBox(height: 8),
                Text('PNG ready, $pngBytes bytes', textAlign: TextAlign.center),
              ],

              const _SectionTitle('Dynamic QR from a transaction id'),
              IrisPaymentCard(
                data: _gatewayQr,
                businessName: 'Το Στέκι e-shop',
                qrSize: 200,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 32, bottom: 12),
      child: Text(
        text,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
