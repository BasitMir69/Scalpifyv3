import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/routes/app_router.dart';
import '../services/hair_journey_api_service.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  CameraController? _cameraController;
  final ImagePicker _imagePicker = ImagePicker();
  final HairJourneyApiService _hairJourneyApiService = HairJourneyApiService();
  List<CameraDescription> _cameras = const [];

  bool _isInitializing = true;
  bool _isPermissionDenied = false;
  bool _isFrontCamera = false;
  bool _isInitializingCameraOp = false;
  bool _isDisposed = false;
  bool _isProcessingImage = false;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    if (_isInitializingCameraOp || _isDisposed) return;

    _isInitializingCameraOp = true;
    try {
      setState(() {
        _isInitializing = true;
        _isPermissionDenied = false;
      });

      final cameras = await availableCameras();
      _cameras = cameras;
      if (cameras.isEmpty) {
        if (!mounted) return;
        setState(() {
          _isPermissionDenied = true;
          _isInitializing = false;
        });
        return;
      }

      final desiredLens =
          _isFrontCamera ? CameraLensDirection.front : CameraLensDirection.back;

      final selected = cameras.firstWhere(
        (c) => c.lensDirection == desiredLens,
        orElse: () => cameras.first,
      );

      final previousController = _cameraController;

      final newController = CameraController(
        selected,
        ResolutionPreset.high,
        enableAudio: false,
      );

      await newController.initialize();
      if (_isDisposed) {
        await _safeDisposeController(newController);
        return;
      }

      _cameraController = newController;

      await _safeDisposeController(previousController);

      if (!mounted) return;
      setState(() {
        _isInitializing = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isPermissionDenied = true;
        _isInitializing = false;
      });
    } finally {
      _isInitializingCameraOp = false;
    }
  }

  Future<void> _safeDisposeController(CameraController? controller) async {
    if (controller == null) return;

    try {
      if (controller.value.isInitialized) {
        await controller.dispose();
      }
    } catch (_) {
      // CameraX can throw if dispose races with preview surface lifecycle.
    }
  }

  Future<void> _toggleCamera() async {
    final hasFront = _cameras.any(
      (c) => c.lensDirection == CameraLensDirection.front,
    );
    if (!hasFront) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Front camera is not available.')),
        );
      }
      return;
    }

    setState(() {
      _isFrontCamera = !_isFrontCamera;
    });
    await _initializeCamera();
  }

  Future<void> _takePhoto() async {
    final controller = _cameraController;
    if (controller == null || !controller.value.isInitialized) {
      return;
    }

    try {
      final photo = await controller.takePicture();
      await _generateHairJourney(File(photo.path));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  Future<void> _pickFromGallery() async {
    try {
      final image = await _imagePicker.pickImage(source: ImageSource.gallery);
      if (image == null || !mounted) return;
      await _generateHairJourney(File(image.path));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  Future<void> _generateHairJourney(File imageFile) async {
    if (_isProcessingImage) return;

    setState(() {
      _isProcessingImage = true;
    });

    try {
      final result =
          await _hairJourneyApiService.generateHairJourney(imageFile);
      if (!mounted) return;
      await context.push(
        AppRoutes.hairJourneyResult,
        extra: result,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Could not generate hair journey: $e',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isProcessingImage = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _safeDisposeController(_cameraController);
    _cameraController = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        onPressed: () {
                          if (context.canPop()) {
                            context.pop();
                          } else {
                            context.go(AppRoutes.home);
                          }
                        },
                        icon: const Icon(Icons.close, color: Colors.white),
                      ),
                      const Text(
                        'Scan Hair',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      IconButton(
                        onPressed: _toggleCamera,
                        icon: Icon(
                          _isFrontCamera
                              ? Icons.camera_front_rounded
                              : Icons.camera_rear_rounded,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(child: _buildCameraPreview()),
                Container(
                  color: Colors.black,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                  child: Column(
                    children: [
                      const Column(
                        children: [
                          Text(
                            'Position your scalp in frame',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Good lighting gives better results',
                            style: TextStyle(
                              color: Color(0xFF888A8E),
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: _pickFromGallery,
                              style: OutlinedButton.styleFrom(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                side: const BorderSide(
                                    color: Colors.white, width: 1.5),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text(
                                'Gallery',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _takePhoto,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: Colors.black,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text(
                                'Take Photo',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                _buildBottomNav(context, scheme),
              ],
            ),
            if (_isProcessingImage)
              Container(
                color: Colors.black.withValues(alpha: 0.72),
                child: const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(color: Colors.white),
                      SizedBox(height: 16),
                      Text(
                        'Generating your 4-month journey...',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCameraPreview() {
    if (_isPermissionDenied) {
      return Container(
        color: Colors.black87,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.camera_alt_outlined,
                  color: Colors.white54, size: 64),
              const SizedBox(height: 16),
              const Text(
                'Camera permission denied',
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _initializeCamera,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                ),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (_isInitializing) {
      return Container(
        color: Colors.black87,
        child: const Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    }

    final controller = _cameraController;
    if (controller == null || !controller.value.isInitialized) {
      return Container(color: Colors.black87);
    }

    return Container(
      color: Colors.black,
      child: Stack(
        children: [
          CameraPreview(controller),
          Positioned.fill(
            child: Align(
              alignment: Alignment.center,
              child: Container(
                width: MediaQuery.of(context).size.width * 0.65,
                height: MediaQuery.of(context).size.width * 0.85,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.3),
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: Center(
              child: Icon(
                Icons.photo_camera_outlined,
                color: Colors.white.withValues(alpha: 0.4),
                size: 56,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav(BuildContext context, ColorScheme scheme) {
    return Container(
      height: 84,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(
          top: BorderSide(color: scheme.onSurface.withValues(alpha: 0.1)),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _NavItem(
            icon: Icons.home_filled,
            label: 'Home',
            onTap: () => context.go(AppRoutes.home),
          ),
          _NavItem(
            icon: Icons.medical_services_outlined,
            label: 'Treatment',
            onTap: () => context.go(AppRoutes.treatment),
          ),
          _NavItem(
            icon: Icons.smart_toy_outlined,
            label: 'Ask AI',
            onTap: () => context.go(AppRoutes.askAi),
          ),
          const _NavItem(
            icon: Icons.photo_camera_outlined,
            label: 'Scan',
            active: true,
            highlighted: true,
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    this.active = false,
    this.highlighted = false,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final bool highlighted;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fg =
        active ? scheme.onSurface : scheme.onSurface.withValues(alpha: 0.55);

    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 50,
            height: 38,
            decoration: BoxDecoration(
              color: highlighted ? scheme.onSurface : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            child:
                Icon(icon, color: highlighted ? scheme.surface : fg, size: 23),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: TextStyle(
              color: fg,
              fontSize: 12,
              fontWeight: active ? FontWeight.w700 : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
