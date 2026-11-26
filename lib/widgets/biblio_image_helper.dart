import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';

/// Helper pour sélectionner et afficher des images
class BiblioImageHelper {
  /// Ouvre le sélecteur d'images de l'appareil
  static Future<String?> pickImageFromDevice() async {
    try {
      final picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );
      if (image != null) {
        final bytes = await image.readAsBytes();
        return base64Encode(bytes);
      }
      return null;
    } catch (e) {
      Fluttertoast.showToast(msg: "Erreur lors de la sélection : $e");
      return null;
    }
  }

  /// Affiche l'image quel que soit son format (HTTP, Asset ou Base64)
  static Widget buildImage(
    String? source, {
    double? width,
    double? height,
    BoxFit fit = BoxFit.cover,
    Widget? placeholder,
    BorderRadius? borderRadius,
  }) {
    Widget content;
    final clean = source?.trim() ?? '';

    if (clean.isEmpty) {
      content = placeholder ?? const SizedBox.shrink();
    } else if (clean.startsWith('http://') || clean.startsWith('https://')) {
      content = Image.network(
        clean,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, __, ___) => placeholder ?? const SizedBox.shrink(),
      );
    } else if (clean.startsWith('assets/')) {
      content = Image.asset(
        clean,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, __, ___) => placeholder ?? const SizedBox.shrink(),
      );
    } else {
      try {
        String base64Data = clean;
        if (clean.contains(',')) {
          base64Data = clean.split(',').last;
        }
        final Uint8List bytes = base64Decode(base64Data);
        content = Image.memory(
          bytes,
          width: width,
          height: height,
          fit: fit,
          errorBuilder: (_, __, ___) => placeholder ?? const SizedBox.shrink(),
        );
      } catch (_) {
        content = placeholder ?? const SizedBox.shrink();
      }
    }

    if (borderRadius != null) {
      return ClipRRect(
        borderRadius: borderRadius,
        child: content,
      );
    }
    return content;
  }
}
