import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:pdfx/pdfx.dart';

class AadhaarOcrService {
  final TextRecognizer _latinRecognizer = TextRecognizer(
    script: TextRecognitionScript.latin,
  );

  final TextRecognizer _devanagiriRecognizer = TextRecognizer(
    script: TextRecognitionScript.devanagiri,
  );

  /// Extracts all text from the given image or PDF.
  Future<String> extractText(String documentPath) async {
    try {
      final File documentFile = File(documentPath);

      debugPrint('OCR DOCUMENT PATH: $documentPath');
      debugPrint(
        'OCR DOCUMENT EXISTS: ${await documentFile.exists()}',
      );

      if (!await documentFile.exists()) {
        throw Exception(
          'Aadhaar document does not exist: $documentPath',
        );
      }

      final String extension =
      documentPath.split('.').last.toLowerCase();

      if (extension == 'pdf') {
        return await _extractTextFromPdf(documentPath);
      }

      return await _extractTextFromImage(documentPath);
    } catch (e, stackTrace) {
      debugPrint('============= OCR ERROR ====================');
      debugPrint(e.toString());
      debugPrint(stackTrace.toString());
      debugPrint('============================================');

      throw Exception(
        'Failed to extract text from Aadhaar: $e',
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
      debugPrint('=============== PDF OCR START ===============');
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
            '========== PROCESSING PDF PAGE $pageNumber ==========',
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
            'PDF PAGE RENDERED: '
                '${pageImage.width} x ${pageImage.height}',
          );

          final String temporaryPath =
              '${Directory.systemTemp.path}/aadhaar_page_'
              '${DateTime.now().microsecondsSinceEpoch}_$pageNumber.png';

          temporaryImageFile = File(temporaryPath);

          await temporaryImageFile.writeAsBytes(
            pageImage.bytes,
            flush: true,
          );

          debugPrint(
            'TEMP IMAGE PATH: ${temporaryImageFile.path}',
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
            '========== PDF PAGE $pageNumber ERROR ==========',
          );
          debugPrint(e.toString());
          debugPrint(stackTrace.toString());
          debugPrint('===============================================');
        } finally {
          try {
            await page?.close();
          } catch (e) {
            debugPrint('PDF PAGE CLOSE ERROR: $e');
          }

          if (temporaryImageFile != null) {
            try {
              if (await temporaryImageFile.exists()) {
                await temporaryImageFile.delete();
              }
            } catch (e) {
              debugPrint('TEMP IMAGE DELETE ERROR: $e');
            }
          }
        }
      }

      final String combinedText =
      allPageTexts.join('\n');

      debugPrint('=============== FINAL PDF OCR ===============');
      debugPrint(combinedText);
      debugPrint('=============================================');

      if (combinedText.trim().isEmpty) {
        throw Exception(
          'No readable text was found in the PDF.',
        );
      }

      return combinedText;
    } finally {
      try {
        await document?.close();
      } catch (e) {
        debugPrint('PDF CLOSE ERROR: $e');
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

    debugPrint('OCR IMAGE PATH: $imagePath');
    debugPrint(
      'OCR FILE EXISTS: ${await imageFile.exists()}',
    );

    if (!await imageFile.exists()) {
      throw Exception(
        'Aadhaar image file does not exist: $imagePath',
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

    debugPrint('================ LATIN OCR ================');

    for (final line in latinText.text.split('\n')) {
      debugPrint(
        'LATIN OCR LINE: $line',
      );
    }

    debugPrint('============================================');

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
        '============= DEVANAGARI OCR =============',
      );

      for (final line
      in devanagiriText.text.split('\n')) {
        debugPrint(
          'DEVANAGARI OCR LINE: $line',
        );
      }

      debugPrint(
        '============================================',
      );
    } catch (e, stackTrace) {
      debugPrint(
        '========== DEVANAGARI OCR ERROR ===========',
      );
      debugPrint(e.toString());
      debugPrint(stackTrace.toString());
      debugPrint(
        '============================================',
      );
    }

    final String combinedText = [
      latinText.text,
      devanagiriTextValue,
    ].where(
          (text) => text.trim().isNotEmpty,
    ).join('\n');

    debugPrint('=============== COMBINED OCR ===============');
    debugPrint(combinedText);
    debugPrint('============================================');

    return combinedText;
  }

  // ------------------------------------------------------------
  // EXTRACT AADHAAR DETAILS
  // ------------------------------------------------------------

  Map<String, String?> extractAadhaarDetails(
      String text,
      ) {
    final normalizedText = text
        .replaceAll('\r', '\n')
        .replaceDevanagariDigits();

    return {
      'name': _extractName(normalizedText),
      'dateOfBirth':
      _extractDateOfBirth(normalizedText),
      'gender': _extractGender(normalizedText),
      'aadhaarNumber':
      _extractAadhaarNumber(normalizedText),
      'address':
      _extractAddress(normalizedText),
    };
  }

  // ------------------------------------------------------------
  // NAME
  // ------------------------------------------------------------

  String? _extractName(String text) {
    final lines = text
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();

    for (int i = 0; i < lines.length; i++) {
      final upper = lines[i].toUpperCase();

      if (upper == 'NAME' ||
          upper.startsWith('NAME:') ||
          upper.startsWith('NAME ') ||
          lines[i] == 'नाम' ||
          lines[i].startsWith('नाम:') ||
          lines[i].startsWith('नाम ')) {
        if (i + 1 < lines.length) {
          final possibleName =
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
        final parts =
        lines[i].split(RegExp(r'[:\-]'));

        if (parts.length > 1) {
          final possibleName =
          parts.sublist(1).join(' ').trim();

          if (_looksLikePersonName(
            possibleName,
          )) {
            return possibleName;
          }
        }
      }
    }

    for (final line in lines) {
      final upper = line.toUpperCase();

      if (upper.contains('GOVERNMENT') ||
          upper.contains('INDIA') ||
          upper.contains('AADHAAR') ||
          upper.contains('UIDAI') ||
          upper.contains('DOB') ||
          upper.contains('DATE OF BIRTH') ||
          upper.contains('MALE') ||
          upper.contains('FEMALE') ||
          line.contains('सरकार') ||
          line.contains('भारत') ||
          line.contains('आधार') ||
          line.contains('जन्म') ||
          line.contains('पुरुष') ||
          line.contains('महिला') ||
          line.contains('स्त्री') ||
          line.contains('लिंग') ||
          _looksLikeAadhaarNumber(line) ||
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
  // DATE OF BIRTH
  // ------------------------------------------------------------

  String? _extractDateOfBirth(String text) {
    final dobRegex = RegExp(
      r'(?:DOB|D\.O\.B|DATE OF BIRTH|जन्म तिथि|जन्मतिथि)?\s*[:\-]?\s*'
      r'(\d{1,2}[\/\-]\d{1,2}[\/\-]\d{4})',
      caseSensitive: false,
    );

    final match =
    dobRegex.firstMatch(text);

    return match?.group(1);
  }

  // ------------------------------------------------------------
  // GENDER
  // ------------------------------------------------------------

  String? _extractGender(String text) {
    final upperText =
    text.toUpperCase();

    if (upperText.contains('FEMALE') ||
        text.contains('महिला') ||
        text.contains('स्त्री')) {
      return 'Female';
    }

    if (upperText.contains('MALE') ||
        text.contains('पुरुष')) {
      return 'Male';
    }

    return null;
  }

  // ------------------------------------------------------------
  // AADHAAR NUMBER
  // ------------------------------------------------------------

  String? _extractAadhaarNumber(String text) {
    final lines = text
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();

    debugPrint(
      '=========== AADHAAR NUMBER SEARCH ===========',
    );

    // ----------------------------------------------------------
    // Find DOB years first.
    //
    // Example:
    // DOB: 15/08/2005
    //
    // This gives:
    // 2005
    //
    // We use this to make sure 2005 is not accidentally
    // treated as the first Aadhaar group.
    // ----------------------------------------------------------

    final Set<String> dobYears =
    _extractDobYears(text);

    debugPrint(
      'DOB YEARS FOUND: $dobYears',
    );

    // ----------------------------------------------------------
    // 1. SEARCH EACH LINE
    //
    // Example:
    //
    // 2005 1234 5678 9012
    //
    // Possible candidates:
    //
    // 2005 1234 5678
    // 1234 5678 9012
    //
    // The first one is ignored because 2005 is the DOB year.
    // ----------------------------------------------------------

    for (final line in lines) {
      final List<String> groups = RegExp(
        r'(?<!\d)\d{4}(?!\d)',
      )
          .allMatches(line)
          .map(
            (match) => match.group(0)!,
      )
          .toList();

      if (groups.length < 3) {
        continue;
      }

      debugPrint(
        'FOUR DIGIT GROUPS IN LINE: $groups',
      );

      for (int i = 0;
      i + 2 < groups.length;
      i++) {
        final String first =
        groups[i];

        final String second =
        groups[i + 1];

        final String third =
        groups[i + 2];

        final String candidate =
            '$first$second$third';

        debugPrint(
          'AADHAAR CANDIDATE: $candidate',
        );

        // Do not use DOB year as first Aadhaar group.
        if (dobYears.contains(first)) {
          debugPrint(
            'IGNORING CANDIDATE BECAUSE '
                '$first IS DOB YEAR',
          );

          continue;
        }

        if (_isValidAadhaarCandidate(
          candidate,
        )) {
          debugPrint(
            'AADHAAR FOUND - CORRECT GROUPS: '
                '$candidate',
          );

          return candidate;
        }
      }
    }

    // ----------------------------------------------------------
    // 2. THREE CONSECUTIVE OCR LINES
    //
    // Example:
    //
    // 1234
    // 5678
    // 9012
    // ----------------------------------------------------------

    for (int i = 0;
    i + 2 < lines.length;
    i++) {
      final String? first =
      _extractExactFourDigitGroup(
        lines[i],
      );

      final String? second =
      _extractExactFourDigitGroup(
        lines[i + 1],
      );

      final String? third =
      _extractExactFourDigitGroup(
        lines[i + 2],
      );

      if (first == null ||
          second == null ||
          third == null) {
        continue;
      }

      if (dobYears.contains(first)) {
        debugPrint(
          'IGNORING THREE-LINE CANDIDATE '
              'BECAUSE $first IS DOB YEAR',
        );

        continue;
      }

      final String candidate =
          '$first$second$third';

      debugPrint(
        'THREE LINE CANDIDATE: $candidate',
      );

      if (_isValidAadhaarCandidate(
        candidate,
      )) {
        debugPrint(
          'AADHAAR FOUND - THREE LINES: '
              '$candidate',
        );

        return candidate;
      }
    }

    // ----------------------------------------------------------
    // 3. CONTINUOUS 12 DIGITS
    //
    // Example:
    //
    // 123456789012
    // ----------------------------------------------------------

    final continuousRegex = RegExp(
      r'(?<!\d)\d{12}(?!\d)',
    );

    final continuousMatches =
    continuousRegex.allMatches(text);

    for (final match
    in continuousMatches) {
      final String candidate =
      match.group(0)!;

      if (_isValidAadhaarCandidate(
        candidate,
      )) {
        debugPrint(
          'AADHAAR FOUND - CONTINUOUS: '
              '$candidate',
        );

        return candidate;
      }
    }

    // ----------------------------------------------------------
    // 4. FALLBACK NORMAL FORMAT
    //
    // 1234 5678 9012
    // ----------------------------------------------------------

    final normalRegex = RegExp(
      r'(?<!\d)(\d{4})[\s\-]+'
      r'(\d{4})[\s\-]+'
      r'(\d{4})(?!\d)',
    );

    final normalMatches =
    normalRegex.allMatches(text);

    for (final match in normalMatches) {
      final String first =
      match.group(1)!;

      final String second =
      match.group(2)!;

      final String third =
      match.group(3)!;

      if (dobYears.contains(first)) {
        debugPrint(
          'IGNORING NORMAL CANDIDATE BECAUSE '
              '$first IS DOB YEAR',
        );

        continue;
      }

      final String candidate =
          '$first$second$third';

      if (_isValidAadhaarCandidate(
        candidate,
      )) {
        debugPrint(
          'AADHAAR FOUND - NORMAL FORMAT: '
              '$candidate',
        );

        return candidate;
      }
    }

    debugPrint(
      'AADHAAR NUMBER NOT FOUND',
    );

    debugPrint(
      '=============================================',
    );

    return null;
  }

  // ------------------------------------------------------------
  // EXTRACT DOB YEARS
  // ------------------------------------------------------------

  Set<String> _extractDobYears(String text) {
    final Set<String> years = {};

    // ----------------------------------------------------------
    // Normal date:
    //
    // 15/08/2005
    // 15-08-2005
    // ----------------------------------------------------------

    final dateRegex = RegExp(
      r'\b\d{1,2}[\/\-]\d{1,2}[\/\-](\d{4})\b',
    );

    for (final match
    in dateRegex.allMatches(text)) {
      final String? year =
      match.group(1);

      if (year != null) {
        years.add(year);
      }
    }

    // ----------------------------------------------------------
    // DOB followed directly by year.
    // ----------------------------------------------------------

    final labelledYearRegex = RegExp(
      r'(?:DOB|D\.O\.B|DATE OF BIRTH|YEAR OF BIRTH|'
      r'जन्म तिथि|जन्मतिथि)'
      r'\s*[:\-]?\s*'
      r'(?:\d{1,2}[\/\-]\d{1,2}[\/\-])?'
      r'(\d{4})',
      caseSensitive: false,
    );

    for (final match
    in labelledYearRegex.allMatches(text)) {
      final String? year =
      match.group(1);

      if (year != null) {
        years.add(year);
      }
    }

    return years;
  }

  // ------------------------------------------------------------
  // EXACT FOUR DIGIT GROUP
  // ------------------------------------------------------------

  String? _extractExactFourDigitGroup(
      String line,
      ) {
    final cleaned = line.replaceAll(
      RegExp(r'[^0-9]'),
      '',
    );

    if (cleaned.length != 4) {
      return null;
    }

    return cleaned;
  }

  // ------------------------------------------------------------
  // VALID AADHAAR NUMBER
  // ------------------------------------------------------------

  bool _isValidAadhaarCandidate(
      String number,
      ) {
    if (number.length != 12) {
      return false;
    }

    if (!RegExp(
      r'^\d{12}$',
    ).hasMatch(number)) {
      return false;
    }

    // Reject numbers such as:
    // 111111111111
    // 222222222222
    // etc.
    if (RegExp(
      r'^(\d)\1{11}$',
    ).hasMatch(number)) {
      return false;
    }

    return true;
  }

  // ------------------------------------------------------------
  // ADDRESS
  // ------------------------------------------------------------

  String? _extractAddress(
      String text,
      ) {
    final lines = text
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();

    final addressIndex =
    lines.indexWhere(
          (line) =>
      line.toUpperCase().contains(
        'ADDRESS',
      ) ||
          line.contains('पता'),
    );

    if (addressIndex == -1) {
      return null;
    }

    final addressLines = <String>[];

    for (int i = addressIndex + 1;
    i < lines.length;
    i++) {
      final line = lines[i];

      if (_looksLikeAadhaarNumber(line)) {
        continue;
      }

      addressLines.add(line);
    }

    if (addressLines.isEmpty) {
      return null;
    }

    return addressLines.join(', ');
  }

  // ------------------------------------------------------------
  // AADHAAR NUMBER CHECK
  // ------------------------------------------------------------

  bool _looksLikeAadhaarNumber(
      String text,
      ) {
    final cleaned = text.replaceAll(
      RegExp(r'[\s\-]'),
      '',
    );

    return RegExp(
      r'^\d{12}$',
    ).hasMatch(cleaned);
  }

  // ------------------------------------------------------------
  // DATE CHECK
  // ------------------------------------------------------------

  bool _looksLikeDate(
      String text,
      ) {
    return RegExp(
      r'\d{1,2}[\/\-]\d{1,2}[\/\-]\d{4}',
    ).hasMatch(text);
  }

  // ------------------------------------------------------------
  // PERSON NAME CHECK
  // ------------------------------------------------------------

  bool _looksLikePersonName(
      String text,
      ) {
    final nameRegex = RegExp(
      r"^(?:[A-Za-z\u0900-\u097F]+)"
      r"(?:[\s'-][A-Za-z\u0900-\u097F]+){1,3}$",
    );

    return nameRegex.hasMatch(text);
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

extension DevanagariDigitExtension on String {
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