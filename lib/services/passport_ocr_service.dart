import 'dart:io';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:pdfx/pdfx.dart';

class PassportOcrService {
  late final TextRecognizer _latinTextRecognizer;

  PassportOcrService() {
    _latinTextRecognizer = TextRecognizer(
      script: TextRecognitionScript.latin,
    );
  }

  // ============================================================
  // EXTRACT TEXT FROM IMAGE / PDF
  // ============================================================

  Future<String> extractText(String documentPath) async {
    final file = File(documentPath);

    if (!await file.exists()) {
      throw Exception('Passport document not found.');
    }

    final extension = documentPath.toLowerCase();

    if (extension.endsWith('.pdf')) {
      return await _extractTextFromPdf(documentPath);
    }

    return await _extractTextFromImage(documentPath);
  }

  // ============================================================
  // IMAGE OCR
  // ============================================================

  Future<String> _extractTextFromImage(String imagePath) async {
    final inputImage = InputImage.fromFilePath(imagePath);

    final RecognizedText recognizedText =
    await _latinTextRecognizer.processImage(inputImage);

    if (recognizedText.text.trim().isEmpty) {
      throw Exception(
        'No readable text was found on the passport. '
            'Please upload a clear passport image.',
      );
    }

    return recognizedText.text;
  }

  // ============================================================
  // PDF OCR
  // ============================================================

  Future<String> _extractTextFromPdf(String pdfPath) async {
    PdfDocument? document;

    try {
      document = await PdfDocument.openFile(pdfPath);

      final StringBuffer allText = StringBuffer();

      for (int pageNumber = 1;
      pageNumber <= document.pagesCount;
      pageNumber++) {
        final page = await document.getPage(pageNumber);

        final pageImage = await page.render(
          width: page.width * 2,
          height: page.height * 2,
          format: PdfPageImageFormat.png,
          backgroundColor: '#FFFFFF',
        );

        await page.close();

        if (pageImage == null) {
          continue;
        }

        final tempDirectory = Directory.systemTemp;

        final imageFile = File(
          '${tempDirectory.path}/passport_page_$pageNumber.png',
        );

        await imageFile.writeAsBytes(pageImage.bytes);

        try {
          final pageText = await _extractTextFromImage(
            imageFile.path,
          );

          if (pageText.trim().isNotEmpty) {
            allText.writeln(pageText);
            allText.writeln();
          }
        } finally {
          if (await imageFile.exists()) {
            await imageFile.delete();
          }
        }
      }

      final result = allText.toString().trim();

      if (result.isEmpty) {
        throw Exception(
          'No readable text was found in the passport PDF.',
        );
      }

      return result;
    } finally {
      await document?.close();
    }
  }

  // ============================================================
  // EXTRACT PASSPORT DETAILS
  // ============================================================

  Map<String, String?> extractPassportDetails(String text) {
    final normalizedText = text
        .replaceAll('\r', '\n')
        .replaceAll(RegExp(r'[ \t]+'), ' ')
        .trim();

    final lines = normalizedText
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();

    final mrzLines = _findMrzLines(lines);

    final Map<String, String?> details = {
      'name': null,
      'passportNumber': null,
      'dateOfBirth': null,
      'nationality': null,
      'gender': null,
      'dateOfIssue': null,
      'dateOfExpiry': null,
      'placeOfBirth': null,
    };

    // ==========================================================
    // MRZ EXTRACTION
    // ==========================================================

    if (mrzLines.length >= 2) {
      final mrzDetails = _extractFromMrz(mrzLines);

      details.addAll(mrzDetails);
    }

    // ==========================================================
    // VISIBLE PASSPORT NAME
    // ==========================================================

    final visibleName = _extractName(lines);

    if (visibleName != null && visibleName.trim().isNotEmpty) {
      details['name'] = visibleName;
    }

    // ==========================================================
    // PASSPORT NUMBER
    //
    // MRZ value is preferred.
    // Visible passport number is used only as fallback.
    // ==========================================================

    if (details['passportNumber'] == null ||
        details['passportNumber']!.trim().isEmpty) {
      details['passportNumber'] =
          _extractPassportNumber(lines);
    }

    // ==========================================================
    // DATE OF BIRTH
    // ==========================================================

    final dateOfBirth = _extractLabeledDate(
      lines,
      [
        'date of birth',
        'dob',
        'birth date',
      ],
    );

    if (dateOfBirth != null) {
      details['dateOfBirth'] = dateOfBirth;
    }

    // ==========================================================
    // DATE OF ISSUE
    // ==========================================================

    final dateOfIssue = _extractLabeledDate(
      lines,
      [
        'date of issue',
        'issue date',
        'date of issuance',
      ],
    );

    if (dateOfIssue != null) {
      details['dateOfIssue'] = dateOfIssue;
    }

    // ==========================================================
    // DATE OF EXPIRY
    // ==========================================================

    final dateOfExpiry = _extractLabeledDate(
      lines,
      [
        'date of expiry',
        'expiry date',
        'date of expiration',
        'expiration date',
      ],
    );

    if (dateOfExpiry != null) {
      details['dateOfExpiry'] = dateOfExpiry;
    }

    // ==========================================================
    // NATIONALITY
    // ==========================================================

    final nationality = _extractLabeledValue(
      lines,
      [
        'nationality',
      ],
    );

    if (nationality != null &&
        nationality.trim().isNotEmpty) {
      details['nationality'] = nationality;
    }

    // ==========================================================
    // GENDER
    // ==========================================================

    final gender = _extractGender(lines);

    if (gender != null) {
      details['gender'] = gender;
    }

    // ==========================================================
    // PLACE OF BIRTH
    // ==========================================================

    final placeOfBirth = _extractLabeledValue(
      lines,
      [
        'place of birth',
        'birth place',
      ],
    );

    if (placeOfBirth != null &&
        placeOfBirth.trim().isNotEmpty) {
      details['placeOfBirth'] = placeOfBirth;
    }

    return details;
  }

  // ============================================================
  // FIND MRZ
  // ============================================================

  List<String> _findMrzLines(List<String> lines) {
    final candidates = <String>[];

    for (final line in lines) {
      final cleaned = line
          .toUpperCase()
          .replaceAll(' ', '')
          .replaceAll('«', '<')
          .replaceAll('‹', '<');

      final looksLikeMrz =
          cleaned.startsWith('P<') ||
              (cleaned.length >= 30 &&
                  cleaned.contains('<') &&
                  RegExp(r'^[A-Z0-9<]+$').hasMatch(cleaned));

      if (looksLikeMrz) {
        candidates.add(cleaned);
      }
    }

    if (candidates.length < 2) {
      return [];
    }

    return candidates.take(2).toList();
  }

  // ============================================================
  // MRZ PARSING
  // ============================================================

  Map<String, String?> _extractFromMrz(
      List<String> mrzLines,
      ) {
    String line1 = _normalizeMrzLine(mrzLines[0]);
    String line2 = _normalizeMrzLine(mrzLines[1]);

    final Map<String, String?> result = {};

    // ----------------------------------------------------------
    // LINE 1
    //
    // P<ISSUINGCOUNTRY
    // SURNAME<<GIVEN<NAMES<<<<<<<<<<<<
    //
    // Example:
    //
    // P<TSTSHARMA<<ARJUN<KUMAR<<<<<<
    //
    // P<       = document type
    // TST      = issuing country
    // SHARMA   = surname
    // ARJUN    = given name
    // KUMAR    = given name
    // ----------------------------------------------------------

    if (line1.startsWith('P<')) {
      final content = line1.substring(2);

      if (content.length >= 3) {
        // First three characters after P<
        // are the issuing country code.

        final issuingCountry = content.substring(0, 3);

        if (RegExp(r'^[A-Z]{3}$').hasMatch(issuingCountry)) {
          result['nationality'] = issuingCountry;
        }

        // Remove the country code before parsing the name.
        final nameContent = content.substring(3);

        final nameParts = nameContent.split('<<');

        String surname = '';
        String givenNames = '';

        if (nameParts.isNotEmpty) {
          surname = nameParts[0]
              .replaceAll('<', ' ')
              .trim();
        }

        if (nameParts.length > 1) {
          givenNames = nameParts[1]
              .replaceAll('<', ' ')
              .trim();
        }

        final fullName = [
          givenNames,
          surname,
        ].where((value) => value.isNotEmpty).join(' ');

        if (fullName.isNotEmpty) {
          result['name'] = _cleanMrzName(fullName);
        }
      }
    }

    // ----------------------------------------------------------
    // LINE 2
    //
    // Passport Number
    // Check Digit
    // Nationality
    // Date of Birth
    // Check Digit
    // Gender
    // Date of Expiry
    // ----------------------------------------------------------

    if (line2.length >= 27) {
      // --------------------------------------------------------
      // PASSPORT NUMBER
      // --------------------------------------------------------

      final passportNumber = line2
          .substring(0, 9)
          .replaceAll('<', '')
          .trim();

      if (passportNumber.isNotEmpty) {
        result['passportNumber'] =
            passportNumber.toUpperCase();
      }

      // --------------------------------------------------------
      // NATIONALITY
      // --------------------------------------------------------

      final nationality = line2.substring(10, 13);

      if (RegExp(r'^[A-Z]{3}$').hasMatch(nationality)) {
        result['nationality'] = nationality;
      }

      // --------------------------------------------------------
      // DATE OF BIRTH
      //
      // YYMMDD
      //
      // Example:
      // 010815 = 15 AUG 2001
      // --------------------------------------------------------

      final dob = line2.substring(13, 19);

      if (RegExp(r'^\d{6}$').hasMatch(dob)) {
        result['dateOfBirth'] = _formatMrzDate(
          dob,
          futureDate: false,
        );
      }

      // --------------------------------------------------------
      // GENDER
      // --------------------------------------------------------

      final gender = line2.substring(20, 21);

      if (gender == 'M') {
        result['gender'] = 'Male';
      } else if (gender == 'F') {
        result['gender'] = 'Female';
      } else if (gender == '<') {
        result['gender'] = null;
      }

      // --------------------------------------------------------
      // DATE OF EXPIRY
      //
      // YYMMDD
      //
      // Example:
      // 340109 = 09 JAN 2034
      // --------------------------------------------------------

      final expiry = line2.substring(21, 27);

      if (RegExp(r'^\d{6}$').hasMatch(expiry)) {
        result['dateOfExpiry'] = _formatMrzDate(
          expiry,
          futureDate: true,
        );
      }
    }

    return result;
  }

  // ============================================================
  // MRZ NORMALIZATION
  // ============================================================

  String _normalizeMrzLine(String value) {
    return value
        .toUpperCase()
        .replaceAll(' ', '')
        .replaceAll('«', '<')
        .replaceAll('‹', '<')
        .replaceAll('—', '-')
        .replaceAll('–', '-');
  }

  // ============================================================
  // CLEAN MRZ NAME
  // ============================================================

  String _cleanMrzName(String value) {
    return value
        .replaceAll('<', ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  // ============================================================
  // MRZ DATE
  // ============================================================

  String _formatMrzDate(
      String value, {
        bool futureDate = false,
      }) {
    if (value.length != 6) {
      return value;
    }

    final year = int.tryParse(
      value.substring(0, 2),
    );

    final month = int.tryParse(
      value.substring(2, 4),
    );

    final day = int.tryParse(
      value.substring(4, 6),
    );

    if (year == null ||
        month == null ||
        day == null ||
        month < 1 ||
        month > 12 ||
        day < 1 ||
        day > 31) {
      return value;
    }

    final currentYear = DateTime.now().year;

    int fullYear;

    if (futureDate) {
      // Passport expiry dates are normally in the
      // current century for modern passports.

      // Example:
      // 34 -> 2034

      fullYear = 2000 + year;

      // Safety fallback for unusually old dates.
      if (fullYear < currentYear) {
        fullYear += 100;
      }
    } else {
      // DOB:
      //
      // If the two-digit year is greater than the
      // current two-digit year, it belongs to 1900s.
      //
      // Example in 2026:
      // 01 -> 2001
      // 95 -> 1995

      final currentTwoDigitYear = currentYear % 100;

      if (year > currentTwoDigitYear) {
        fullYear = 1900 + year;
      } else {
        fullYear = 2000 + year;
      }
    }

    return '${day.toString().padLeft(2, '0')}/'
        '${month.toString().padLeft(2, '0')}/'
        '$fullYear';
  }

  // ============================================================
  // PASSPORT NUMBER
  // ============================================================

  String? _extractPassportNumber(List<String> lines) {
    // ----------------------------------------------------------
    // Look specifically for Passport No. / Passport Number
    // ----------------------------------------------------------

    final passportLabelRegex = RegExp(
      r'passport\s*(?:no\.?|number)?\s*[:\-]?\s*([A-Z0-9]{7,9})',
      caseSensitive: false,
    );

    for (final line in lines) {
      final match = passportLabelRegex.firstMatch(line);

      if (match != null) {
        final value = match.group(1);

        if (value != null && value.isNotEmpty) {
          return value.toUpperCase();
        }
      }
    }

    // ----------------------------------------------------------
    // Fallback
    // ----------------------------------------------------------

    final regex = RegExp(
      r'\b[A-Z][A-Z0-9]{7,8}\b',
      caseSensitive: false,
    );

    for (final line in lines) {
      final upperLine = line.toUpperCase();

      if (upperLine.contains('PASSPORT')) {
        final match = regex.firstMatch(upperLine);

        if (match != null) {
          return match.group(0)!.toUpperCase();
        }
      }
    }

    return null;
  }

  // ============================================================
  // LABELED DATE
  // ============================================================

  String? _extractLabeledDate(
      List<String> lines,
      List<String> labels,
      ) {
    for (int i = 0; i < lines.length; i++) {
      final line = lines[i].toLowerCase();

      for (final label in labels) {
        if (!line.contains(label)) {
          continue;
        }

        // ------------------------------------------------------
        // DATE ON THE SAME LINE
        // ------------------------------------------------------

        final sameLineDate = _findDate(
          lines[i],
        );

        if (sameLineDate != null) {
          return sameLineDate;
        }

        // ------------------------------------------------------
        // DATE ON THE NEXT LINE
        // ------------------------------------------------------

        if (i + 1 < lines.length) {
          final nextLineDate = _findDate(
            lines[i + 1],
          );

          if (nextLineDate != null) {
            return nextLineDate;
          }
        }

        // ------------------------------------------------------
        // SOMETIMES OCR PUTS TWO LABELS ON ONE LINE AND
        // THEIR VALUES ON THE NEXT LINE.
        //
        // Example:
        //
        // Date of Issue Date of Expiry
        // 10 JAN 2024 09 JAN 2034
        // ------------------------------------------------------

        if (i + 1 < lines.length) {
          final dates = _findAllDates(
            lines[i + 1],
          );

          if (dates.isNotEmpty) {
            if (label.contains('expiry') ||
                label.contains('expiration')) {
              if (dates.length >= 2) {
                return dates[1];
              }
            }

            if (label.contains('issue') ||
                label.contains('issuance')) {
              return dates[0];
            }
          }
        }
      }
    }

    return null;
  }

  // ============================================================
  // DATE FINDER
  // ============================================================

  String? _findDate(String text) {
    final dates = _findAllDates(text);

    if (dates.isNotEmpty) {
      return dates.first;
    }

    return null;
  }

  // ============================================================
  // FIND ALL DATES
  // ============================================================

  List<String> _findAllDates(String text) {
    final List<String> dates = [];

    // ----------------------------------------------------------
    // DD/MM/YYYY
    // DD-MM-YYYY
    // DD.MM.YYYY
    // ----------------------------------------------------------

    final numericFourDigitPattern = RegExp(
      r'\b\d{1,2}[\/\-.]\d{1,2}[\/\-.]\d{4}\b',
    );

    for (final match
    in numericFourDigitPattern.allMatches(text)) {
      dates.add(match.group(0)!);
    }

    // ----------------------------------------------------------
    // DD/MM/YY
    // DD-MM-YY
    // DD.MM.YY
    // ----------------------------------------------------------

    final numericTwoDigitPattern = RegExp(
      r'\b\d{1,2}[\/\-.]\d{1,2}[\/\-.]\d{2}\b',
    );

    for (final match
    in numericTwoDigitPattern.allMatches(text)) {
      dates.add(match.group(0)!);
    }

    // ----------------------------------------------------------
    // YYYY/MM/DD
    // YYYY-MM-DD
    // YYYY.MM.DD
    // ----------------------------------------------------------

    final isoPattern = RegExp(
      r'\b\d{4}[\/\-.]\d{1,2}[\/\-.]\d{1,2}\b',
    );

    for (final match in isoPattern.allMatches(text)) {
      dates.add(match.group(0)!);
    }

    // ----------------------------------------------------------
    // DD MMM YYYY
    //
    // 15 AUG 2001
    // 10 JAN 2024
    // 09 JAN 2034
    // ----------------------------------------------------------

    final monthTextPattern = RegExp(
      r'\b\d{1,2}\s+'
      r'(JAN|FEB|MAR|APR|MAY|JUN|JUL|AUG|SEP|OCT|NOV|DEC)'
      r'\s+\d{4}\b',
      caseSensitive: false,
    );

    for (final match
    in monthTextPattern.allMatches(text)) {
      dates.add(
        _normalizeTextDate(
          match.group(0)!,
        ),
      );
    }

    // ----------------------------------------------------------
    // DD MONTH YYYY
    //
    // Allows OCR to return full month names.
    // ----------------------------------------------------------

    final fullMonthPattern = RegExp(
      r'\b\d{1,2}\s+'
      r'(JANUARY|FEBRUARY|MARCH|APRIL|MAY|JUNE|JULY|'
      r'AUGUST|SEPTEMBER|OCTOBER|NOVEMBER|DECEMBER)'
      r'\s+\d{4}\b',
      caseSensitive: false,
    );

    for (final match
    in fullMonthPattern.allMatches(text)) {
      dates.add(
        _normalizeTextDate(
          match.group(0)!,
        ),
      );
    }

    return dates;
  }

  // ============================================================
  // NORMALIZE TEXT DATE
  // ============================================================

  String _normalizeTextDate(String value) {
    final parts = value
        .trim()
        .toUpperCase()
        .replaceAll(RegExp(r'\s+'), ' ')
        .split(' ');

    if (parts.length != 3) {
      return value;
    }

    final day = int.tryParse(parts[0]);

    if (day == null) {
      return value;
    }

    final month = _monthNumber(parts[1]);

    final year = int.tryParse(parts[2]);

    if (month == null || year == null) {
      return value;
    }

    return '${day.toString().padLeft(2, '0')}/'
        '${month.toString().padLeft(2, '0')}/'
        '$year';
  }

  // ============================================================
  // MONTH NUMBER
  // ============================================================

  int? _monthNumber(String month) {
    const months = {
      'JAN': 1,
      'JANUARY': 1,
      'FEB': 2,
      'FEBRUARY': 2,
      'MAR': 3,
      'MARCH': 3,
      'APR': 4,
      'APRIL': 4,
      'MAY': 5,
      'JUN': 6,
      'JUNE': 6,
      'JUL': 7,
      'JULY': 7,
      'AUG': 8,
      'AUGUST': 8,
      'SEP': 9,
      'SEPT': 9,
      'SEPTEMBER': 9,
      'OCT': 10,
      'OCTOBER': 10,
      'NOV': 11,
      'NOVEMBER': 11,
      'DEC': 12,
      'DECEMBER': 12,
    };

    return months[month.toUpperCase()];
  }

  // ============================================================
  // LABELED VALUE
  // ============================================================

  String? _extractLabeledValue(
      List<String> lines,
      List<String> labels,
      ) {
    for (int i = 0; i < lines.length; i++) {
      final lowerLine = lines[i].toLowerCase();

      for (final label in labels) {
        if (!lowerLine.contains(label)) {
          continue;
        }

        // ------------------------------------------------------
        // VALUE AFTER LABEL ON SAME LINE
        // ------------------------------------------------------

        final parts = lines[i].split(
          RegExp(
            '${RegExp.escape(label)}\\s*[:\\-]?',
            caseSensitive: false,
          ),
        );

        if (parts.length > 1) {
          final value = parts[1].trim();

          if (value.isNotEmpty) {
            return value;
          }
        }

        // ------------------------------------------------------
        // VALUE ON NEXT LINE
        // ------------------------------------------------------

        if (i + 1 < lines.length) {
          final nextLine = lines[i + 1].trim();

          if (nextLine.isNotEmpty) {
            return nextLine;
          }
        }
      }
    }

    return null;
  }

  // ============================================================
  // GENDER
  // ============================================================

  String? _extractGender(List<String> lines) {
    for (final line in lines) {
      final upper = line.toUpperCase();

      if (RegExp(
        r'\b(MALE|M)\b',
      ).hasMatch(upper)) {
        return 'Male';
      }

      if (RegExp(
        r'\b(FEMALE|F)\b',
      ).hasMatch(upper)) {
        return 'Female';
      }
    }

    return null;
  }

  // ============================================================
  // NAME
  // ============================================================

  String? _extractName(List<String> lines) {
    String? surname;
    String? givenNames;

    // ==========================================================
    // SURNAME
    // ==========================================================

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i].trim();

      final match = RegExp(
        r'^surname\s*[:\-]?\s*(.*)$',
        caseSensitive: false,
      ).firstMatch(line);

      if (match != null) {
        final value = match.group(1)?.trim() ?? '';

        if (value.isNotEmpty) {
          surname = value;
        } else if (i + 1 < lines.length) {
          final nextLine = lines[i + 1].trim();

          if (nextLine.isNotEmpty) {
            surname = nextLine;
          }
        }

        break;
      }
    }

    // ==========================================================
    // GIVEN NAMES
    // ==========================================================

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i].trim();

      final match = RegExp(
        r'^given\s+names?\s*[:\-]?\s*(.*)$',
        caseSensitive: false,
      ).firstMatch(line);

      if (match != null) {
        final value = match.group(1)?.trim() ?? '';

        if (value.isNotEmpty) {
          givenNames = value;
        } else if (i + 1 < lines.length) {
          final nextLine = lines[i + 1].trim();

          if (nextLine.isNotEmpty) {
            givenNames = nextLine;
          }
        }

        break;
      }
    }

    // ==========================================================
    // CLEAN OCR VALUES
    // ==========================================================

    if (surname != null) {
      surname = _cleanNameValue(surname);
    }

    if (givenNames != null) {
      givenNames = _cleanNameValue(givenNames);
    }

    // ==========================================================
    // COMBINE
    // ==========================================================

    if (givenNames != null &&
        givenNames.isNotEmpty &&
        surname != null &&
        surname.isNotEmpty) {
      return '$givenNames $surname';
    }

    if (givenNames != null && givenNames.isNotEmpty) {
      return givenNames;
    }

    if (surname != null && surname.isNotEmpty) {
      return surname;
    }

    // ==========================================================
    // FALLBACK: FULL NAME
    // ==========================================================

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i].trim();

      final match = RegExp(
        r'^(?:full\s+name|name)\s*[:\-]?\s*(.*)$',
        caseSensitive: false,
      ).firstMatch(line);

      if (match != null) {
        final value = match.group(1)?.trim() ?? '';

        if (value.isNotEmpty) {
          return _cleanNameValue(value);
        }

        if (i + 1 < lines.length) {
          final nextLine = lines[i + 1].trim();

          if (nextLine.isNotEmpty) {
            return _cleanNameValue(nextLine);
          }
        }
      }
    }

    return null;
  }

  // ============================================================
  // CLEAN NAME VALUE
  // ============================================================

  String _cleanNameValue(String value) {
    return value
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceAll(RegExp(r'[^A-Za-z .\-]'), '')
        .trim();
  }

  // ============================================================
  // DISPOSE
  // ============================================================

  void dispose() {
    _latinTextRecognizer.close();
  }
}