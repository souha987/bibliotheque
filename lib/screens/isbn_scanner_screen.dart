import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../sql_helper.dart';
import '../widgets/biblio_theme.dart';
import 'livre_detail_screen.dart';
import 'livre_form_screen.dart';

class IsbnScannerScreen extends StatefulWidget {
  final bool returnScanResult;

  const IsbnScannerScreen({super.key, this.returnScanResult = false});

  @override
  State<IsbnScannerScreen> createState() => _IsbnScannerScreenState();
}

class _IsbnScannerScreenState extends State<IsbnScannerScreen>
    with SingleTickerProviderStateMixin {
  late final MobileScannerController _controller;
  late AnimationController _animController;
  bool _isProcessing = false;
  bool _torchOn = false;
  bool _isCameraSupported = true;

  @override
  void initState() {
    super.initState();
    if (kIsWeb) {
      _isCameraSupported = true;
    } else {
      try {
        _isCameraSupported = Platform.isAndroid || Platform.isIOS || Platform.isMacOS;
      } catch (_) {
        _isCameraSupported = false;
      }
    }

    _controller = MobileScannerController(
      detectionSpeed: DetectionSpeed.normal,
      facing: kIsWeb ? CameraFacing.front : CameraFacing.back,
      torchEnabled: false,
    );

    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _animController.dispose();
    _controller.dispose();
    super.dispose();
  }

  bool _validateIsbn(String raw) {
    final clean = raw.replaceAll('-', '').replaceAll(' ', '');
    if (clean.length == 10 || clean.length == 13) {
      return true;
    }
    return false;
  }

  void _onDetect(BarcodeCapture capture) async {
    if (_isProcessing) return;
    final List<Barcode> barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;

    final rawValue = barcodes.first.rawValue;
    if (rawValue == null || rawValue.trim().isEmpty) return;

    _handleScannedCode(rawValue.trim());
  }

  Future<void> _handleScannedCode(String scannedCode) async {
    if (_isProcessing) return;
    setState(() => _isProcessing = true);

    if (widget.returnScanResult) {
      Navigator.pop(context, scannedCode);
      return;
    }

    try {
      final livre = await SQLHelper.getLivreByIsbn(scannedCode);

      if (!mounted) return;

      if (livre != null) {
        await showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: Colors.white,
            title: const Text('Ouvrage identifié !', style: TextStyle(fontWeight: FontWeight.bold)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  livre.titre,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 4),
                Text('Auteur : ${livre.auteurNomComplet}'),
                Text('Rayon : ${livre.categorieLibelle ?? "Général"}'),
                Text('ISBN : ${livre.isbn}'),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: livre.isDisponible
                        ? BiblioTheme.statusDispoBg
                        : BiblioTheme.statusEmprunteBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    livre.statut,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: livre.isDisponible ? BiblioTheme.statusDispoText : BiblioTheme.statusEmprunteText,
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Autre scan'),
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.visibility_rounded, size: 16),
                label: const Text('Voir la fiche'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: BiblioTheme.primary,
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => LivreDetailScreen(livre: livre)),
                  );
                },
              ),
            ],
          ),
        );
      } else {
        await showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: Colors.white,
            title: const Text('Code détecté', style: TextStyle(fontWeight: FontWeight.bold)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Aucun livre ne correspond à cet ISBN dans votre bibliothèque :'),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(
                      scannedCode,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Annuler'),
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.add_rounded, size: 16),
                label: const Text('Créer ce livre'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: BiblioTheme.primary,
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => LivreFormScreen(initialIsbn: scannedCode),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Erreur de scan : $e");
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  void _showManualEntryDialog() {
    final textController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        title: Row(
          children: [
            const Icon(Icons.keyboard_outlined, color: BiblioTheme.primary),
            const SizedBox(width: 8),
            Text(
              'Saisie Manuelle d\'ISBN',
              style: BiblioTheme.serif(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Entrez le code ISBN à 10 ou 13 chiffres du livre :',
                style: TextStyle(fontSize: 12.5, color: BiblioTheme.textMuted),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: textController,
                keyboardType: TextInputType.text,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: '978-2070388224',
                  prefixIcon: Icon(Icons.qr_code_rounded),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Veuillez saisir un ISBN';
                  if (!_validateIsbn(v)) return 'Format invalide (10 ou 13 chiffres requis)';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              const Text('Codes d\'exemples rapides :', style: TextStyle(fontSize: 11, color: BiblioTheme.textMuted)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  ActionChip(
                    label: const Text('Dune', style: TextStyle(fontSize: 11)),
                    onPressed: () => textController.text = '978-2-07-038822-4',
                  ),
                  ActionChip(
                    label: const Text('1984', style: TextStyle(fontSize: 11)),
                    onPressed: () => textController.text = '978-2070368228',
                  ),
                  ActionChip(
                    label: const Text('Sapiens', style: TextStyle(fontSize: 11)),
                    onPressed: () => textController.text = '978-2226257017',
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: BiblioTheme.primary,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              if (formKey.currentState!.validate()) {
                final code = textController.text.trim();
                Navigator.pop(ctx);
                _handleScannedCode(code);
              }
            },
            child: const Text('Rechercher'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Caméra en direct (Web & Mobile)
          if (_isCameraSupported)
            Positioned.fill(
              child: MobileScanner(
                controller: _controller,
                onDetect: _onDetect,
                errorBuilder: (context, error, child) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.videocam_off_rounded, color: Colors.amber, size: 54),
                          const SizedBox(height: 14),
                          const Text(
                            'Caméra inaccessible',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Vérifiez que votre navigateur autorise l\'accès à la webcam :',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.white70, fontSize: 13),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            icon: const Icon(Icons.refresh_rounded, size: 18),
                            label: const Text('Réactiver la caméra'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: BiblioTheme.primary,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: () {
                              _controller.start();
                            },
                          ),
                          const SizedBox(height: 10),
                          OutlinedButton.icon(
                            icon: const Icon(Icons.keyboard_alt_outlined, size: 18),
                            label: const Text('Saisir l\'ISBN manuellement'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: const BorderSide(color: Colors.white60),
                            ),
                            onPressed: _showManualEntryDialog,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            )
          else
            Positioned.fill(
              child: Container(
                color: Colors.black,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.qr_code_scanner_rounded, color: Colors.white38, size: 54),
                      const SizedBox(height: 12),
                      const Text(
                        'Caméra non disponible',
                        style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Utilisez la saisie manuelle ci-dessous',
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // Voile sombre semi-transparent
          Container(
            color: Colors.black.withValues(alpha: 0.35),
          ),

          // En-tête : "<", "Scanner un ISBN" + RainbowBar + Bouton Saisie manuelle
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Spacer(),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Scanner un ISBN',
                        style: BiblioTheme.serif(fontSize: 20, color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 5),
                      const RainbowBar(width: 40, height: 3),
                    ],
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.keyboard_alt_outlined, color: Colors.white, size: 24),
                    tooltip: 'Saisie manuelle',
                    onPressed: _showManualEntryDialog,
                  ),
                ],
              ),
            ),
          ),

          // Viseur carré avec coins blancs de la maquette Screen 9
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 240,
                  height: 240,
                  child: Stack(
                    children: [
                      // Coin supérieur gauche
                      Positioned(
                        top: 0,
                        left: 0,
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: const BoxDecoration(
                            border: Border(
                              top: BorderSide(color: Colors.white, width: 4),
                              left: BorderSide(color: Colors.white, width: 4),
                            ),
                          ),
                        ),
                      ),
                      // Coin supérieur droit
                      Positioned(
                        top: 0,
                        right: 0,
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: const BoxDecoration(
                            border: Border(
                              top: BorderSide(color: Colors.white, width: 4),
                              right: BorderSide(color: Colors.white, width: 4),
                            ),
                          ),
                        ),
                      ),
                      // Coin inférieur gauche
                      Positioned(
                        bottom: 0,
                        left: 0,
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: const BoxDecoration(
                            border: Border(
                              bottom: BorderSide(color: Colors.white, width: 4),
                              left: BorderSide(color: Colors.white, width: 4),
                            ),
                          ),
                        ),
                      ),
                      // Coin inférieur droit
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: const BoxDecoration(
                            border: Border(
                              bottom: BorderSide(color: Colors.white, width: 4),
                              right: BorderSide(color: Colors.white, width: 4),
                            ),
                          ),
                        ),
                      ),

                      // Laser de scan animé
                      AnimatedBuilder(
                        animation: _animController,
                        builder: (context, child) {
                          return Positioned(
                            top: 20 + _animController.value * 200,
                            left: 10,
                            right: 10,
                            child: Container(
                              height: 2.5,
                              color: BiblioTheme.primary,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Scannez le code-barres ISBN',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Astuce webcam : tenez le livre à environ 20-25 cm bien éclairé\nsans trop le rapprocher pour éviter le flou de mise au point.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11.5,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 16),

                // Bouton de saisie manuelle de secours
                OutlinedButton.icon(
                  icon: const Icon(Icons.edit_note_rounded, size: 18),
                  label: const Text('Saisir l\'ISBN manuellement'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white70),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                  onPressed: _showManualEntryDialog,
                ),
              ],
            ),
          ),

          // Boutons de contrôle (Torche & Changement de caméra)
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Bouton Torche
                InkWell(
                  onTap: () {
                    if (_isCameraSupported) {
                      setState(() => _torchOn = !_torchOn);
                      _controller.toggleTorch();
                    } else {
                      _showManualEntryDialog();
                    }
                  },
                  borderRadius: BorderRadius.circular(30),
                  child: Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white.withValues(alpha: 0.6), width: 1.5),
                      color: _torchOn ? Colors.white.withValues(alpha: 0.3) : Colors.black.withValues(alpha: 0.3),
                    ),
                    child: Icon(
                      _torchOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                // Bouton Changement de caméra (Avant / Arrière)
                InkWell(
                  onTap: () {
                    if (_isCameraSupported) {
                      _controller.switchCamera();
                    }
                  },
                  borderRadius: BorderRadius.circular(30),
                  child: Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white.withValues(alpha: 0.6), width: 1.5),
                      color: Colors.black.withValues(alpha: 0.3),
                    ),
                    child: const Icon(
                      Icons.cameraswitch_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
