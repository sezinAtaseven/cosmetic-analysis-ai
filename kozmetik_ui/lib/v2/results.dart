import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/material.dart';

import 'analysis_api.dart';
import 'workspace.dart';

class ResultsScreen extends StatelessWidget {
  const ResultsScreen({
    super.key,
    required this.report,
    required this.original,
    this.confidence,
    this.fromPhoto = false,
  });
  final AnalysisReport report;
  final String original;
  final int? confidence;
  final bool fromPhoto;

  @override
  Widget build(BuildContext context) {
    final coverage = report.coverage;
    final assessment = report.assessment;
    final partial = report.items.any((i) => i.concern == Concern.unknown);
    final reviewed = report.items.any((e) => e.hasReview);
    final results = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (coverage.catalogSize == 0)
          const Padding(
            padding: EdgeInsets.only(bottom: 16),
            child: StatusPanel(
              text:
                  'Bağlı veritabanındaki katalog boş. Katalog yüklendikten sonra yeniden dene.',
              warning: true,
            ),
          ),
        if (report.items.isEmpty)
          const StatusPanel(
            text:
                'Servis bir içerik sonucu döndürmedi. Listeyi düzenleyip tekrar dene.',
            warning: true,
          )
        else ...[
          if (coverage.matched == 0 && coverage.catalogSize > 0)
            const Padding(
              padding: EdgeInsets.only(bottom: 16),
              child: StatusPanel(
                text:
                    'Katalogda doğrudan eşleşme bulunamadı. Yazımı ve varsa adayları kontrol et.',
              ),
            ),
          if (reviewed)
            _Distribution(
              items: report.items,
              open: (item) => _open(context, item),
            )
          else if (assessment != null)
            _AssessmentGroups(
              items: report.items,
              open: (item) => _open(context, item),
            ),
          if (assessment == null)
            for (final category in [
              MatchUncertainty.confirmationRequired,
              MatchUncertainty.none,
              MatchUncertainty.unmatched,
              MatchUncertainty.invalid,
            ])
              if (report.items.any((item) => item.uncertainty == category)) ...[
                _SectionTitle(switch (category) {
                  MatchUncertainty.confirmationRequired =>
                    'Kontrol gerektiren adlar',
                  MatchUncertainty.none => 'Katalogda bulunanlar',
                  MatchUncertainty.unmatched => 'Eşleşmeyenler',
                  MatchUncertainty.invalid => 'Geçersiz girdiler',
                }),
                const SizedBox(height: 10),
                for (final item in report.items.where(
                  (item) => item.uncertainty == category,
                ))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _ResultItem(
                      item: item,
                      onOpen: () => _open(context, item),
                    ),
                  ),
                const SizedBox(height: 14),
              ],
        ],
      ],
    );
    final summary = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _CoveragePanel(coverage),
        if (assessment == null) ...[
          const SizedBox(height: 14),
          _ClaimsPanel(report: report),
        ],
      ],
    );
    return WorkspacePage(
      title: 'Analiz sonuçları',
      wide: true,
      children: [
        if (assessment == null)
          const PageHeading(
            'Analiz sonuçları',
            'Etiket adlarını, önerileri ve katalog kaynaklarını incele.',
          )
        else if (reviewed) ...[
          const PageHeading(
            'İçerik haritası',
            'Renkler maddeye ait kanıtları özetler. Oran ve maruz kalma bilinmeden ürün güvenliği belirlenemez.',
          ),
          if (fromPhoto)
            Text(
              confidence == null
                  ? 'OCR güveni bu cihazda ölçülmedi.'
                  : 'Fotoğrafın OCR güveni: %$confidence · İlk okumanın genel tahmini.',
            ),
          if (partial || assessment.concerns > 0)
            Semantics(
              container: true,
              child: Text(
                [
                  if (partial) 'Kısmi değerlendirme',
                  if (assessment.concerns > 0)
                    'Dikkat gerektiren bileşen: ${assessment.concerns}',
                ].join(' · '),
              ),
            ),
        ] else
          _ProductScore(assessment),
        const SizedBox(height: 14),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Metni düzenle'),
          ),
        ),
        const SizedBox(height: 20),
        LayoutBuilder(
          builder: (context, box) {
            if (box.maxWidth < 760 ||
                MediaQuery.textScalerOf(context).scale(16) > 22) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (reviewed)
                    ExpansionTile(
                      tilePadding: EdgeInsets.zero,
                      title: Text(
                        'Katalog eşleşmesi · ${coverage.matched} / ${coverage.uniqueValid}',
                      ),
                      children: [_CoveragePanel(coverage)],
                    )
                  else
                    _CoveragePanel(coverage),
                  const SizedBox(height: 20),
                  results,
                  if (assessment == null) _ClaimsPanel(report: report),
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 5, child: results),
                const SizedBox(width: 20),
                Expanded(flex: 3, child: summary),
              ],
            );
          },
        ),
      ],
    );
  }

  void _open(BuildContext context, AnalysisItem item) {
    if (item.uncertainty == MatchUncertainty.confirmationRequired) {
      _confirm(context, item);
    } else {
      openScreen(context, IngredientDetails(item: item));
    }
  }

  Future<void> _confirm(BuildContext context, AnalysisItem item) async {
    final candidate = await openScreen<Ingredient>(
      context,
      CandidateScreen(item: item),
    );
    if (!context.mounted || candidate == null) return;
    Navigator.pop(context, report.applyCandidate(original, item, candidate));
  }
}

extension on Concern {
  String get label => switch (this) {
    Concern.high => 'Yüksek endişe',
    Concern.caution => 'Dikkat',
    Concern.low => 'Düşük endişe',
    Concern.unknown => 'Yetersiz veri',
  };
  Color get color => switch (this) {
    Concern.high => const Color(0xffff8983),
    Concern.caution => sun,
    Concern.low => const Color(0xff8fdaa2),
    Concern.unknown => const Color(0xffd5d8db),
  };
}

class _Distribution extends StatefulWidget {
  const _Distribution({required this.items, required this.open});
  final List<AnalysisItem> items;
  final ValueChanged<AnalysisItem> open;
  @override
  State<_Distribution> createState() => _DistributionState();
}

class _DistributionState extends State<_Distribution> {
  Concern? selected;
  @override
  Widget build(BuildContext context) {
    final items = widget.items;
    final counts = {
      for (final level in Concern.values)
        level: items.where((item) => item.concern == level).length,
    };
    final covered = items.length - counts[Concern.unknown]!;
    final visible = items.where(
      (item) => selected == null || item.concern == selected,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SectionTitle(
                'Kanıt kapsamı · $covered / ${items.length} etiket adı',
              ),
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Row(
                  children: [
                    for (final entry in counts.entries)
                      if (entry.value > 0)
                        Expanded(
                          flex: entry.value,
                          child: Container(height: 26, color: entry.key.color),
                        ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('Tümü'),
                    selected: selected == null,
                    onSelected: (_) => setState(() => selected = null),
                  ),
                  for (final entry in counts.entries)
                    ChoiceChip(
                      avatar: CircleAvatar(backgroundColor: entry.key.color),
                      label: Text('${entry.key.label} · ${entry.value}'),
                      selected: selected == entry.key,
                      onSelected: (v) =>
                          setState(() => selected = v ? entry.key : null),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'Gri, yetersiz kanıt veya doğrulanmamış ad demektir. Yeşil yalnızca kaynaktaki koşullarda geçerlidir.',
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        if (visible.isEmpty) const Text('Bu kategoride içerik yok.'),
        for (final known in [true, false]) ...[
          if (!known && visible.any((i) => i.ingredient == null))
            const _SectionTitle('Bilinmeyen içerikler'),
          for (final item in visible.where(
            (i) => (i.ingredient != null) == known,
          ))
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  title: Text(
                    item.ingredient?.name ?? item.label,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 6),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: item.concern.color,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 4,
                            horizontal: 10,
                          ),
                          child: Text(
                            item.concern.label,
                            style: const TextStyle(
                              color: charcoal,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(switch (item.method) {
                        MatchMethod.exact => 'Tam ad eşleşmesi',
                        MatchMethod.alias => 'Eş anlamlı ad',
                        MatchMethod.fuzzy =>
                          'Yazım benzerliği %${((item.similarity ?? 0) * 100).round()} · Öneriyi kontrol et',
                        _ => 'Adı kontrol et',
                      }),
                      if (item.assessment case final a?)
                        Text(
                          a.tags
                              .map((tag) => _tagLabel(tag.code))
                              .toSet()
                              .join(' · '),
                        ),
                    ],
                  ),
                  trailing: const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 16,
                  ),
                  onTap: () => widget.open(item),
                ),
              ),
            ),
        ],
      ],
    );
  }
}

class _ProductScore extends StatelessWidget {
  const _ProductScore(this.assessment);
  final ProductAssessment assessment;

  @override
  Widget build(BuildContext context) => Panel(
    color: sage,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionTitle('İçerik puanı'),
        const SizedBox(height: 8),
        if (assessment.score case final score?)
          Text(
            '${score.toStringAsFixed(2).replaceAll('.', ',')} / 5',
            style: Theme.of(context).textTheme.headlineMedium,
          )
        else
          const Text('Puan için yeterli kanıt bulunamadı.'),
        const SizedBox(height: 8),
        if (assessment.partial && assessment.score != null)
          const Text('Kısmi değerlendirme'),
        Text(
          'Puanlanan benzersiz bileşen: ${assessment.scored} / ${assessment.total}',
        ),
        const Text(
          'Bu puan uygulamanın içerik değerlendirmesidir. Ürün güvenliği garantisi değildir.',
        ),
        if (assessment.concerns > 0) ...[
          const SizedBox(height: 12),
          Text('Dikkat gerektiren bileşen: ${assessment.concerns}'),
        ],
      ],
    ),
  );
}

class _AssessmentGroups extends StatelessWidget {
  const _AssessmentGroups({required this.items, required this.open});
  final List<AnalysisItem> items;
  final ValueChanged<AnalysisItem> open;

  @override
  Widget build(BuildContext context) {
    final groups = [
      (
        'Dikkat gerektirenler',
        items.where(
          (item) => item.assessment?.category == AssessmentCategory.concern,
        ),
      ),
      (
        'Yararlı özellikler',
        items.where(
          (item) => item.assessment?.category == AssessmentCategory.benefit,
        ),
      ),
      (
        'Nötr içerikler',
        items.where(
          (item) => item.assessment?.category == AssessmentCategory.neutral,
        ),
      ),
      (
        'Puanlanamayanlar',
        items.where(
          (item) => item.ingredient != null && item.assessment == null,
        ),
      ),
      (
        'Kontrol gerektiren adlar',
        items.where(
          (item) => item.uncertainty == MatchUncertainty.confirmationRequired,
        ),
      ),
      (
        'Bilinmeyen içerikler',
        items.where(
          (item) =>
              item.uncertainty == MatchUncertainty.unmatched ||
              item.uncertainty == MatchUncertainty.invalid,
        ),
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (title, entries) in groups)
          if (entries.isNotEmpty) ...[
            _SectionTitle(title),
            for (final item in entries)
              ListTile(
                title: Text(item.ingredient?.name ?? item.label),
                subtitle: Text(switch (item.assessment) {
                  final assessment? =>
                    '${assessment.tags.map((tag) => _tagLabel(tag.code)).toSet().join(' · ')}\n${assessment.tags.first.explanation}',
                  _ when item.ingredient != null =>
                    'Puan için incelenmiş kanıt yok.',
                  _
                      when item.uncertainty ==
                          MatchUncertainty.confirmationRequired =>
                    'Yazım adaylarını incele.',
                  _ => 'Katalogda eşleşme yok.',
                }),
                trailing: switch (item.assessment?.score) {
                  final score? => Text('$score / 5'),
                  _ => const Icon(Icons.chevron_right),
                },
                onTap: () => open(item),
              ),
            const SizedBox(height: 12),
          ],
      ],
    );
  }
}

String _tagLabel(String code) =>
    const {
      'ASSESSED_USE': 'İncelenen kullanım koşulları',
      'PROHIBITED': 'AB’de yasaklı kullanım',
      'MOISTURIZING': 'Nemlendirici',
      'HUMECTANT': 'Nem tutucu',
      'ANTIOXIDANT': 'Antioksidan',
      'BARRIER_SUPPORT': 'Bariyer desteği',
      'EMOLLIENT': 'Yumuşatıcı',
      'SOOTHING': 'Yatıştırıcı',
      'ENDOCRINE_CONCERN': 'Olası endokrin etki',
      'CARCINOGENICITY': 'Kanserojenlik sınıflandırması',
      'POTENTIAL_ALLERGEN': 'Potansiyel alerjen',
      'IRRITATION': 'Tahriş potansiyeli',
      'HARSH_SURFACTANT': 'Sert yüzey aktif madde',
      'TOXICOLOGY_CONCERN': 'Toksikolojik endişe',
      'REGULATORY_RESTRICTION': 'Mevzuat kısıtlaması',
      'SOLVENT': 'Çözücü',
      'CARRIER': 'Taşıyıcı',
      'EMULSIFIER': 'Emülgatör',
      'THICKENER': 'Kıvam düzenleyici',
      'PRESERVATIVE': 'Koruyucu',
      'PH_ADJUSTER': 'pH düzenleyici',
      'COLORANT': 'Renklendirici',
      'FUNCTION_ABRASIVE': 'Aşındırıcı',
      'FUNCTION_ABSORBENT': 'Emici',
      'FUNCTION_ANTICAKING': 'Topaklanmayı önler',
      'FUNCTION_ANTICORROSIVE': 'Korozyon önleyici',
      'FUNCTION_ANTIDANDRUFF': 'Kepek karşıtı',
      'FUNCTION_ANTIFOAMING': 'Köpük önleyici',
      'FUNCTION_ANTIMICROBIAL': 'Mikrop karşıtı',
      'FUNCTION_ANTIPERSPIRANT': 'Terlemeyi azaltır',
      'FUNCTION_ANTIPLAQUE': 'Diş plağı karşıtı',
      'FUNCTION_ANTISEBORRHOEIC': 'Sebum düzenleyici',
      'FUNCTION_ANTISTATIC': 'Elektriklenmeyi önler',
      'FUNCTION_ASTRINGENT': 'Büzücü',
      'FUNCTION_BINDING': 'Bağlayıcı',
      'FUNCTION_BLEACHING': 'Ağartıcı',
      'FUNCTION_BULKING': 'Hacim artırıcı',
      'FUNCTION_CHELATING': 'Metal iyonlarını bağlar',
      'FUNCTION_DENATURANT': 'Denatüran',
      'FUNCTION_DEODORANT': 'Koku giderici',
      'FUNCTION_DEPILATORY': 'Tüy dökücü',
      'FUNCTION_DETANGLING': 'Saç taramayı kolaylaştırır',
      'FUNCTION_EMULSION_STABILISING': 'Emülsiyonu dengeler',
      'FUNCTION_FILM_FORMING': 'Film oluşturucu',
      'FUNCTION_FIRMING': 'Sıkılaştırıcı',
      'FUNCTION_FOAMING': 'Köpürtücü',
      'FUNCTION_FOAM_BOOSTING': 'Köpüğü artırır',
      'FUNCTION_GEL_FORMING': 'Jel oluşturucu',
      'FUNCTION_HAIR_DYEING': 'Saç boyası',
      'FUNCTION_HAIR_FIXING': 'Saç sabitleyici',
      'FUNCTION_HAIR_WAVING_OR_STRAIGHTENING': 'Saç şekillendirici',
      'FUNCTION_HYDROTROPE': 'Çözünürlüğü artırır',
      'FUNCTION_KERATOLYTIC': 'Keratolitik',
      'FUNCTION_MASKING': 'Koku maskeleyici',
      'FUNCTION_NAIL_CONDITIONING': 'Tırnak bakımı',
      'FUNCTION_OPACIFYING': 'Matlaştırıcı',
      'FUNCTION_ORAL_CARE': 'Ağız bakımı',
      'FUNCTION_OXIDISING': 'Oksitleyici',
      'FUNCTION_PEARLESCENT': 'Sedef etkisi',
      'FUNCTION_PLASTICISER': 'Esneklik kazandırır',
      'FUNCTION_PROPELLANT': 'İtici gaz',
      'FUNCTION_REDUCING': 'İndirgeyici',
      'FUNCTION_REFATTING': 'Yağ takviyesi',
      'FUNCTION_REFRESHING': 'Ferahlatıcı',
      'FUNCTION_SKIN_PROTECTANT': 'Cilt koruyucu',
      'FUNCTION_SKIN_PROTECTING': 'Cilt koruyucu',
      'FUNCTION_SMOOTHING': 'Pürüzsüzleştirici',
      'FUNCTION_STABILISING': 'Dengeleyici',
      'FUNCTION_TANNING': 'Bronzlaştırıcı',
      'FUNCTION_TONIC': 'Tonik',
      'FUNCTION_UV_ABSORBER': 'UV emici',
      'FUNCTION_UV_FILTER': 'UV filtresi',
      'SURFACTANT': 'Yüzey aktif madde',
      'CLEANSING': 'Temizleyici',
      'SKIN_CONDITIONING': 'Cilt kondisyonlama',
      'HAIR_CONDITIONING': 'Saç kondisyonlama',
    }[code] ??
    code.replaceFirst('FUNCTION_', '').replaceAll('_', ' ').toLowerCase();

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);
  final String title;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(title, style: Theme.of(context).textTheme.titleLarge),
  );
}

class _ResultItem extends StatelessWidget {
  const _ResultItem({required this.item, required this.onOpen});
  final AnalysisItem item;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final details = switch (item.uncertainty) {
      MatchUncertainty.none =>
        item.method == MatchMethod.alias
            ? 'Takma ad eşleşmesi'
            : 'Tam ad eşleşmesi',
      MatchUncertainty.confirmationRequired => 'Yaklaşık eşleşme · incele',
      MatchUncertainty.unmatched => 'Katalogda bulunamadı',
      MatchUncertainty.invalid => 'Geçersiz giriş',
    };
    return Panel(
      padding: 6,
      child: ListTile(
        minTileHeight: 60,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        leading: ExcludeSemantics(
          child: Icon(switch (item.uncertainty) {
            MatchUncertainty.none => Icons.check_circle_outline,
            MatchUncertainty.confirmationRequired => Icons.rule_outlined,
            _ => Icons.help_outline,
          }, color: forest),
        ),
        title: Text(
          item.ingredient?.name ?? item.label,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        subtitle: Text(
          item.ingredient == null
              ? details
              : '$details · ${_sourceStatus(item.ingredient!.status)}',
        ),
        trailing: const ExcludeSemantics(child: Icon(Icons.chevron_right)),
        onTap: onOpen,
      ),
    );
  }
}

class _CoveragePanel extends StatelessWidget {
  const _CoveragePanel(this.coverage);
  final Coverage coverage;

  @override
  Widget build(BuildContext context) => Panel(
    color: sage,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionTitle('Eşleşme kapsamı'),
        const SizedBox(height: 10),
        Text(
          'Bulunan ad: ${coverage.matched} / ${coverage.uniqueValid}',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        const Text(
          'Benzersiz geçerli adların katalogda bulunan kısmı. Ürün güvenliği hakkında sonuç vermez.',
        ),
        const SizedBox(height: 14),
        Text('Kontrol bekleyen: ${coverage.needsConfirmation}'),
        Text('Eşleşmeyen: ${coverage.unmatched}'),
        if (coverage.invalidFragments > 0)
          Text('Geçersiz: ${coverage.invalidFragments}'),
        if (coverage.duplicateFragments > 0)
          Text('Tekrar: ${coverage.duplicateFragments}'),
        const SizedBox(height: 10),
        Text('Bağlı katalogdaki kayıt: ${coverage.catalogSize}'),
      ],
    ),
  );
}

class _ClaimsPanel extends StatelessWidget {
  const _ClaimsPanel({required this.report});
  final AnalysisReport report;

  @override
  Widget build(BuildContext context) => Panel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionTitle('Ürün iddiaları'),
        const SizedBox(height: 10),
        for (final entry in {
          'vegan': 'Vegan',
          'organic': 'Organik',
          'natural': 'Doğal',
        }.entries)
          Padding(
            padding: const EdgeInsets.only(bottom: 5),
            child: Text(
              entry.value +
                  (report.claims[entry.key] == ClaimStatus.insufficientEvidence
                      ? ': Belirsiz · kanıt yetersiz'
                      : ': Durum bilinmiyor'),
            ),
          ),
        if (report.limits.isNotEmpty)
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            childrenPadding: EdgeInsets.zero,
            title: const Text('Servisin değerlendirme sınırları'),
            children: [
              for (final limit in report.limits)
                ListTile(contentPadding: EdgeInsets.zero, title: Text(limit)),
            ],
          ),
      ],
    ),
  );
}

class IngredientDetails extends StatelessWidget {
  const IngredientDetails({super.key, required this.item});
  final AnalysisItem item;

  @override
  Widget build(BuildContext context) {
    final ingredient = item.ingredient;
    return WorkspacePage(
      title: 'Bileşen detayı',
      children: [
        PageHeading(
          ingredient?.name ?? item.label,
          ingredient != null
              ? (item.method == MatchMethod.alias
                    ? 'Katalog takma adıyla eşleşti.'
                    : 'Katalogdaki tam adla eşleşti.')
              : item.uncertainty == MatchUncertainty.invalid
              ? 'Bu parça bir içerik adı olarak okunamadı.'
              : 'Bu ad için katalog kaydı bulunamadı.',
        ),
        const SizedBox(height: 16),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SectionTitle('Etiketteki metin'),
              const SizedBox(height: 8),
              for (final fragment in item.fragments) SelectableText(fragment),
            ],
          ),
        ),
        if (ingredient != null) ...[
          const SizedBox(height: 14),
          if (item.assessment case final assessment?)
            for (final tag in assessment.tags)
              ExpansionTile(
                title: Text(_tagLabel(tag.code)),
                subtitle: Text(tag.explanation),
                children: [
                  if (tag.level != null)
                    ListTile(
                      title: Text(switch (tag.level) {
                        'REGULATION' => 'Mevzuat kaydı',
                        'EXPERT' => 'Uzman değerlendirmesi',
                        'HARMONISED' => 'AB uyumlaştırılmış sınıflandırması',
                        _ => 'Tanımlayıcı kayıt',
                      }),
                      subtitle: Text(
                        'Kaynak sürümü: ${tag.release}\nKatalog güncellemesi: ${tag.updated}',
                      ),
                    ),
                  if (tag.useConditions.isNotEmpty)
                    ListTile(title: Text(tag.useConditions)),
                  ListTile(
                    title: Text(tag.sourceTitle),
                    trailing: IconButton(
                      icon: const Icon(Icons.open_in_new),
                      tooltip: 'Bilimsel kaynağı aç',
                      onPressed: () async {
                        final uri = Uri.tryParse(tag.sourceUrl);
                        try {
                          if (uri != null &&
                              uri.scheme == 'https' &&
                              uri.host.isNotEmpty &&
                              await launchUrl(uri)) {
                            return;
                          }
                        } catch (_) {
                          /* The selectable link remains available. */
                        }
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Bağlantı açılamadı. Adresi kopyalayabilirsin.',
                              ),
                            ),
                          );
                        }
                      },
                    ),
                    subtitle: SelectableText(
                      '${tag.citation}\n${tag.sourceUrl}',
                    ),
                  ),
                ],
              ),
          _Evidence(ingredient),
        ],
        if (item.sensitivityMatch) ...[
          const SizedBox(height: 14),
          const StatusPanel(
            text:
                'İletilen hassasiyet adıyla eşleşti. Bu bildirim yalnızca ad karşılaştırmasına dayanır.',
          ),
        ],
      ],
    );
  }
}

String _sourceStatus(SourceStatus status) => switch (status) {
  SourceStatus.verified => 'Kaynak doğrulandı',
  SourceStatus.unverified => 'Kaynak doğrulanmadı',
  SourceStatus.unknown => 'Kaynak durumu bilinmiyor',
};

class _Evidence extends StatelessWidget {
  const _Evidence(this.ingredient);
  final Ingredient ingredient;

  @override
  Widget build(BuildContext context) => Panel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionTitle('Katalog kaynağı'),
        const SizedBox(height: 8),
        Text(
          _sourceStatus(ingredient.status),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 6),
        SelectableText(ingredient.sourceRef),
        if (ingredient.functions.isNotEmpty) ...[
          const SizedBox(height: 14),
          const Text('Kaynakta bildirilen işlevler'),
          Text(ingredient.functions.join(', ')),
        ],
      ],
    ),
  );
}

class CandidateScreen extends StatelessWidget {
  const CandidateScreen({super.key, required this.item});
  final AnalysisItem item;

  @override
  Widget build(BuildContext context) => WorkspacePage(
    title: 'Yaklaşık eşleşme',
    children: [
      PageHeading(
        item.label,
        'Ürün etiketini kontrol et. Önerilen ad etiketteki adla aynıysa düzenleme ekranına ekle.',
      ),
      const SizedBox(height: 16),
      for (final candidate in item.candidates) ...[
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SectionTitle(candidate.ingredient.name),
              const SizedBox(height: 8),
              Text(
                'Yazım benzerliği: %${(candidate.similarity * 100).round()}',
              ),
              Text(_sourceStatus(candidate.ingredient.status)),
              const SizedBox(height: 10),
              SelectableText(candidate.ingredient.sourceRef),
              const SizedBox(height: 10),
              FilledButton.icon(
                onPressed: () => Navigator.pop(context, candidate.ingredient),
                icon: const Icon(Icons.check),
                label: Text('${candidate.ingredient.name} adını kullan'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
      ],
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Değişiklik yapmadan dön'),
      ),
    ],
  );
}
