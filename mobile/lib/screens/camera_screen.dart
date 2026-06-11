import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile/main.dart';
import 'package:mobile/screens/result_screen.dart';
import 'package:mobile/widgets/glass_card.dart';

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  final ImagePicker _picker = ImagePicker();
  bool _isPicking = false;

  Future<void> _pickAndNavigate(ImageSource source) async {
    if (_isPicking) return;
    setState(() => _isPicking = true);

    try {
      final XFile? photo = await _picker.pickImage(
        source: source,
        maxWidth: 1080,
        maxHeight: 1080,
        imageQuality: 85,
      );
      if (photo == null) return;

      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ResultScreen(imagePath: photo.path),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('选图失败: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isPicking = false);
    }
  }





  Widget _buildSecondaryButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GlassCard(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      backgroundColor: Colors.white.withValues(alpha: 0.18),
      border: Border.all(color: Colors.white.withValues(alpha: 0.72), width: 1.2),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.04),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
        BoxShadow(
          color: Colors.white.withValues(alpha: 0.60),
          blurRadius: 1,
          offset: const Offset(-0.5, -0.5),
        ),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: Colors.blueGrey.shade700),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Colors.blueGrey.shade700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appStateNotifier = AppThemeController.of(context);
    
    return ValueListenableBuilder<AppState>(
      valueListenable: appStateNotifier,
      builder: (context, appState, _) {
        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            title: const Text('拍照识物'),
            centerTitle: true,
          ),
          body: LiquidGlassBackground(
            child: SafeArea(
              child: Column(
                children: [
                  const Spacer(flex: 2),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _isPicking
                        ? const CircularProgressIndicator()
                        : GlassCard(
                            padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
                            borderRadius: BorderRadius.circular(32),
                            backgroundColor: Colors.white.withValues(alpha: 0.08),
                            child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.auto_awesome_rounded, size: 42, color: Theme.of(context).colorScheme.primary),
                              const SizedBox(height: 12),
                              Text(
                                'AI 拍照识物',
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '拍照或从相册选择商品图片，AI 帮你识别商品并比价',
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 13, color: Colors.blueGrey.shade600, height: 1.5),
                              ),
                              const SizedBox(height: 20),
                              SizedBox(
                                width: double.infinity,
                                child: _buildSecondaryButton(
                                  icon: Icons.camera_alt,
                                  label: '拍照识别',
                                  onTap: () => _pickAndNavigate(ImageSource.camera),
                                ),
                              ),
                              const SizedBox(height: 12),
                              SizedBox(
                                width: double.infinity,
                                child: _buildSecondaryButton(
                                  icon: Icons.photo_library,
                                  label: '从相册选择',
                                  onTap: () => _pickAndNavigate(ImageSource.gallery),
                                ),
                              ),
                            ],
                          ),
                        ),
                  ),
                  const Spacer(flex: 3),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
