import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:pdfx/pdfx.dart';

class PanOcrService {
  final TextRecognizer _latinRecognizer = TextRecognizer(
    script: TextRecognitionScript.latin,
  );

  final TextRecognizer _devanagiriRecognizer = TextRecognizer(
    script: TextRecognitionScript.devanagiri,
  );

  // ------------------------------------------------------------
  // EXTRACT TEXT
  // ------------------------------------------------------------

  /// Extracts all text from the given PAN image or PDF.
  Future<String> extractText(String documentPath) async {
    try {
      final File documentFile = File(documentPath);

      debugPrint('PAN OCR DOCUMENT PATH: $documentPath');
      debugPrint(
        'PAN OCR DOCUMENT EXISTS: ${await documentFile.exists()}',
      );

      if (!await documentFile.exists()) {
        throw Exception(
          'PAN document does not exist: $documentPath',
        );
      }

      final String extension =
      documentPath.split('.').last.toLowerCase();

      if (extension == 'pdf') {
        return await _extractTextFromPdf(documentPath);
      }

      return await _extractTextFromImage(documentPath);
    } catch (e, stackTrace) {
      debugPrint('============= PAN OCR ERROR ====================');
      debugPrint(e.toString());
      debugPrint(stackTrace.toString());
      debugPrint('================================================');

      throw Exception(
        'Failed to extract text from PAN: $e',
      );
    }
  }

  // ------------------------------------------------------------
  // PDF OCR
  // ------------------------------------------------------------

  Future<String> _extractTextFromPdf(String pdfPath) async {
    PdfDocument? document;

    final List<String> allPageTexts = [];

    try {
      debugPrint('============= PAN PDF OCR START =============');
      debugPrint('PDF PATH: $pdfPath');

      document = await PdfDocument.openFile(pdfPath);

      final int pageCount = document.pagesCount;

      debugPrint('PDF PAGE COUNT: $pageCount');

      for (int pageNumber = 1;
      pageNumber <= pageCount;
      pageNumber++) {
        PdfPage? page;
        File? temporaryImageFile;

        try {
          debugPrint(
            '========== PROCESSING PAN PDF PAGE '
                '$pageNumber ==========',
          );

          page = await document.getPage(pageNumber);

          const double scale = 2.0;

          final double renderWidth = page.width * scale;
          final double renderHeight = page.height * scale;

          final PdfPageImage? pageImage = await page.render(
            width: renderWidth,
            height: renderHeight,
            format: PdfPageImageFormat.png,
          );

          if (pageImage == null) {
            throw Exception(
              'Failed to render PDF page $pageNumber as an image.',
            );
          }

          debugPrint(
            'PAN PDF PAGE RENDERED: '
                '${pageImage.width} x ${pageImage.height}',
          );

          final String temporaryPath =
              '${Directory.systemTemp.path}/pan_page_'
              '${DateTime.now().microsecondsSinceEpoch}_$pageNumber.png';

          temporaryImageFile = File(temporaryPath);

          await temporaryImageFile.writeAsBytes(
            pageImage.bytes,
            flush: true,
          );

          debugPrint(
            'PAN TEMP IMAGE PATH: ${temporaryImageFile.path}',
          );

          final String pageText =
          await _extractTextFromImage(
            temporaryImageFile.path,
          );

          if (pageText.trim().isNotEmpty) {
            allPageTexts.add(pageText);
          }
        } catch (e, stackTrace) {
          debugPrint(
            '========== PAN PDF PAGE '
                '$pageNumber ERROR ==========',
          );
          debugPrint(e.toString());
          debugPrint(stackTrace.toString());
          debugPrint('===============================================');
        } finally {
          try {
            await page?.close();
          } catch (e) {
            debugPrint(
              'PAN PDF PAGE CLOSE ERROR: $e',
            );
          }

          if (temporaryImageFile != null) {
            try {
              if (await temporaryImageFile.exists()) {
                await temporaryImageFile.delete();
              }
            } catch (e) {
              debugPrint(
                'PAN TEMP IMAGE DELETE ERROR: $e',
              );
            }
          }
        }
      }

      final String combinedText =
      allPageTexts.join('\n');

      debugPrint(
        '============= FINAL PAN PDF OCR =============',
      );
      debugPrint(combinedText);
      debugPrint(
        '=============================================',
      );

      if (combinedText.trim().isEmpty) {
        throw Exception(
          'No readable text was found in the PAN PDF.',
        );
      }

      return combinedText;
    } finally {
      try {
        await document?.close();
      } catch (e) {
        debugPrint(
          'PAN PDF CLOSE ERROR: $e',
        );
      }
    }
  }

  // ------------------------------------------------------------
  // IMAGE OCR
  // ------------------------------------------------------------

  Future<String> _extractTextFromImage(
      String imagePath,
      ) async {
    final File imageFile = File(imagePath);

    debugPrint(
      'PAN OCR IMAGE PATH: $imagePath',
    );

    debugPrint(
      'PAN OCR FILE EXISTS: ${await imageFile.exists()}',
    );

    if (!await imageFile.exists()) {
      throw Exception(
        'PAN image file does not exist: $imagePath',
      );
    }

    final InputImage inputImage =
    InputImage.fromFile(imageFile);

    // ----------------------------------------------------------
    // LATIN OCR
    // ----------------------------------------------------------

    final RecognizedText latinText =
    await _latinRecognizer.processImage(
      inputImage,
    );

    debugPrint(
      '================ PAN LATIN OCR ================',
    );

    for (final line in latinText.text.split('\n')) {
      debugPrint(
        'PAN LATIN OCR LINE: $line',
      );
    }

    debugPrint(
      '================================================',
    );

    // ----------------------------------------------------------
    // DEVANAGARI OCR
    // ----------------------------------------------------------

    String devanagiriTextValue = '';

    try {
      final RecognizedText devanagiriText =
      await _devanagiriRecognizer.processImage(
        inputImage,
      );

      devanagiriTextValue =
          devanagiriText.text;

      debugPrint(
        '============= PAN DEVANAGARI OCR =============',
      );

      for (final line
      in devanagiriText.text.split('\n')) {
        debugPrint(
          'PAN DEVANAGARI OCR LINE: $line',
        );
      }

      debugPrint(
        '================================================',
      );
    } catch (e, stackTrace) {
      debugPrint(
        '========== PAN DEVANAGARI OCR ERROR ===========',
      );
      debugPrint(e.toString());
      debugPrint(stackTrace.toString());
      debugPrint(
        '================================================',
      );
    }

    // ----------------------------------------------------------
    // COMBINE OCR
    // ----------------------------------------------------------

    final String combinedText = [
      latinText.text,
      devanagiriTextValue,
    ].where(
          (text) => text.trim().isNotEmpty,
    ).join('\n');

    debugPrint(
      '=============== COMBINED PAN OCR ===============',
    );
    debugPrint(combinedText);
    debugPrint(
      '=================================================',
    );

    return combinedText;
  }

  // ------------------------------------------------------------
  // EXTRACT PAN DETAILS
  // ------------------------------------------------------------

  Map<String, String?> extractPanDetails(
      String text,
      ) {
    final normalizedText = text
        .replaceAll('\r', '\n')
        .replaceDevanagariDigits();

    debugPrint(
      '============= PAN DETAILS EXTRACTION =============',
    );
    debugPrint(normalizedText);
    debugPrint(
      '===================================================',
    );

    return {
      'name': _extractName(normalizedText),
      'fatherName': _extractFatherName(normalizedText),
      'dateOfBirth': _extractDateOfBirth(normalizedText),
      'panNumber': _extractPanNumber(normalizedText),
    };
  }

  // ------------------------------------------------------------
  // NAME
  // ------------------------------------------------------------

  String? _extractName(
      String text,
      ) {
    final lines = text
        .split('\n')
        .map(
          (line) => line.trim(),
    )
        .where(
          (line) => line.isNotEmpty,
    )
        .toList();

    // ----------------------------------------------------------
    // 1. LABEL BASED NAME
    // ----------------------------------------------------------

    for (int i = 0; i < lines.length; i++) {
      final String upper =
      lines[i].toUpperCase();

      if (upper == 'NAME' ||
          upper.startsWith('NAME:') ||
          upper.startsWith('NAME ') ||
          lines[i] == 'नाम' ||
          lines[i].startsWith('नाम:') ||
          lines[i].startsWith('नाम ')) {
        if (i + 1 < lines.length) {
          final String possibleName =
          lines[i + 1].trim();

          if (_looksLikePersonName(
            possibleName,
          )) {
            return possibleName;
          }
        }
      }

      if (upper.contains('NAME:') ||
          lines[i].contains('नाम:')) {
        final List<String> parts =
        lines[i].split(
          RegExp(r'[:\-]'),
        );

        if (parts.length > 1) {
          final String possibleName =
          parts.sublist(1).join(' ').trim();

          if (_looksLikePersonName(
            possibleName,
          )) {
            return possibleName;
          }
        }
      }
    }

    // ----------------------------------------------------------
    // 2. PAN CARD POSITION / CONTENT FALLBACK
    // ----------------------------------------------------------

    for (int i = 0; i < lines.length; i++) {
      final String line = lines[i];

      final String upper =
      line.toUpperCase();

      if (upper.contains('INCOME TAX') ||
          upper.contains('GOVERNMENT') ||
          upper.contains('INDIA') ||
          upper.contains('PERMANENT ACCOUNT') ||
          upper.contains('PAN') ||
          upper.contains('DATE OF BIRTH') ||
          upper.contains('DOB') ||
          upper.contains('FATHER') ||
          upper.contains('SIGNATURE') ||
          _looksLikePanNumber(line) ||
          _looksLikeDate(line)) {
        continue;
      }

      if (_looksLikePersonName(line)) {
        return line;
      }
    }

    return null;
  }

  // ------------------------------------------------------------
  // FATHER NAME
  // ------------------------------------------------------------

  String? _extractFatherName(
      String text,
      ) {
    final lines = text
        .split('\n')
        .map(
          (line) => line.trim(),
    )
        .where(
          (line) => line.isNotEmpty,
    )
        .toList();

    // ----------------------------------------------------------
    // 1. LABEL BASED FATHER NAME
    // ----------------------------------------------------------

    for (int i = 0; i < lines.length; i++) {
      final String upper =
      lines[i].toUpperCase();

      if (upper == 'FATHER' ||
          upper == 'FATHER NAME' ||
          upper == "FATHER'S NAME" ||
          upper == 'FATHER NAME:' ||
          upper.startsWith('FATHER:') ||
          upper.startsWith('FATHER NAME:') ||
          upper.startsWith("FATHER'S NAME:") ||
          lines[i] == 'पिता' ||
          lines[i].startsWith('पिता:') ||
          lines[i].startsWith('पिता ')) {
        if (i + 1 < lines.length) {
          final String possibleName =
          lines[i + 1].trim();

          if (_looksLikePersonName(
            possibleName,
          )) {
            return possibleName;
          }
        }
      }

      // Example:
      // Father's Name: RAJESH SHARMA

      if (upper.contains('FATHER') ||
          lines[i].contains('पिता')) {
        final List<String> parts =
        lines[i].split(
          RegExp(r'[:\-]'),
        );

        if (parts.length > 1) {
          final String possibleName =
          parts.sublist(1).join(' ').trim();

          if (_looksLikePersonName(
            possibleName,
          )) {
            return possibleName;
          }
        }
      }
    }

    // ----------------------------------------------------------
    // 2. FALLBACK
    //
    // PAN cards generally contain:
    //
    // NAME
    // FATHER NAME
    // DOB
    // PAN NUMBER
    //
    // If labels are badly recognized, use the position of
    // person-name lines around the PAN number.
    // ----------------------------------------------------------

    final List<String> possibleNames = [];

    for (final line in lines) {
      if (!_looksLikePersonName(line)) {
        continue;
      }

      final String upper =
      line.toUpperCase();

      if (upper == 'NAME' ||
          upper == 'FATHER' ||
          upper == 'FATHER NAME') {
        continue;
      }

      possibleNames.add(line);
    }

    if (possibleNames.length >= 2) {
      return possibleNames[1];
    }

    return null;
  }

  // ------------------------------------------------------------
  // DATE OF BIRTH
  // ------------------------------------------------------------

  String? _extractDateOfBirth(
      String text,
      ) {
    // ----------------------------------------------------------
    // Normal date formats:
    //
    // 15/08/2005
    // 15-08-2005
    // 15.08.2005
    // ----------------------------------------------------------

    final RegExp dobRegex = RegExp(
      r'(?:DOB|D\.O\.B|DATE OF BIRTH|'
      r'DATEOFBIRTH|जन्म तिथि|जन्मतिथि)?'
      r'\s*[:\-]?\s*'
      r'(\d{1,2}[\/\-.]\d{1,2}[\/\-.]\d{4})',
      caseSensitive: false,
    );

    final RegExpMatch? match =
    dobRegex.firstMatch(text);

    if (match != null) {
      return match.group(1);
    }

    // ----------------------------------------------------------
    // Search line by line
    // ----------------------------------------------------------

    final lines = text
        .split('\n')
        .map(
          (line) => line.trim(),
    )
        .where(
          (line) => line.isNotEmpty,
    )
        .toList();

    for (final line in lines) {
      final RegExpMatch? dateMatch =
      RegExp(
        r'\b\d{1,2}[\/\-.]\d{1,2}[\/\-.]\d{4}\b',
      ).firstMatch(line);

      if (dateMatch != null) {
        return dateMatch.group(0);
      }
    }

    return null;
  }

  // ------------------------------------------------------------
  // PAN NUMBER
  // ------------------------------------------------------------

  String? _extractPanNumber(
      String text,
      ) {
    final lines = text
        .split('\n')
        .map(
          (line) => line.trim(),
    )
        .where(
          (line) => line.isNotEmpty,
    )
        .toList();

    debugPrint(
      '============= PAN NUMBER SEARCH =============',
    );

    // ----------------------------------------------------------
    // 1. SEARCH LINE BY LINE
    // ----------------------------------------------------------

    for (final line in lines) {
      final String cleaned =
      line.toUpperCase().replaceAll(
        RegExp(r'[^A-Z0-9]'),
        '',
      );

      final RegExpMatch? match =
      RegExp(
        r'(?<![A-Z0-9])[A-Z]{5}[0-9]{4}[A-Z](?![A-Z0-9])',
      ).firstMatch(
        line.toUpperCase(),
      );

      if (match != null) {
        final String candidate =
        match.group(0)!;

        if (_isValidPanCandidate(
          candidate,
        )) {
          debugPrint(
            'PAN FOUND: $candidate',
          );

          return candidate;
        }
      }

      // --------------------------------------------------------
      // OCR sometimes removes spaces or adds unwanted symbols.
      // Try the cleaned version as well.
      // --------------------------------------------------------

      final RegExpMatch? cleanedMatch =
      RegExp(
        r'[A-Z]{5}[0-9]{4}[A-Z]',
      ).firstMatch(cleaned);

      if (cleanedMatch != null) {
        final String candidate =
        cleanedMatch.group(0)!;

        if (_isValidPanCandidate(
          candidate,
        )) {
          debugPrint(
            'PAN FOUND FROM CLEANED LINE: '
                '$candidate',
          );

          return candidate;
        }
      }
    }

    // ----------------------------------------------------------
    // 2. SEARCH COMPLETE OCR TEXT
    // ----------------------------------------------------------

    final String upperText =
    text.toUpperCase();

    final RegExpMatch? fullMatch =
    RegExp(
      r'(?<![A-Z0-9])[A-Z]{5}[0-9]{4}[A-Z](?![A-Z0-9])',
    ).firstMatch(upperText);

    if (fullMatch != null) {
      final String candidate =
      fullMatch.group(0)!;

      if (_isValidPanCandidate(
        candidate,
      )) {
        debugPrint(
          'PAN FOUND FROM FULL TEXT: '
              '$candidate',
        );

        return candidate;
      }
    }

    // ----------------------------------------------------------
    // 3. OCR FALLBACK
    //
    // Sometimes ML Kit may read a PAN card as:
    //
    // ABCDE 1234 F
    //
    // or:
    //
    // ABCDE-1234-F
    //
    // or:
    //
    // ABCDE
    // 1234
    // F
    //
    // Try to reconstruct it.
    // ----------------------------------------------------------

    final String compactText =
    upperText.replaceAll(
      RegExp(r'[^A-Z0-9]'),
      '',
    );

    final RegExpMatch? compactMatch =
    RegExp(
      r'[A-Z]{5}[0-9]{4}[A-Z]',
    ).firstMatch(compactText);

    if (compactMatch != null) {
      final String candidate =
      compactMatch.group(0)!;

      if (_isValidPanCandidate(
        candidate,
      )) {
        debugPrint(
          'PAN FOUND FROM COMPACT TEXT: '
              '$candidate',
        );

        return candidate;
      }
    }

    debugPrint(
      'PAN NUMBER NOT FOUND',
    );

    debugPrint(
      '=============================================',
    );

    return null;
  }

  // ------------------------------------------------------------
  // VALID PAN NUMBER
  // ------------------------------------------------------------

  bool _isValidPanCandidate(
      String pan,
      ) {
    final String normalized =
    pan.toUpperCase().replaceAll(
      RegExp(r'[^A-Z0-9]'),
      '',
    );

    if (normalized.length != 10) {
      return false;
    }

    // Standard PAN format:
    //
    // 5 letters
    // 4 digits
    // 1 letter
    //
    // Example:
    // ABCDE1234F

    if (!RegExp(
      r'^[A-Z]{5}[0-9]{4}[A-Z]$',
    ).hasMatch(normalized)) {
      return false;
    }

    // Reject obviously bad OCR values such as:
    //
    // AAAAA1111A
    // BBBBB2222B
    //
    final firstFive =
    normalized.substring(0, 5);

    final middleFour =
    normalized.substring(5, 9);

    final lastLetter =
    normalized.substring(9);

    if (RegExp(
      r'^([A-Z])\1{4}$',
    ).hasMatch(firstFive)) {
      return false;
    }

    if (RegExp(
      r'^([0-9])\1{3}$',
    ).hasMatch(middleFour)) {
      return false;
    }

    if (RegExp(
      r'^([A-Z])$',
    ).hasMatch(lastLetter) &&
        firstFive == 'XXXXX') {
      return false;
    }

    return true;
  }

  // ------------------------------------------------------------
  // PAN NUMBER CHECK
  // ------------------------------------------------------------

  bool _looksLikePanNumber(
      String text,
      ) {
    final String cleaned =
    text.toUpperCase().replaceAll(
      RegExp(r'[^A-Z0-9]'),
      '',
    );

    return RegExp(
      r'^[A-Z]{5}[0-9]{4}[A-Z]$',
    ).hasMatch(cleaned);
  }

  // ------------------------------------------------------------
  // DATE CHECK
  // ------------------------------------------------------------

  bool _looksLikeDate(
      String text,
      ) {
    return RegExp(
      r'\d{1,2}[\/\-.]\d{1,2}[\/\-.]\d{4}',
    ).hasMatch(text);
  }

  // ------------------------------------------------------------
  // PERSON NAME CHECK
  // ------------------------------------------------------------

  bool _looksLikePersonName(
      String text,
      ) {
    final String cleaned =
    text.trim();

    if (cleaned.isEmpty) {
      return false;
    }

    // Reject long lines that are unlikely to be a name.

    if (cleaned.length > 60) {
      return false;
    }

    // Reject lines containing numbers.

    if (RegExp(
      r'\d',
    ).hasMatch(cleaned)) {
      return false;
    }

    // Reject obvious PAN-card labels.

    final String upper =
    cleaned.toUpperCase();

    if (upper.contains('INCOME TAX') ||
        upper.contains('GOVERNMENT') ||
        upper.contains('INDIA') ||
        upper.contains('PERMANENT ACCOUNT') ||
        upper == 'PAN' ||
        upper == 'NAME' ||
        upper == 'FATHER' ||
        upper == 'FATHER NAME' ||
        upper == 'DATE OF BIRTH' ||
        upper == 'DOB' ||
        upper == 'SIGNATURE') {
      return false;
    }

    final RegExp nameRegex = RegExp(
      r"^(?:[A-Za-z\u0900-\u097F]+)"
      r"(?:[\s'-][A-Za-z\u0900-\u097F]+){1,4}$",
    );

    return nameRegex.hasMatch(cleaned);
  }

  // ------------------------------------------------------------
  // DISPOSE
  // ------------------------------------------------------------

  Future<void> dispose() async {
    await _latinRecognizer.close();
    await _devanagiriRecognizer.close();
  }
}

// --------------------------------------------------------------
// DEVANAGARI DIGITS
// --------------------------------------------------------------

extension PanDevanagariDigitExtension on String {
  String replaceDevanagariDigits() {
    const devanagariDigits =
        '०१२३४५६७८९';

    const englishDigits =
        '0123456789';

    String result = this;

    for (int i = 0;
    i < devanagariDigits.length;
    i++) {
      result = result.replaceAll(
        devanagariDigits[i],
        englishDigits[i],
      );
    }

    return result;
  }
}