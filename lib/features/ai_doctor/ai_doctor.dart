import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sp_brand_mark.dart';
import '../../../../core/widgets/sp_language_button.dart';
import '../../../../core/widgets/sp_tatreez.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/sp_rich_reply.dart';
import '../../../../core/widgets/sp_sub_page.dart';
import '../../l10n/generated/app_localizations.dart';
import '../experts/application/experts_controller.dart';
import '../experts/experts_widgets.dart';
import '../my_garden/my_garden_controller.dart';
import '../store/application/store_controller.dart';
import 'ai_doctor_controller.dart';
import 'treatment_match.dart';
import '../store/presentation/widgets/suggested_products.dart';
import '../store/presentation/widgets/product_traits.dart';
import '../my_garden/checkups.dart';
import 'plant_id_card.dart';
import 'doctor_extras.dart';
import '../../core/widgets/sp_motion.dart';

String doctorErrorText(AppLocalizations l10n, DoctorError e) => switch (e) {
      DoctorError.pickFailed => l10n.doctorErrPick,
      DoctorError.noImage => l10n.doctorErrNoImage,
      DoctorError.unsupportedFormat => l10n.doctorErrFormat,
      DoctorError.cannotConnect => l10n.doctorErrConnect,
      DoctorError.timeout => l10n.doctorErrTimeout,
      DoctorError.unexpectedResponse => l10n.doctorErrUnexpected,
      DoctorError.emptyReply => l10n.doctorErrEmpty,
      DoctorError.serverError => l10n.doctorErrServer,
      DoctorError.unknown => l10n.doctorErrUnknown,
    };

class AiDoctorScreen extends StatefulWidget {
  const AiDoctorScreen({super.key});

  @override
  State<AiDoctorScreen> createState() => _AiDoctorScreenState();
}

class _AiDoctorScreenState extends State<AiDoctorScreen> {
  late final AiDoctorController _controller;

  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  bool get _busy => _controller.isAnalyzing || _controller.isSendingMessage;

  @override
  void initState() {
    super.initState();
    _controller = AiDoctorController();
    _controller.addListener(_onControllerChanged);
  }

  void _onControllerChanged() {
    if (!mounted) return;

    setState(() {});
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;

      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerChanged);
    _controller.dispose();
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _showImageOptions() async {
    final l10n = AppLocalizations.of(context)!;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: SpPal.paper,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        side: BorderSide(color: Color(0x4D201B16)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SpTatreezBand.subtle(cell: 2),
                const SizedBox(height: 16),
                Text(
                  l10n.doctorAddPhoto,
                  style: SpTypography.titleMd.copyWith(
                    color: SpPal.ink,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 14),
                _OptionCard(
                  icon: Icons.camera_alt_outlined,
                  title: l10n.doctorTakePhoto,
                  subtitle: l10n.doctorTakePhotoSub,
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _controller.pickImage(ImageSource.camera);
                  },
                ),
                const SizedBox(height: 12),
                _OptionCard(
                  icon: Icons.photo_library_outlined,
                  title: l10n.doctorGallery,
                  subtitle: l10n.doctorGallerySub,
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _controller.pickImage(ImageSource.gallery);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// The photo (if one is attached) and the text go together in one message.
  Future<void> _sendMessage() async {
    if (_busy) return;
    final text = _textController.text.trim();

    if (text.isEmpty && _controller.selectedImage == null) {
      await _showImageOptions();
      return;
    }

    _textController.clear();
    FocusScope.of(context).unfocus();
    await _controller.send(
      text,
      lang: Localizations.localeOf(context).languageCode,
    );
  }

  void _sendSuggestion(String text) {
    _textController.text = text;
    _sendMessage();
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: SpPal.paper,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child:
                  _controller.messages.isEmpty ? _buildWelcome() : _buildChat(),
            ),
            if (_controller.isAnalyzing)
              _buildStatus(AppLocalizations.of(context)!.doctorChecking),
            if (_controller.isSendingMessage)
              _buildStatus(AppLocalizations.of(context)!.doctorSending),
            if (_controller.error == DoctorError.pickFailed ||
                _controller.error == DoctorError.noImage)
              _buildError(
                doctorErrorText(
                  AppLocalizations.of(context)!,
                  _controller.error!,
                ),
              ),
            _buildComposer(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final l10n = AppLocalizations.of(context)!;
    final wide = MediaQuery.sizeOf(context).width >= 800;

    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 8, 20, 0),
          child: SpTatreezBand.subtle(
              pattern: SpTatreezPattern.flower, tint: SpPal.amber),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 14, 10),
          child: Row(
            children: [
              // On wide screens the sidebar already carries the logo.
              if (!wide) ...[
                const SpBrandMark(height: 34),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: SpInkChip(
                    icon: Icons.local_florist_outlined,
                    iconColor: SpPal.red,
                    label: wide
                        ? '${l10n.doctorPlantDoctor} · ${l10n.doctorAiAssistant}'
                        : l10n.doctorAiAssistant,
                  ),
                ),
              ),
              const SpLanguageButton(),
              const SizedBox(width: 6),
              Tooltip(
                message: l10n.doctorAttachPhoto,
                child: _RoundInkButton(
                  icon: Icons.add_photo_alternate_outlined,
                  onTap: _showImageOptions,
                ),
              ),
            ],
          ),
        ),
        Divider(
            height: 1, thickness: 1.2, color: SpPal.ink.withValues(alpha: 0.8)),
      ],
    );
  }

  bool get _arabic => Localizations.localeOf(context).languageCode == 'ar';

  /// "Check my plant X": the question goes with the photo they pick next.
  void _checkPlant(GardenPlant plant) {
    _textController.text = _arabic
        ? 'هذه نبتتي "${plant.name}". ما حالتها، وهل تعاني من مشكلة؟'
        : 'This is my plant "${plant.name}". How is it, anything wrong?';
    _showImageOptions();
  }

  Widget _buildWelcome() {
    final l10n = AppLocalizations.of(context)!;

    final topics = [
      _OptionCard(
        key: const Key('doctor-topic-problem'),
        icon: Icons.document_scanner_outlined,
        iconColor: SpPal.red,
        title: l10n.doctorCheckProblem,
        subtitle: l10n.doctorCheckProblemSub,
        onTap: _showImageOptions,
        shadow: true,
      ),
      _OptionCard(
        key: const Key('doctor-topic-identify'),
        icon: Icons.image_search,
        iconColor: SpPal.green,
        title: _arabic ? 'ما اسم هذه النبتة؟' : 'What plant is this?',
        subtitle: _arabic
            ? 'صوّرها وسنخبرك باسمها وطريقة العناية بها.'
            : 'Snap it to learn its name and care.',
        onTap: () {
          _textController.text = _arabic
              ? 'ما اسم هذه النبتة، وكيف أعتني بها؟'
              : 'What plant is this and how do I care for it?';
          _showImageOptions();
        },
        shadow: true,
      ),
      _OptionCard(
        icon: Icons.water_drop_outlined,
        title: l10n.doctorWatering,
        subtitle: l10n.doctorWateringSub,
        onTap: () => _sendSuggestion(l10n.doctorWateringQ),
        shadow: true,
      ),
      _OptionCard(
        icon: Icons.wb_sunny_outlined,
        iconColor: SpPal.amber,
        title: l10n.doctorLight,
        subtitle: l10n.doctorLightSub,
        onTap: () => _sendSuggestion(l10n.doctorLightQ),
        shadow: true,
      ),
    ];

    return LayoutBuilder(builder: (context, box) {
      final wide = box.maxWidth >= 1000;
      final cols = box.maxWidth >= 1250 ? 4 : (box.maxWidth >= 700 ? 2 : 1);
      final inner = (box.maxWidth.clamp(0, 1480) - 40).toDouble();
      final topicW = (inner - (cols - 1) * 12) / cols;

      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1480),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _DoctorHero(onAnalyze: _showImageOptions, wide: wide),
                const SizedBox(height: 18),
                const DoctorSteps(),
                const SizedBox(height: 28),
                SpSectionTitle(
                  title: l10n.doctorHowHelp,
                  icon: Icons.local_florist_outlined,
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.doctorChooseTopic,
                  style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (final t in topics) SizedBox(width: topicW, child: t),
                  ],
                ),
                const SizedBox(height: 28),
                SpSectionTitle(
                  title: _arabic ? 'أسئلة شائعة' : 'Common questions',
                  icon: Icons.question_answer_outlined,
                ),
                const SizedBox(height: 12),
                DoctorQuickQuestions(onAsk: _sendSuggestion),
                const SizedBox(height: 28),
                DoctorMyPlants(onCheck: _checkPlant),
                const SizedBox(height: 28),
                const DoctorTreatmentsRow(),
                const SizedBox(height: 12),
                const ExpertsTeaser(),
                const SizedBox(height: 18),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.info_outline,
                        color: SpPal.muted, size: 16),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        l10n.doctorDisclaimer,
                        style: SpTypography.labelSm.copyWith(
                          color: SpPal.muted,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _buildChat() {
    final list = ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
      itemCount: _controller.messages.length,
      itemBuilder: (context, index) {
        return _buildMessage(_controller.messages[index]);
      },
    );
    return LayoutBuilder(builder: (context, box) {
      if (box.maxWidth < 1100) return list;
      // Wide: the chat, and next to it more questions and the engineer.
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: list),
          Container(
            width: 360,
            decoration: BoxDecoration(
              color: SpPal.card.withValues(alpha: 0.6),
              border: BorderDirectional(
                start: BorderSide(color: SpPal.ink.withValues(alpha: 0.15)),
              ),
            ),
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                SpSectionTitle(
                  title: _arabic ? 'اسأل سؤالاً آخر' : 'Ask more',
                  icon: Icons.question_answer_outlined,
                ),
                const SizedBox(height: 12),
                DoctorQuickQuestions(onAsk: (q) {
                  if (!_busy) _sendSuggestion(q);
                }),
                const SizedBox(height: 22),
                DoctorMyPlants(onCheck: _checkPlant),
              ],
            ),
          ),
        ],
      );
    });
  }

  Widget _buildMessage(ChatMessage message) {
    final l10n = AppLocalizations.of(context)!;
    final bool isUser = message.isUser;
    final bool isError = message.error != null;
    const r = Radius.circular(14);
    const tail = Radius.circular(3);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment:
            isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!isUser) ...[
            const SpIconBadge(icon: Icons.eco_rounded, size: 34),
            const SizedBox(width: 9),
          ],
          Flexible(
            child: Container(
              constraints: BoxConstraints(
                  maxWidth:
                      MediaQuery.sizeOf(context).width >= 1100 ? 760 : 560),
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: isUser
                    ? SpPal.green
                    : (isError ? const Color(0xFFF8E6E3) : SpPal.card),
                border: Border.all(
                  color: isError ? SpPal.red : SpPal.ink,
                  width: 1.3,
                ),
                // Directional so the tail sits on the speaker's side in RTL.
                borderRadius: BorderRadiusDirectional.only(
                  topStart: r,
                  topEnd: r,
                  bottomStart: isUser ? r : tail,
                  bottomEnd: isUser ? tail : r,
                ).resolve(Directionality.of(context)),
                boxShadow: spHardShadow(context, 2),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (message.imageBytes != null) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.memory(
                        message.imageBytes!,
                        width: 240,
                        height: 180,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const SizedBox(
                          width: 240,
                          height: 100,
                          child: Icon(Icons.image_not_supported_outlined),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  if (!isUser && message.plants.isNotEmpty)
                    PlantIdCard(
                      guesses: message.plants,
                      photo: message.diagnosis?.photo,
                    ),
                  if (message.diagnosis != null) ...[
                    _DiagnosisView(
                      diagnosis: message.diagnosis!,
                      onAddPhoto: () =>
                          _controller.addPhotoOfSamePlant(ImageSource.gallery),
                    ),
                    // The answer to the question asked with the photo.
                    if (message.text != null) ...[
                      const SizedBox(height: 12),
                      const Divider(height: 1),
                      const SizedBox(height: 12),
                      SpRichReply(message.text!),
                    ],
                    SuggestedProducts(ids: message.productIds),
                  ] else if (isError) ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 18,
                          color: SpPal.red,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            doctorErrorText(l10n, message.error!),
                            style: SpTypography.bodyMd.copyWith(
                              color: SpPal.red,
                              fontWeight: FontWeight.w700,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (message.errorDetail != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        message.errorDetail!,
                        style: SpTypography.labelSm.copyWith(
                          color: SpPal.muted,
                        ),
                      ),
                    ],
                  ] else if (!isUser) ...[
                    SpRichReply(message.text ?? ''),
                    SuggestedProducts(ids: message.productIds),
                  ] else
                    Text(
                      message.text ??
                          (message.isAnalyzeRequest
                              ? l10n.doctorAnalyzeRequest
                              : ''),
                      style: SpTypography.bodyMd.copyWith(
                        color: isUser ? Colors.white : SpPal.ink,
                        height: 1.55,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatus(String label) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      padding: const EdgeInsets.all(12),
      decoration: spInkCard(radius: 10, width: 1.2),
      child: Row(
        children: [
          const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: SpPal.green,
            ),
          ),
          const SizedBox(width: 11),
          Text(label, style: SpTypography.bodyMd.copyWith(color: SpPal.ink)),
        ],
      ),
    );
  }

  Widget _buildError(String error) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          color: SpPal.red.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: SpPal.red, width: 1.2),
        ),
        child: Row(
          children: [
            const Icon(Icons.error_outline, size: 16, color: SpPal.red),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                error,
                style: SpTypography.labelMd.copyWith(color: SpPal.red),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildComposer() {
    final l10n = AppLocalizations.of(context)!;
    final Uint8List? selectedImageBytes = _controller.selectedImageBytes;
    final bool hasSelectedImage =
        _controller.selectedImage != null && selectedImageBytes != null;

    OutlineInputBorder outline(Color color, double width) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: color, width: width),
        );

    return Container(
      padding: EdgeInsets.fromLTRB(
        14,
        12,
        14,
        12 + MediaQuery.of(context).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: SpPal.card,
        border: Border(
          top: BorderSide(color: SpPal.ink.withValues(alpha: 0.8), width: 1.2),
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (hasSelectedImage)
                Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(8),
                  decoration: spInkCard(
                    color: SpPal.paper,
                    radius: 10,
                    width: 1.2,
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: Image.memory(
                          selectedImageBytes,
                          width: 54,
                          height: 54,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l10n.doctorPhotoAttached,
                          style: SpTypography.bodyMd.copyWith(
                            color: SpPal.ink,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: _controller.removeSelectedImage,
                        tooltip: l10n.doctorRemovePhoto,
                        icon: const Icon(
                          Icons.close_rounded,
                          color: SpPal.red,
                        ),
                      ),
                    ],
                  ),
                ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Tooltip(
                    message: l10n.doctorAttachPhoto,
                    child: _RoundInkButton(
                      icon: Icons.add_photo_alternate_outlined,
                      onTap: _busy ? null : _showImageOptions,
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: TextField(
                      key: const Key('doctor-input'),
                      controller: _textController,
                      minLines: 1,
                      maxLines: 4,
                      textCapitalization: TextCapitalization.sentences,
                      onSubmitted: (_) => _sendMessage(),
                      cursorColor: SpPal.green,
                      style: SpTypography.bodyMd.copyWith(color: SpPal.ink),
                      decoration: InputDecoration(
                        // With a photo attached, the question goes with it.
                        hintText: hasSelectedImage
                            ? (Localizations.localeOf(context).languageCode ==
                                    'ar'
                                ? 'اكتب سؤالك عن الصورة (اختياري)'
                                : 'Ask about the photo (optional)')
                            : l10n.doctorAskHint,
                        hintStyle:
                            SpTypography.bodyMd.copyWith(color: SpPal.muted),
                        filled: true,
                        fillColor: SpPal.paper,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 13,
                        ),
                        border: outline(SpPal.ink, 1.2),
                        enabledBorder: outline(SpPal.ink, 1.2),
                        focusedBorder: outline(SpPal.green, 2),
                      ),
                    ),
                  ),
                  const SizedBox(width: 9),
                  Tooltip(
                    message: l10n.doctorSend,
                    child: _RoundInkButton(
                      icon: _busy
                          ? Icons.hourglass_top_rounded
                          : Icons.arrow_upward_rounded,
                      filled: true,
                      onTap: _busy ? null : _sendMessage,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                l10n.doctorFooter,
                style: SpTypography.labelSm.copyWith(
                  color: SpPal.muted,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Green embroidered hero: eyebrow, title, body and the analyze button, with
/// an arched leaf window like the welcome screen.
class _DoctorHero extends StatelessWidget {
  const _DoctorHero({required this.onAnalyze, this.wide = false});

  final VoidCallback onAnalyze;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      decoration: spInkCard(color: SpPal.green, shadow: spHardShadow(context)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(wide ? 28 : 18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.doctorEyebrow,
                        style: SpTypography.labelSm.copyWith(
                          color: const Color(0xFFF2C9A0),
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        l10n.doctorHeroTitle,
                        style: SpTypography.headlineMd.copyWith(
                          fontSize: wide ? 32 : null,
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.doctorHeroBody,
                        style: SpTypography.bodyMd.copyWith(
                          color: Colors.white.withValues(alpha: 0.85),
                          height: 1.55,
                        ),
                      ),
                      const SizedBox(height: 16),
                      SpInkButton(
                        key: const Key('doctor-analyze'),
                        label: l10n.doctorAnalyzePhoto,
                        icon: Icons.document_scanner_outlined,
                        color: SpPal.card,
                        textColor: SpPal.green,
                        onPressed: onAnalyze,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                SizedBox(
                  width: wide ? 170 : 88,
                  height: wide ? 220 : 116,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ClipPath(
                        clipper: SpArchClipper(),
                        child: Image.asset(
                          'assets/images/calathea_orbifolia.jpg',
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              const ColoredBox(color: SpPal.stone),
                        ),
                      ),
                      CustomPaint(painter: SpArchBorderPainter()),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const ColoredBox(
            color: SpPal.card,
            child: SpTatreezBand.subtle(
                cell: 2.5, pattern: SpTatreezPattern.flower),
          ),
        ],
      ),
    );
  }
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.iconColor = SpPal.green,
    this.shadow = false,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    return SpPress(
        child: Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          padding: const EdgeInsets.all(14),
          decoration: spInkCard(
            shadow: shadow ? spHardShadow(context, 3) : null,
          ),
          child: Row(
            children: [
              SpIconBadge(icon: icon, color: iconColor, size: 44),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: SpTypography.labelLg.copyWith(
                        color: SpPal.ink,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: SpTypography.labelMd.copyWith(
                        color: SpPal.muted,
                        fontWeight: FontWeight.w500,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              // chevron_right mirrors automatically in RTL.
              const Icon(Icons.chevron_right, color: SpPal.ink),
            ],
          ),
        ),
      ),
    ));
  }
}

/// 44 dp round button with an ink ring; [filled] makes it solid green.
class _RoundInkButton extends StatelessWidget {
  const _RoundInkButton({
    required this.icon,
    required this.onTap,
    this.filled = false,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: filled ? SpPal.green : SpPal.stone,
      shape: const CircleBorder(
        side: BorderSide(color: Color(0x4D201B16)),
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(
            icon,
            color: filled ? Colors.white : SpPal.green,
            size: 21,
          ),
        ),
      ),
    );
  }
}

/// The analysis report, translated, with "save to my plant" and a treatment
/// product suggestion when a problem is found.
/// "We're 86% sure" (green), or "not sure yet: 54%, we need 80%" with a
/// button to add another photo of the same plant (amber).
class _SureBanner extends StatelessWidget {
  const _SureBanner({required this.diagnosis, this.onAddPhoto});

  final PlantDiagnosis diagnosis;
  final VoidCallback? onAddPhoto;

  @override
  Widget build(BuildContext context) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final d = diagnosis;
    final pct = ((d.certainty ?? 0) * 100).round();
    final sure = d.isSure;
    final color = sure ? SpPal.green : SpPal.amber;
    final photos = d.photoCount > 1
        ? (ar ? ' · من ${d.photoCount} صور' : ' · from ${d.photoCount} photos')
        : '';
    return Container(
      key: const Key('doctor-sure'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(sure ? Icons.verified : Icons.help_outline,
                  color: color, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  sure
                      ? (ar
                          ? 'نسبة التأكد $pct%$photos'
                          : "We're $pct% sure$photos")
                      : (ar
                          ? 'نسبة التأكد غير كافية: $pct%$photos (المطلوب 80% أو أكثر)'
                          : 'Not sure yet: $pct%$photos (we need 80% or more)'),
                  style: SpTypography.labelLg.copyWith(
                    color: SpPal.ink,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          if (!sure) ...[
            const SizedBox(height: 6),
            Text(
              ar
                  ? 'أرسل صورة أخرى للنبتة نفسها، قريبة من الجزء المصاب (وجه الورقة وظهرها، أو الساق) وبإضاءة جيدة. سنفحص الصور معاً لتكون النتيجة أدق.'
                  : 'Send another photo of the same plant, close to the sick part (the leaf from above and below, or the stem) in good light. We check the photos together, so the result gets surer.',
              style:
                  SpTypography.bodyMd.copyWith(color: SpPal.ink, height: 1.4),
            ),
            if (onAddPhoto != null && d.photoCount < 4) ...[
              const SizedBox(height: 10),
              SpInkButton(
                key: const Key('doctor-add-photo'),
                label: ar
                    ? 'أضف صورة للنبتة نفسها'
                    : 'Add a photo of the same plant',
                icon: Icons.add_a_photo_outlined,
                onPressed: onAddPhoto,
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _DiagnosisView extends ConsumerWidget {
  const _DiagnosisView({required this.diagnosis, this.onAddPhoto});

  final PlantDiagnosis diagnosis;

  /// Picks another photo of the same plant, checked with this one.
  final VoidCallback? onAddPhoto;

  Future<void> _saveToPlant(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final plants = ref.read(gardenProvider);
    final chosen = await showModalBottomSheet<GardenPlant>(
      context: context,
      backgroundColor: SpPal.paper,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        side: BorderSide(color: Color(0x4D201B16)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SpTatreezBand.subtle(cell: 2),
              const SizedBox(height: 14),
              Text(
                l10n.doctorChoosePlant,
                style: SpTypography.titleMd.copyWith(
                  color: SpPal.ink,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 12),
              for (final p in plants)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: InkWell(
                    onTap: () => Navigator.pop(sheetContext, p),
                    borderRadius: BorderRadius.circular(10),
                    child: Ink(
                      padding: const EdgeInsets.all(10),
                      decoration: spInkCard(radius: 10, width: 1.2),
                      child: Row(
                        children: [
                          SpPhoto(asset: p.imageAsset, size: 40),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              p.name,
                              style: SpTypography.labelLg.copyWith(
                                color: SpPal.ink,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const Icon(Icons.chevron_right, color: SpPal.ink),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    if (chosen == null) return;

    final verdict = diagnosis.healthy == true
        ? l10n.doctorHealthy
        : diagnosis.diseases.isNotEmpty
            ? diagnosis.summary()
            : l10n.doctorUnhealthy;
    // Saved with the photo in the plant's check-up history.
    final error =
        await saveCheckup(ref, chosen.id, diagnosis, verdict, diagnosis.photo);
    if (!context.mounted) return;
    spSnack(
      context,
      error == null
          ? l10n.doctorSaved(chosen.name)
          : (Localizations.localeOf(context).languageCode == 'ar'
              ? 'تعذّر حفظ الفحص. يرجى المحاولة مرة أخرى.'
              : 'The check-up was not saved. Try again.'),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final d = diagnosis;

    if (d.notAPlant) {
      return Text(
        l10n.doctorNotPlant,
        style: SpTypography.bodyMd.copyWith(color: SpPal.ink, height: 1.55),
      );
    }

    final body = SpTypography.bodyMd.copyWith(color: SpPal.ink, height: 1.55);
    // Treatments from our store that match what the photo showed.
    final treatments = d.hasProblem
        ? suggestTreatments(d, ref.watch(storeControllerProvider).products)
        : const <({StoreProduct product, Set<PlantProblem> covers})>[];
    final ar = Localizations.localeOf(context).languageCode == 'ar';

    Widget treatment(String title, List<String> items) {
      if (items.isEmpty) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: SpTypography.labelMd.copyWith(
                color: SpPal.green,
                fontWeight: FontWeight.w900,
              ),
            ),
            for (final t in items)
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 8, top: 2),
                child: Text('• $t', style: body),
              ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.health_and_safety, size: 18, color: SpPal.red),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                l10n.doctorReportTitle,
                style: SpTypography.labelLg.copyWith(
                  color: SpPal.ink,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        const SizedBox(width: 120, child: SpTatreezBand.subtle(cell: 1.6)),
        const SizedBox(height: 10),
        if (!d.notAPlant && d.certainty != null) ...[
          _SureBanner(diagnosis: d, onAddPhoto: onAddPhoto),
          const SizedBox(height: 10),
        ],
        if (d.healthy != null)
          SpInkChip(
            icon: d.healthy! ? Icons.check_circle : Icons.warning_amber,
            iconColor: d.healthy! ? SpPal.green : SpPal.red,
            label: d.healthy! ? l10n.doctorHealthy : l10n.doctorUnhealthy,
          ),
        if (d.healthConfidence != null) ...[
          const SizedBox(height: 6),
          Text(
            l10n.doctorConfidence(
              (d.healthConfidence! * 100).toStringAsFixed(0),
            ),
            style: SpTypography.labelMd.copyWith(color: SpPal.muted),
          ),
        ],
        if (d.diseases.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(
            d.isSure
                ? (ar ? 'التشخيص' : 'Diagnosis')
                : (ar ? 'احتمالات (غير مؤكدة)' : 'Possibilities (not certain)'),
            style: SpTypography.labelLg.copyWith(
              color: SpPal.ink,
              fontWeight: FontWeight.w900,
            ),
          ),
          for (final x in d.diseases)
            Container(
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.all(10),
              decoration: spInkCard(color: SpPal.paper, radius: 8, width: 1.1),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          x.name,
                          style: SpTypography.labelLg.copyWith(
                            color: SpPal.red,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      if (x.probability != null)
                        Text(
                          '${(x.probability! * 100).toStringAsFixed(0)}%',
                          style: SpTypography.labelMd.copyWith(
                            color: SpPal.ink,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                    ],
                  ),
                  if (x.description != null) ...[
                    const SizedBox(height: 4),
                    Text(x.description!, style: body),
                  ],
                  treatment(l10n.doctorBiological, x.biological),
                  treatment(l10n.doctorChemical, x.chemical),
                  treatment(l10n.doctorPrevention, x.prevention),
                ],
              ),
            ),
        ] else if (d.hasDiseaseSection) ...[
          const SizedBox(height: 10),
          Text(l10n.doctorNoDisease, style: body),
        ] else if (d.healthy == null) ...[
          const SizedBox(height: 10),
          Text(l10n.doctorNoDetails, style: body),
        ],
        if (treatments.isNotEmpty) ...[
          const SizedBox(height: 14),
          Text(
            ar ? 'علاج من متجرنا' : 'Treatment from our store',
            style: SpTypography.labelLg.copyWith(
              color: SpPal.ink,
              fontWeight: FontWeight.w900,
            ),
          ),
          for (final t in treatments)
            _TreatmentTile(product: t.product, covers: t.covers),
        ] else if (d.hasProblem) ...[
          const SizedBox(height: 12),
          Text(
            ar
                ? 'لم نجد علاجاً لهذه المشكلة في متجرنا. يمكن للمهندس مساعدتك.'
                : "We don't sell a treatment for this yet. The engineer can help.",
            style: SpTypography.labelMd.copyWith(color: SpPal.muted),
          ),
        ],
        if (d.hasProblem)
          for (final e in ref.watch(visibleExpertsProvider))
            if (e.available)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: SuggestedExpert(expert: e),
              ),
        const SizedBox(height: 12),
        SpInkButton(
          key: const Key('doctor-save'),
          label: l10n.doctorSaveToPlant,
          icon: Icons.bookmark_add_outlined,
          color: SpPal.card,
          textColor: SpPal.green,
          onPressed: () => _saveToPlant(context, ref),
        ),
        const SizedBox(height: 10),
        Text(
          l10n.doctorNote,
          style: SpTypography.labelSm.copyWith(
            color: SpPal.muted,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

/// One product from our store that treats the problem: photo, name and
/// price, what it treats; tap opens it, the cart button adds it.
class _TreatmentTile extends ConsumerWidget {
  const _TreatmentTile({required this.product, required this.covers});

  final StoreProduct product;
  final Set<PlantProblem> covers;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final p = product;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: InkWell(
        key: Key('doctor-product-${p.id}'),
        onTap: () => context.push(AppRoutes.product(p.id)),
        borderRadius: BorderRadius.circular(10),
        child: Ink(
          padding: const EdgeInsets.all(10),
          decoration: spInkCard(color: SpPal.stone, radius: 10, width: 1.2),
          child: Row(
            children: [
              SpPhoto(asset: p.imageAsset, size: 52),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${p.name} · ${p.priceLabel}',
                      style: SpTypography.labelLg.copyWith(
                        color: SpPal.ink,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      p.nursery,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SpTypography.labelSm.copyWith(color: SpPal.muted),
                    ),
                    if (covers.isNotEmpty)
                      Text(
                        (ar ? 'يعالج: ' : 'Treats: ') +
                            covers
                                .map((c) => plantProblemName(context, c))
                                .join(ar ? '، ' : ', '),
                        style: SpTypography.labelSm.copyWith(
                          color: SpPal.green,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                  ],
                ),
              ),
              IconButton(
                key: Key('doctor-add-${p.id}'),
                tooltip: ar ? 'أضف إلى السلة' : 'Add to cart',
                icon: const Icon(Icons.add_shopping_cart, color: SpPal.red),
                onPressed: () {
                  final added = ref
                      .read(storeControllerProvider.notifier)
                      .addToCart(p.id);
                  spSnack(
                    context,
                    !added
                        ? (ar ? 'لا تتوفر كمية إضافية.' : 'No more in stock.')
                        : ar
                            ? 'تمت إضافة ${p.name} إلى السلة'
                            : '${p.name} added to cart',
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
