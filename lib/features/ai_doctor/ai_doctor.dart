import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sp_language_button.dart';
import 'ai_doctor_controller.dart';

class AiDoctorScreen extends StatefulWidget {
  const AiDoctorScreen({super.key});

  @override
  State<AiDoctorScreen> createState() => _AiDoctorScreenState();
}

class _AiDoctorScreenState extends State<AiDoctorScreen> {
  late final AiDoctorController _controller;

  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  static const Color _pageBg = SpColors.surface;
  static const Color _green = SpColors.primary;
  static const Color _softGreen = SpColors.primaryFixed;
  static const Color _ink = SpColors.onSurface;
  static const Color _muted = SpColors.outline;
  static const Color _border = SpColors.hairline;

  static const String _logoAsset = 'assets/images/logo_smart_planet.png';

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
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(26),
        ),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: _border,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  'Add a plant photo',
                  style: SpTypography.titleMd.copyWith(
                    color: _ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),
                _imageOption(
                  icon: Icons.camera_alt_outlined,
                  title: 'Take a photo',
                  subtitle: 'Capture a plant or leaf',
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _controller.pickImage(ImageSource.camera);
                  },
                ),
                const SizedBox(height: 10),
                _imageOption(
                  icon: Icons.photo_library_outlined,
                  title: 'Choose from gallery',
                  subtitle: 'Select a photo from your device',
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

  Widget _imageOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 5,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(17),
        side: const BorderSide(color: _border),
      ),
      leading: Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: _softGreen,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(icon, color: _green),
      ),
      title: Text(
        title,
        style: SpTypography.bodyMd.copyWith(
          color: _ink,
          fontWeight: FontWeight.w700,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: SpTypography.labelSm.copyWith(color: _muted),
      ),
      trailing: const Icon(
        Icons.chevron_right,
        color: _muted,
      ),
    );
  }

  Future<void> _sendMessage() async {
    if (_controller.isAnalyzing || _controller.isSendingMessage) return;

    if (_controller.selectedImage != null) {
      FocusScope.of(context).unfocus();
      await _controller.analyzeSelectedImage();
      return;
    }

    final text = _textController.text.trim();

    if (text.isEmpty) {
      await _showImageOptions();
      return;
    }

    _textController.clear();
    FocusScope.of(context).unfocus();

    await _controller.sendMessage(text);
  }

  void _sendSuggestion(String text) {
    _textController.text = text;
    _sendMessage();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: _pageBg,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child:
                  _controller.messages.isEmpty ? _buildWelcome() : _buildChat(),
            ),
            if (_controller.isAnalyzing) _buildLoading(),
            if (_controller.isSendingMessage) _buildSendingMessage(),
            if (_controller.errorMessage != null)
              _buildError(_controller.errorMessage!),
            _buildComposer(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 12, 14, 14),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: _border),
        ),
      ),
      child: Row(
        children: [
          Image.asset(
            _logoAsset,
            width: 42,
            height: 42,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) {
              return Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: _softGreen,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.local_florist_rounded,
                  color: _green,
                  size: 25,
                ),
              );
            },
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Smart Planet',
                  style: SpTypography.titleMd.copyWith(
                    color: _green,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    const Icon(
                      Icons.eco_outlined,
                      size: 13,
                      color: _muted,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        'Plant Doctor',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: SpTypography.labelSm.copyWith(
                          color: _muted,
                        ),
                      ),
                    ),
                    const SizedBox(width: 7),
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: SpColors.onHeroMuted,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        'AI Assistant',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: SpTypography.labelSm.copyWith(
                          color: _green,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SpLanguageButton(),
          _headerButton(
            icon: Icons.add_photo_alternate_outlined,
            tooltip: 'Attach a plant photo',
            onTap: _showImageOptions,
          ),
        ],
      ),
    );
  }

  Widget _headerButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Material(
      color: _pageBg,
      shape: const CircleBorder(
        side: BorderSide(color: _border),
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 42,
          height: 42,
          child: Tooltip(
            message: tooltip,
            child: Icon(icon, color: _green, size: 21),
          ),
        ),
      ),
    );
  }

  Widget _buildWelcome() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 26, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [SpColors.heroStart, SpColors.heroEnd],
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: const [
                BoxShadow(
                  color: SpColors.softShadow,
                  blurRadius: 18,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.auto_awesome,
                        color: SpColors.onHeroMuted,
                        size: 14,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'YOUR PLANT CARE ASSISTANT',
                        style: SpTypography.labelSm.copyWith(
                          color: SpColors.onHeroMuted,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'Let’s help your\nplants thrive.',
                  style: SpTypography.headlineMd.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Ask questions about plant care or upload a leaf '
                  'photo to check for possible problems.',
                  style: SpTypography.bodyMd.copyWith(
                    color: SpColors.onHeroMuted,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 18),
                Material(
                  color: SpColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    onTap: _showImageOptions,
                    borderRadius: BorderRadius.circular(14),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 11,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.document_scanner_outlined,
                            color: _green,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Analyze a plant photo',
                            style: SpTypography.labelMd.copyWith(
                              color: _green,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(width: 5),
                          const Icon(
                            Icons.arrow_forward,
                            size: 15,
                            color: _green,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 27),
          Text(
            'How can I help?',
            style: SpTypography.titleMd.copyWith(
              color: _ink,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Choose a topic to get started',
            style: SpTypography.bodyMd.copyWith(color: _muted),
          ),
          const SizedBox(height: 15),
          _suggestionCard(
            icon: Icons.document_scanner_outlined,
            title: 'Check a plant problem',
            subtitle: 'Help identify possible leaf diseases',
            onTap: _showImageOptions,
          ),
          const SizedBox(height: 10),
          _suggestionCard(
            icon: Icons.water_drop_outlined,
            title: 'Watering advice',
            subtitle: 'Ask how often to water your plants',
            onTap: () => _sendSuggestion(
              'How often should I water my plants?',
            ),
          ),
          const SizedBox(height: 10),
          _suggestionCard(
            icon: Icons.wb_sunny_outlined,
            title: 'Light and placement',
            subtitle: 'Find the right light for your plant',
            onTap: () => _sendSuggestion(
              'How can I choose the right light for my plant?',
            ),
          ),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.info_outline,
                color: _muted,
                size: 16,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  'AI suggestions are estimates. Check important plant '
                  'health decisions against reliable gardening advice.',
                  style: SpTypography.labelSm.copyWith(
                    color: _muted,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _suggestionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: SpColors.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _border),
          ),
          child: Row(
            children: [
              Container(
                width: 45,
                height: 45,
                decoration: BoxDecoration(
                  color: _softGreen,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: _green, size: 22),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: SpTypography.bodyMd.copyWith(
                        color: _ink,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: SpTypography.labelSm.copyWith(
                        color: _muted,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14,
                color: _muted,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChat() {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
      itemCount: _controller.messages.length,
      itemBuilder: (context, index) {
        return _buildMessage(_controller.messages[index]);
      },
    );
  }

  Widget _buildMessage(ChatMessage message) {
    final bool isUser = message.isUser;

    return Padding(
      padding: const EdgeInsets.only(bottom: 17),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment:
            isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!isUser) ...[
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: _softGreen,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.eco_rounded,
                color: _green,
                size: 19,
              ),
            ),
            const SizedBox(width: 9),
          ],
          Flexible(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 310),
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: isUser ? _green : SpColors.surfaceContainerLowest,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(18),
                  topRight: const Radius.circular(18),
                  bottomLeft: Radius.circular(isUser ? 18 : 5),
                  bottomRight: Radius.circular(isUser ? 5 : 18),
                ),
                border: isUser ? null : Border.all(color: _border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (message.imageBytes != null) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.memory(
                        message.imageBytes!,
                        width: 240,
                        height: 180,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const SizedBox(
                          width: 240,
                          height: 100,
                          child: Icon(
                            Icons.image_not_supported_outlined,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  Text(
                    message.text,
                    style: SpTypography.bodyMd.copyWith(
                      color: isUser ? Colors.white : _ink,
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

  Widget _buildLoading() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: SpColors.surfaceContainerLowest,
        border: Border.all(color: _border),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: _green,
            ),
          ),
          const SizedBox(width: 11),
          Text(
            'Checking your plant...',
            style: SpTypography.bodyMd.copyWith(color: _ink),
          ),
        ],
      ),
    );
  }

  Widget _buildSendingMessage() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: SpColors.surfaceContainerLowest,
        border: Border.all(color: _border),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: _green,
            ),
          ),
          const SizedBox(width: 11),
          Text(
            'Sending your message...',
            style: SpTypography.bodyMd.copyWith(color: _ink),
          ),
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
          color: SpColors.danger.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          error,
          style: SpTypography.labelSm.copyWith(
            color: SpColors.danger,
          ),
        ),
      ),
    );
  }

  Widget _buildComposer() {
    final Uint8List? selectedImageBytes = _controller.selectedImageBytes;
    final bool hasSelectedImage =
        _controller.selectedImage != null && selectedImageBytes != null;

    return Container(
      padding: EdgeInsets.fromLTRB(
        14,
        12,
        14,
        12 + MediaQuery.of(context).padding.bottom,
      ),
      decoration: const BoxDecoration(
        color: SpColors.surfaceContainerLowest,
        border: Border(
          top: BorderSide(color: _border),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasSelectedImage) ...[
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _pageBg,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: _border),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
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
                      'Photo attached',
                      style: SpTypography.bodyMd.copyWith(
                        color: _ink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _controller.removeSelectedImage,
                    tooltip: 'Remove photo',
                    icon: const Icon(
                      Icons.close_rounded,
                      color: _muted,
                    ),
                  ),
                ],
              ),
            ),
          ],
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Material(
                color: _softGreen,
                shape: const CircleBorder(),
                child: InkWell(
                  onTap: _controller.isAnalyzing || _controller.isSendingMessage
                      ? null
                      : _showImageOptions,
                  customBorder: const CircleBorder(),
                  child: const SizedBox(
                    width: 44,
                    height: 44,
                    child: Icon(
                      Icons.add_photo_alternate_outlined,
                      color: _green,
                      size: 22,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: TextField(
                  controller: _textController,
                  minLines: 1,
                  maxLines: 4,
                  textCapitalization: TextCapitalization.sentences,
                  onSubmitted: (_) => _sendMessage(),
                  cursorColor: _green,
                  style: SpTypography.bodyMd.copyWith(color: _ink),
                  decoration: InputDecoration(
                    hintText: 'Ask about your plant...',
                    hintStyle: SpTypography.bodyMd.copyWith(
                      color: _muted,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: _border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: _border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(
                        color: _green,
                        width: 1.4,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 9),
              Material(
                color: _green,
                shape: const CircleBorder(),
                child: InkWell(
                  onTap: _controller.isAnalyzing || _controller.isSendingMessage
                      ? null
                      : _sendMessage,
                  customBorder: const CircleBorder(),
                  child: SizedBox(
                    width: 44,
                    height: 44,
                    child: Icon(
                      _controller.isAnalyzing || _controller.isSendingMessage
                          ? Icons.hourglass_top_rounded
                          : Icons.arrow_upward_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Smart Planet | AI-powered plant care',
            style: SpTypography.labelSm.copyWith(
              color: _muted,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}
