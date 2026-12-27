import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import 'analysis_api.dart';
import 'ocr.dart';
import 'results.dart';

typedef ScanLabel = Future<String?> Function(ImageSource source);

const lavender = Color(0xFFE2DAFF);
const sun = Color(0xFFFFD849);
const ivory = Color(0xFFFFF9ED);
const sage = Color(0xFFD7EFCA);
const forest = Color(0xFF174B38);
const rose = Color(0xFFFFCFDA);
const charcoal = Color(0xFF192F29);
const border = Color(0xFFDADDD0);

ThemeData workspaceTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: forest).copyWith(
    primary: forest,
    onPrimary: Colors.white,
    surface: ivory,
    onSurface: charcoal,
    onSurfaceVariant: const Color(0xFF49554E),
    primaryContainer: sage,
    onPrimaryContainer: charcoal,
    tertiaryContainer: rose,
    onTertiaryContainer: charcoal,
    outline: const Color(0xFF6C766D),
    outlineVariant: border,
  );
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: ivory,
  );
  const buttonSize = Size(48, 52);
  const shape = StadiumBorder();
  return base.copyWith(
    textTheme: base.textTheme.copyWith(
      headlineLarge: const TextStyle(
        fontSize: 44,
        fontWeight: FontWeight.w700,
        height: 1.12,
        letterSpacing: -1.4,
      ),
      headlineMedium: const TextStyle(
        fontSize: 29,
        fontWeight: FontWeight.w700,
        height: 1.18,
      ),
      titleLarge: const TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        height: 1.25,
      ),
      titleMedium: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        height: 1.3,
      ),
      bodyLarge: const TextStyle(fontSize: 16, height: 1.55),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: ivory,
      foregroundColor: charcoal,
      surfaceTintColor: Colors.transparent,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: buttonSize,
        shape: shape,
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: buttonSize,
        shape: shape,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(minimumSize: buttonSize, shape: shape),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.all(18),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}

Future<T?> openScreen<T>(BuildContext context, Widget screen) =>
    Navigator.of(context).push<T>(MaterialPageRoute(builder: (_) => screen));

class WorkspacePage extends StatelessWidget {
  const WorkspacePage({
    super.key,
    required this.title,
    required this.children,
    this.wide = false,
    this.home = false,
  });
  final String title;
  final List<Widget> children;
  final bool wide, home;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        home ? 'Cosmetic Analysis' : title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      leading: home
          ? const ExcludeSemantics(
              child: Icon(Icons.spa_outlined, color: forest),
            )
          : null,
      actions: home
          ? [
              IconButton(
                tooltip: 'Uygulama ve analiz yöntemi',
                icon: const Icon(Icons.info_outline),
                onPressed: () => openScreen(context, const AboutScreen()),
              ),
              const SizedBox(width: 12),
            ]
          : null,
    ),
    body: SafeArea(
      top: false,
      child: FocusTraversalGroup(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final padding = constraints.maxWidth < 560 ? 20.0 : 40.0;
            return ListView(
              padding: EdgeInsets.fromLTRB(padding, 18, padding, 36),
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: wide ? 1056 : 720),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: children,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    ),
  );
}

class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.color = Colors.white,
    this.padding = 22,
  });
  final Widget child;
  final Color color;
  final double padding;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.all(padding),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(28),
      border: Border.all(color: color == forest ? forest : border),
    ),
    child: child,
  );
}

class PageHeading extends StatelessWidget {
  const PageHeading(this.title, this.description, {super.key});
  final String title, description;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Semantics(
        header: true,
        child: Text(title, style: Theme.of(context).textTheme.headlineMedium),
      ),
      const SizedBox(height: 10),
      Text(description, style: Theme.of(context).textTheme.bodyLarge),
    ],
  );
}

class StatusPanel extends StatelessWidget {
  const StatusPanel({
    super.key,
    required this.text,
    this.warning = false,
    this.action,
  });
  final String text;
  final bool warning;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Panel(
    color: warning ? rose : sage,
    padding: 16,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          liveRegion: true,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExcludeSemantics(
                child: Icon(warning ? Icons.error_outline : Icons.info_outline),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(text)),
            ],
          ),
        ),
        if (action != null) ...[const SizedBox(height: 8), action!],
      ],
    ),
  );
}

class WorkspaceHome extends StatelessWidget {
  const WorkspaceHome({super.key, required this.analyze, this.scan});
  final AnalyzeLabel analyze;
  final ScanLabel? scan;

  @override
  Widget build(BuildContext context) {
    final mobile =
        scan != null ||
        (!kIsWeb &&
            {
              TargetPlatform.android,
              TargetPlatform.iOS,
            }.contains(defaultTargetPlatform));
    final canScan = kIsWeb || mobile;
    final manual = _EntryCard(
      icon: Icons.edit_note_outlined,
      title: 'Metin tarama',
      description: 'Etiketteki içerikleri yaz veya yapıştır.',
      button: 'İçerik gir',
      open: () => openScreen(context, LabelEditor(analyze: analyze)),
    );
    final camera = _EntryCard(
      icon: Icons.document_scanner_outlined,
      title: 'Görsel tarama',
      description: kIsWeb
          ? 'İçerik listesinin fotoğrafını seç.'
          : mobile
          ? 'Kamerayla çek veya galeriden bir fotoğraf seç.'
          : 'Fotoğraftan metin okuma Android ve iOS’ta kullanılabilir.',
      button: canScan ? 'Tarama seçenekleri' : 'Platform bilgisi',
      open: () => openScreen(
        context,
        ScanScreen(
          analyze: analyze,
          scan: scan ?? (canScan ? readLabelImage : null),
        ),
      ),
    );
    return WorkspacePage(
      title: 'Ana sayfa',
      wide: true,
      home: true,
      children: [
        const SizedBox(height: 10),
        Text(
          'İçinde ne var?',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineLarge!.copyWith(
            color: forest,
            fontStyle: FontStyle.italic,
            fontSize: MediaQuery.sizeOf(context).width < 560 ? 40 : 60,
            letterSpacing: -2,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Bir etiket seç, bileşenleri ve bilimsel kaynaklarını keşfet.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 10),
        const SizedBox(height: 24),
        LayoutBuilder(
          builder: (context, box) {
            if (box.maxWidth < 650 ||
                MediaQuery.textScalerOf(context).scale(16) > 22) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [manual, const SizedBox(height: 14), camera],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: manual),
                const SizedBox(width: 18),
                Expanded(child: camera),
              ],
            );
          },
        ),
        const SizedBox(height: 22),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => openScreen(context, const AboutScreen()),
            icon: const Icon(Icons.article_outlined),
            label: const Text('Analiz nasıl çalışır?'),
          ),
        ),
      ],
    );
  }
}

class _EntryCard extends StatelessWidget {
  const _EntryCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.button,
    required this.open,
  });
  final IconData icon;
  final String title, description, button;
  final VoidCallback open;

  @override
  Widget build(BuildContext context) {
    final photo = icon == Icons.document_scanner_outlined;
    return Material(
      color: photo ? lavender : rose,
      borderRadius: BorderRadius.circular(36),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: open,
        excludeFromSemantics: true,
        canRequestFocus: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            children: [
              SizedBox(
                height: MediaQuery.sizeOf(context).width < 650 ? 108 : 170,
                width: 260,
                child: CustomPaint(painter: _Garden(photo)),
              ),
              Semantics(
                header: true,
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              const SizedBox(height: 6),
              Text(description, textAlign: TextAlign.center),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: open,
                icon: Icon(icon),
                label: Text(button),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Draw the label and camera as small botanical still lifes at any pixel density.
class _Garden extends CustomPainter {
  const _Garden(this.photo);
  final bool photo;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.height / 170;
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(scale);
    final paint = Paint()..strokeCap = StrokeCap.round;
    void oval(double x, double y, double w, double h, Color color) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, y), width: w, height: h),
        paint..color = color,
      );
    }

    void box(
      double x,
      double y,
      double w,
      double h,
      double radius,
      Color color,
    ) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, w, h),
          Radius.circular(radius),
        ),
        paint..color = color,
      );
    }

    void flower(double x, double y, double factor, Color petals) {
      canvas.save();
      canvas.translate(x, y);
      canvas.scale(factor);
      for (int i = 0; i < 8; i++) {
        oval(0, -17, 16, 28, petals);
        canvas.rotate(0.785398);
      }
      oval(0, 0, 24, 24, sun);
      oval(-4, -1, 2, 5, forest);
      oval(4, -1, 2, 5, forest);
      canvas.restore();
    }

    oval(0, 58, 182, 14, forest.withValues(alpha: 0.13));
    for (final side in [-1.0, 1.0]) {
      canvas.save();
      canvas.translate(side * 44, 40);
      canvas.rotate(side * 0.73);
      box(-2, -88, 4, 88, 2, forest);
      for (int i = 0; i < 3; i++) {
        canvas.translate(0, -24);
        for (final sign in [-1.0, 1.0]) {
          canvas.save();
          canvas.rotate(sign * 0.92);
          oval(0, -20, 18, 46, i == 1 ? const Color(0xff529758) : forest);
          canvas.restore();
        }
      }
      canvas.restore();
    }
    canvas.save();
    canvas.rotate(photo ? 0.1 : -0.13);
    if (photo) {
      box(-35, -46, 52, 30, 8, forest);
      box(31, -40, 18, 20, 5, rose);
      box(-68, -32, 136, 86, 20, forest);
      box(-65, -29, 130, 80, 18, sun);
      box(-55, -18, 23, 12, 4, ivory);
      oval(9, 10, 76, 76, forest);
      oval(9, 10, 64, 64, ivory);
      oval(9, 10, 52, 52, forest);
      oval(1, 1, 14, 14, ivory);
      oval(15, 17, 8, 8, lavender);
    } else {
      box(-51, -54, 100, 111, 12, forest);
      box(-48, -51, 94, 105, 10, ivory);
      box(-32, -33, 38, 12, 6, sun);
      for (int i = 0; i < 4; i++) {
        box(-32, -10 + i * 14, i == 3 ? 34 : 60, 4, 2, forest);
      }
      canvas.rotate(0.65);
      box(25, -73, 16, 96, 6, forest);
      box(28, -70, 10, 88, 5, sun);
      box(28, -72, 10, 16, 4, rose);
      oval(33, 24, 7, 14, forest);
    }
    canvas.restore();
    flower(-70, 30, 0.88, photo ? rose : lavender);
    flower(68, -36, 0.68, ivory);
    flower(-59, -52, 0.42, ivory);
  }

  @override
  bool shouldRepaint(_Garden old) => old.photo != photo;
}

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key, required this.analyze, required this.scan});
  final AnalyzeLabel analyze;
  final ScanLabel? scan;

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  bool _reading = false;
  String? _message;
  int _turns = 0;
  bool _crop = false;

  Future<void> _read(ImageSource source) async {
    if (_reading) return;
    setState(() {
      _reading = true;
      _message = null;
    });
    try {
      int? confidence;
      final text = kIsWeb && widget.scan == readLabelImage
          ? await readLabelImage(
              source,
              turns: _turns,
              inset: _crop ? 0.12 : 0,
              onConfidence: (v) => confidence = v,
            )
          : await widget.scan!(source);
      if (!mounted || text == null) return;
      if (text.trim().isEmpty) {
        setState(
          () => _message =
              'Fotoğrafta metin bulunamadı. Daha net bir fotoğraf seçebilir veya metni yazabilirsin.',
        );
        return;
      }
      setState(() => _reading = false);
      await openScreen(
        context,
        LabelEditor(
          analyze: widget.analyze,
          initialText: ingredientSection(text),
          raw: text,
          confidence: confidence,
          fromPhoto: true,
        ),
      );
    } on PlatformException catch (failure) {
      if (!mounted) return;
      setState(
        () => _message =
            {
              'camera_access_denied',
              'camera_access_restricted',
              'photo_access_denied',
              'photo_access_restricted',
            }.contains(failure.code)
            ? 'Kamera veya fotoğraf erişimine izin verilmedi. Cihaz ayarlarını kontrol et veya manuel giriş yap.'
            : 'Fotoğraf okunamadı. Başka bir fotoğraf dene veya manuel giriş yap.',
      );
    } catch (_) {
      if (mounted) {
        setState(
          () => _message =
              'Fotoğraf okunamadı. Başka bir fotoğraf dene veya manuel giriş yap.',
        );
      }
    } finally {
      if (mounted && _reading) setState(() => _reading = false);
    }
  }

  @override
  Widget build(BuildContext context) => WorkspacePage(
    title: 'Etiket tarama',
    children: [
      PageHeading(
        'Fotoğraftan içerik oku',
        widget.scan == null
            ? 'Bu platformda fotoğraftan metin okuma henüz desteklenmiyor.'
            : 'Etiketi iyi ışıkta, yazılar net görünecek şekilde çek veya galeriden bir fotoğraf seç.',
      ),
      const SizedBox(height: 20),
      if (_message case final message?) ...[
        StatusPanel(text: message, warning: true),
        const SizedBox(height: 14),
      ],
      if (_reading) const _Progress('Fotoğraf işleniyor…'),
      if (kIsWeb) ...[
        DropdownButtonFormField<int>(
          initialValue: _turns,
          decoration: const InputDecoration(labelText: 'Saat yönünde döndür'),
          items: [
            for (var i = 0; i < 4; i++)
              DropdownMenuItem(
                value: i,
                child: Text(i == 0 ? 'Otomatik eğim düzeltme' : '${i * 90}°'),
              ),
          ],
          onChanged: _reading ? null : (v) => setState(() => _turns = v ?? 0),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Merkezdeki etiketi kırp'),
          subtitle: const Text(
            'Her kenardan %12 keser. Yazılar kenara yakınsa kapalı tut.',
          ),
          value: _crop,
          onChanged: _reading ? null : (v) => setState(() => _crop = v),
        ),
      ],
      if (widget.scan != null) ...[
        if (!kIsWeb) ...[
          FilledButton.icon(
            onPressed: _reading ? null : () => _read(ImageSource.camera),
            icon: const Icon(Icons.camera_alt_outlined),
            label: const Text('Kamerayı aç'),
          ),
          const SizedBox(height: 10),
        ],
        OutlinedButton.icon(
          onPressed: _reading ? null : () => _read(ImageSource.gallery),
          icon: const Icon(Icons.photo_library_outlined),
          label: Text(kIsWeb ? 'Fotoğraf seç' : 'Galeriden seç'),
        ),
      ],
      TextButton(
        onPressed: _reading
            ? null
            : () => openScreen(context, LabelEditor(analyze: widget.analyze)),
        child: const Text('Manuel giriş yap'),
      ),
    ],
  );
}

String ingredientSection(String text) {
  final start = RegExp(
    r'(?:^|[\s:])(?:[i1lİ]ngred[i1lİ]ents?|[iİ][çc][iİ]ndek[iİ]ler|bileşenler|composition|inci)[ \t]*(?:[:：]|\r?\n| - )\s*',
    caseSensitive: false,
  ).firstMatch(text);
  final body = text.substring(start?.end ?? 0);
  final end = RegExp(
    r'(?:^|[\r\n.;]|[ \t]+(?=[a-zA-ZçğıöşüÇĞİÖŞÜ ]{3,24}[:：]))[ \t]*(?:directions|how to use|usage|warnings?|caution|kullan[ıiI]m|uyarılar?|adres|address|manufacturer|manufactured by|distributed by|üretici|made in|www\.|https?://|net wt|net miktar|benefits|faydaları|dermatologically tested|for external use)\b',
    caseSensitive: false,
  ).firstMatch(body);
  final section = body
      .substring(0, end?.start)
      .trim()
      .replaceFirst(RegExp(r'\.$'), '');
  return section.isEmpty ? text : section;
}

class LabelEditor extends StatefulWidget {
  const LabelEditor({
    super.key,
    required this.analyze,
    this.initialText = '',
    this.raw,
    this.confidence,
    this.fromPhoto = false,
  });
  final AnalyzeLabel analyze;
  final String initialText;
  final String? raw;
  final int? confidence;
  final bool fromPhoto;

  @override
  State<LabelEditor> createState() => _LabelEditorState();
}

class _LabelEditorState extends State<LabelEditor> {
  late final _text = TextEditingController(text: widget.initialText);
  final _form = GlobalKey<FormState>();
  bool _loading = false;
  bool _updated = false;
  AnalysisFailure? _failure;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading || !_form.currentState!.validate()) return;
    final sent = _text.text;
    FocusScope.of(context).unfocus();
    setState(() {
      _loading = true;
      _failure = null;
      _updated = false;
    });
    AnalysisReport report;
    try {
      report = await widget.analyze(sent);
    } catch (failure) {
      if (mounted) {
        setState(() {
          _loading = false;
          _failure = failure is AnalysisFailure
              ? failure
              : AnalysisFailure.response;
        });
      }
      return;
    }
    if (!mounted) return;
    setState(() => _loading = false);
    final changed = await openScreen<String>(
      context,
      ResultsScreen(
        report: report,
        original: sent,
        confidence: widget.confidence,
        fromPhoto: widget.fromPhoto,
      ),
    );
    if (!mounted || changed == null || changed == sent) return;
    _text.text = changed;
    setState(() => _updated = true);
  }

  @override
  Widget build(BuildContext context) => WorkspacePage(
    title: 'İçerik girişi',
    children: [
      PageHeading(
        widget.fromPhoto ? 'Taranan metni kontrol et' : 'İçerik listesini gir',
        widget.fromPhoto
            ? 'Fotoğraftaki listeyle karşılaştır. Eksik veya hatalı adları analizden önce düzelt.'
            : 'İçerikleri etikette gördüğün sırayla yaz. Adları virgül, noktalı virgül veya satır sonu ile ayır.',
      ),
      const SizedBox(height: 20),
      if (widget.confidence case final c?)
        Text('Fotoğrafın OCR güveni: %$c · Yazımı kontrol et.'),
      if (widget.raw != null && widget.raw != widget.initialText)
        TextButton(
          onPressed: _loading ? null : () => _text.text = widget.raw!,
          child: const Text('Ham OCR metnini geri getir'),
        ),
      if (_updated) ...[
        const StatusPanel(
          text:
              'Seçtiğin ad metne eklendi. Listeyi kontrol edip yeniden analiz edebilirsin.',
        ),
        const SizedBox(height: 14),
      ],
      Form(
        key: _form,
        child: TextFormField(
          controller: _text,
          readOnly: _loading,
          minLines: 6,
          maxLines: 10,
          maxLength: 10000,
          maxLengthEnforcement: MaxLengthEnforcement.none,
          textInputAction: TextInputAction.newline,
          decoration: const InputDecoration(
            labelText: 'İçindekiler',
            alignLabelWithHint: true,
            hintText: 'Aqua, Glycerin, …',
          ),
          onChanged: (_) {
            if (_failure != null || _updated) {
              setState(() {
                _failure = null;
                _updated = false;
              });
            }
          },
          validator: (text) {
            if (text == null || text.trim().isEmpty) {
              return 'Analiz için bir içerik listesi gir.';
            }
            if (text.length > 10000) {
              return 'Liste en fazla 10.000 karakter olabilir.';
            }
            return null;
          },
        ),
      ),
      if (_loading) const _Progress('Katalog eşleşmeleri aranıyor…'),
      if (_failure case final failure?) ...[
        StatusPanel(text: _failureMessage(failure), warning: true),
        const SizedBox(height: 12),
      ],
      FilledButton.icon(
        onPressed: _loading ? null : _submit,
        icon: const Icon(Icons.search),
        label: Text(
          _failure != null && _failure != AnalysisFailure.invalidInput
              ? 'Yeniden dene'
              : _updated
              ? 'Yeniden analiz et'
              : 'Analiz et',
        ),
      ),
    ],
  );
}

String _failureMessage(AnalysisFailure failure) => switch (failure) {
  AnalysisFailure.configuration =>
    'Analiz adresi geçersiz. ANALYSIS_API_URL ayarını kontrol et.',
  AnalysisFailure.timeout =>
    'Sunucu zamanında yanıt vermedi. Listeyi koruduk. Yeniden deneyebilirsin.',
  AnalysisFailure.connection =>
    'Analiz servisine bağlanılamadı. Bağlantıyı ve sunucu adresini kontrol et.',
  AnalysisFailure.invalidInput =>
    'Liste okunamadı. En az bir geçerli ad gir ve listeyi 100 içerikle sınırla.',
  AnalysisFailure.server =>
    'Analiz sunucusu şu anda isteği tamamlayamadı. Biraz sonra yeniden dene.',
  AnalysisFailure.response =>
    'Analiz servisinden beklenen yanıt alınamadı. Yeniden dene.',
};

class _Progress extends StatelessWidget {
  const _Progress(this.message);
  final String message;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 16),
    child: Semantics(
      liveRegion: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const LinearProgressIndicator(),
          const SizedBox(height: 10),
          Text(message),
        ],
      ),
    ),
  );
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) => const WorkspacePage(
    title: 'Analiz hakkında',
    children: [
      PageHeading(
        'Analiz nasıl çalışır?',
        'Etiket adları, Java analiz servisinin bağlı olduğu katalogla karşılaştırılır.',
      ),
      SizedBox(height: 20),
      Panel(
        child: Text(
          'Önce tam ad, sonra kayıtlı takma ad aranır. Yazım benzerliğine dayalı öneriler kontrol gerektirir. '
          'Seçtiğin ad düzenleme ekranına eklenir ve listeyi yeniden analiz edebilirsin.',
        ),
      ),
      SizedBox(height: 12),
      Panel(
        child: Text(
          'Katalog kapsamı, bulunabilen etiket adlarının sayısını gösterir. Konsantrasyon ve kullanım bilgisi olmadan '
          'ürün güvenliği değerlendirilemez. Kaynak durumu her bileşende gösterilir. Ürün iddiaları için ürün düzeyinde kanıt gerekir.',
        ),
      ),
      SizedBox(height: 12),
      Panel(
        child: Text(
          'Analiz sırasında etiket metni sunucuya gönderilir. Kameradan veya galeriden seçilen fotoğraf cihazda işlenir. '
          'Analiz servisi etiket metnini kaydetmez. Web’de fotoğrafı seçebilir veya metni elle girebilirsin.',
        ),
      ),
    ],
  );
}
