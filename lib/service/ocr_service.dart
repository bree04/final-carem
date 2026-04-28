import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

class OCRService {
  final ImagePicker _imagePicker = ImagePicker();
  static const String _ocrApiKey = 'K88624131688957';

  // ────────────────────────────────────────────────────────────────────────────
  // 한국 의약품 데이터베이스 (약품명 → 카테고리)
  // ────────────────────────────────────────────────────────────────────────────
  static const Map<String, String> _medicineDatabase = {
    // ── 해열진통제 ──────────────────────────────────────────────────────────
    '타이레놀': '해열진통제', '아세트아미노펜': '해열진통제',
    '이부프로펜': '해열진통제', '애드빌': '해열진통제',
    '부루펜': '해열진통제', '탁센': '해열진통제',
    '낙센': '해열진통제', '나프록센': '해열진통제',
    '세레브렉스': '소염진통제', '셀레콕시브': '소염진통제',
    '디클로페낙': '소염진통제', '볼타렌': '소염진통제',
    '멜록시캄': '소염진통제', '케토프로펜': '소염진통제',
    '인도메타신': '소염진통제', '트라마돌': '진통제',

    // ── 감기약 / 기관지 ────────────────────────────────────────────────────
    '판콜': '감기약', '판피린': '감기약', '콜대원': '감기약',
    '화이투벤': '감기약', '테라플루': '감기약',
    '페니라민': '감기약', '클로르페니라민': '감기약',
    '덱스트로메토르판': '감기약', '구아이페네신': '감기약',
    '코푸시럽': '진해거담제', '코프시럽': '진해거담제',
    '암브록솔': '기관지약', '뮤테란': '기관지약',
    '아세틸시스테인': '기관지약',

    // ── 항생제 ────────────────────────────────────────────────────────────
    '아목시실린': '항생제', '아목시클라브': '항생제',
    '오구멘틴': '항생제', '세팔렉신': '항생제',
    '독시사이클린': '항생제', '클래리스로마이신': '항생제',
    '아지스로마이신': '항생제', '지스로맥스': '항생제',
    '레보플록사신': '항생제', '크라비트': '항생제',
    '시프로플록사신': '항생제', '메트로니다졸': '항생제',
    '세픽심': '항생제', '세프트리악손': '항생제',
    '클린다마이신': '항생제', '테트라사이클린': '항생제',
    '페니실린': '항생제', '세파클러': '항생제',
    '종근당아목시실린': '항생제', '아목시실린캡슐': '항생제',

    // ── 혈압약 ────────────────────────────────────────────────────────────
    '암로디핀': '혈압약', '노바스크': '혈압약',
    '로사르탄': '혈압약', '발사르탄': '혈압약',
    '텔미사르탄': '혈압약', '올메사르탄': '혈압약',
    '칸데사르탄': '혈압약', '아테놀올': '혈압약',
    '메토프롤롤': '혈압약', '비소프롤롤': '혈압약',
    '카르베딜롤': '혈압약', '히드로클로로티아지드': '혈압약',
    '에날라프릴': '혈압약', '리시노프릴': '혈압약',
    '니페디핀': '혈압약', '딜티아젬': '혈압약',

    // ── 당뇨약 ────────────────────────────────────────────────────────────
    '메트포르민': '당뇨약', '글루코파지': '당뇨약',
    '글리메피리드': '당뇨약', '아마릴': '당뇨약',
    '시타글립틴': '당뇨약', '자누비아': '당뇨약',
    '다파글리플로진': '당뇨약', '엠파글리플로진': '당뇨약',
    '자디앙': '당뇨약', '리나글립틴': '당뇨약',

    // ── 위장약 / 소화제 ────────────────────────────────────────────────────
    '오메프라졸': '위장약', '판토프라졸': '위장약',
    '에소메프라졸': '위장약', '넥시움': '위장약',
    '란소프라졸': '위장약', '라베프라졸': '위장약',
    '파모티딘': '위장약', '가스터': '위장약',
    '돔페리돈': '소화제', '모티리움': '소화제',
    '트리메부틴': '소화제', '훼스탈': '소화제', '베아제': '소화제',

    // ── 콜레스테롤약 ─────────────────────────────────────────────────────
    '아토르바스타틴': '콜레스테롤약', '리피토': '콜레스테롤약',
    '로수바스타틴': '콜레스테롤약', '크레스토': '콜레스테롤약',
    '심바스타틴': '콜레스테롤약',

    // ── 알레르기 ──────────────────────────────────────────────────────────
    '세티리진': '알레르기약', '지르텍': '알레르기약',
    '로라타딘': '알레르기약', '클라리틴': '알레르기약',
    '펙소페나딘': '알레르기약', '알레그라': '알레르기약',
    '레보세티리진': '알레르기약', '씨잘': '알레르기약',
    '몬테루카스트': '알레르기약', '싱귤레어': '알레르기약',

    // ── 비타민 / 영양제 ────────────────────────────────────────────────────
    '비타민씨': '비타민', '비타민c': '비타민', '비타민d': '비타민',
    '엽산': '비타민', '철분': '철분제', '오메가3': '영양제',
    '마그네슘': '영양제', '칼슘': '칼슘제',
  };

  // ────────────────────────────────────────────────────────────────────────────
  // 제외 키워드
  // ────────────────────────────────────────────────────────────────────────────
  static const List<String> _excludeKeywords = [
    '계산서', '영수증', '약국', '약사', '조제일', '복약안내',
    '원장', '조제료', '전화', '팩스', '사업자', '등록번호',
    '병원', '의원', '진료', '보험', '급여', '비급여', '총액',
    '본인부담', '공단부담', '실온보관', '냉장보관', '냉동보관',
    '유효기간', '제조일', '보관방법', '복약지도',
    '주의사항', '부작용', '투약안내',
    '기계조작', '녹내장', '전문가에게', '위장장애',
    '항생제와', '병용하기', '내성균', '설사', '소화불량',
    '장기간', '연용하지', '운전', '황달', '간기능',
    '회투약량', '일투여횟수', '총투약일수', '총투약', '일수',
  ];

  static const List<String> _colorWords = [
    '노랑', '노란', '노란색', '노랑색', '흰색', '백색', '하얀',
    '갈색', '분홍', '파란', '빨간', '주황', '초록', '녹색',
    '주홍', '황색',
  ];

  // ────────────────────────────────────────────────────────────────────────────
  // 갤러리 스캔
  // ────────────────────────────────────────────────────────────────────────────
  Future<String> scanFromGallery() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 2048,
        maxHeight: 2048,
        imageQuality: 95, // ⭐ 고화질로 정확도 향상
      );
      if (image == null) return '';
      return await _recognizeText(File(image.path));
    } catch (e) {
      print('❌ 갤러리 OCR 에러: $e');
      return '';
    }
  }

  // ────────────────────────────────────────────────────────────────────────────
  // 카메라 스캔
  // ────────────────────────────────────────────────────────────────────────────
  Future<String> scanFromCamera() async {
    try {
      final XFile? photo = await _imagePicker.pickImage(
        source: ImageSource.camera,
        maxWidth: 2048,
        maxHeight: 2048,
        imageQuality: 95,
      );
      if (photo == null) return '';
      return await _recognizeText(File(photo.path));
    } catch (e) {
      print('❌ 카메라 OCR 에러: $e');
      return '';
    }
  }

  // ────────────────────────────────────────────────────────────────────────────
  // ⭐ OCR.space API (개선: Engine2 + 방향보정 + 스케일업)
  // ────────────────────────────────────────────────────────────────────────────
  Future<String> _recognizeText(File imageFile) async {
    try {
      if (!await imageFile.exists()) return '';

      final bytes = imageFile.readAsBytesSync();
      final img64 = base64Encode(bytes);

      final post = await http.post(
        Uri.parse('https://api.ocr.space/parse/image'),
        body: {
          'base64Image': 'data:image/jpg;base64,$img64',
          'language': 'kor',
          'isOverlayRequired': 'false',
          'detectOrientation': 'true',  // ⭐ 기울어진 이미지 보정
          'scale': 'true',              // ⭐ 저해상도 스케일업
          'OCREngine': '2',             // ⭐ Engine2: 한국어 정확도 높음
        },
        headers: {'apikey': _ocrApiKey},
      ).timeout(const Duration(seconds: 30));

      final result = jsonDecode(post.body);

      if (result['IsErroredOnProcessing'] == true) {
        print('❌ OCR 처리 오류: ${result['ErrorMessage']}');
        return '';
      }

      final parsedResults = result['ParsedResults'] as List?;
      if (parsedResults == null || parsedResults.isEmpty) return '';

      final fullText = parsedResults[0]['ParsedText'] as String? ?? '';
      print('=== OCR 원문 ===\n$fullText\n===============');
      return fullText;
    } catch (e) {
      print('❌ 텍스트 인식 에러: $e');
      return '';
    }
  }

  // ────────────────────────────────────────────────────────────────────────────
  // 약 정보 추출 메인
  // ────────────────────────────────────────────────────────────────────────────
  Map<String, dynamic> extractMedicineInfo(String ocrText) {
    try {
      final cleanedText = _preprocessText(ocrText);
      final supplyDays = _extractSupplyDays(cleanedText);
      final dailyCount = _extractDailyCount(cleanedText);
      final rawNames = _extractMedicineNames(cleanedText);

      final categoryTally = <String, int>{};
      for (final name in rawNames) {
        final category = _lookupCategory(name);
        if (category != null) {
          categoryTally[category] = (categoryTally[category] ?? 0) + 1;
        }
      }

      final setName = _determineSetName(categoryTally, rawNames);
      final recommendedTimes = _buildRecommendedTimes(dailyCount);

      print('💊 setName: $setName');
      print('📦 며칠치: ${supplyDays ?? "미확인"}');
      print('🔁 1일 $dailyCount회');
      print('💊 약품 목록(${rawNames.length}개): $rawNames');
      print('🏷️ 카테고리: $categoryTally');

      return {
        'setName': setName,
        'medicines': rawNames,
        'supplyDays': supplyDays,
        'dailyCount': dailyCount,
        'recommendedTimes': recommendedTimes,
        'matchedCategories': categoryTally.keys.toList(),
        'rawText': ocrText,
      };
    } catch (e) {
      print('❌ 정보 추출 에러: $e');
      return {
        'setName': '처방약',
        'medicines': <String>[],
        'supplyDays': null,
        'dailyCount': 3,
        'recommendedTimes': _buildRecommendedTimes(3),
        'matchedCategories': <String>[],
        'rawText': ocrText,
      };
    }
  }

  // ────────────────────────────────────────────────────────────────────────────
  // 전처리: OCR 오류 문자 보정
  // ────────────────────────────────────────────────────────────────────────────
  String _preprocessText(String text) {
    return text
        .replaceAll('l일', '1일')
        .replaceAll('O일', '0일')
        .replaceAll('ㅇ(', '이(')
        .replaceAll(RegExp(r'[※◆◇▶▷►▸]'), ' ')
        .replaceAll(RegExp(r'\r\n'), '\n')
        .replaceAll(RegExp(r'\r'), '\n');
  }

  // ────────────────────────────────────────────────────────────────────────────
  // ⭐ 개선된 약품명 추출
  // ────────────────────────────────────────────────────────────────────────────
  List<String> _extractMedicineNames(String ocrText) {
    final names = <String>[];
    final lines = ocrText.split('\n');

    for (var line in lines) {
      line = line.trim();
      if (line.isEmpty) continue;
      if (_shouldExcludeLine(line)) continue;
      if (RegExp(r'^[\d\s.,/]+$').hasMatch(line)) continue;
      if (!RegExp(r'[가-힣a-zA-Z]').hasMatch(line)) continue;

      // ⭐ 우선순위 1: 별표(*) 약품명
      if (line.startsWith('*')) {
        final raw = line.substring(1);
        final name = _trimDosage(_cleanMedicineName(raw));
        if (_isValidMedicineName(name) && !names.contains(name)) {
          names.add(name);
          print('⭐ 별표 약품명: $name');
          continue;
        }
      }

      // ⭐ 우선순위 2: 제형 키워드 포함 패턴
      final formPattern = RegExp(
        r'([가-힣a-zA-Z]+(?:정|캡슐|시럽|액|산|환|연고|크림|겔|주|점안액|과립|서방정|이알|이알서방정))',
        caseSensitive: false,
      );
      final formMatch = formPattern.firstMatch(line);
      if (formMatch != null) {
        final name = _cleanMedicineName(formMatch.group(0)!);
        if (_isValidMedicineName(name) && !names.contains(name)) {
          names.add(name);
          print('💊 제형 패턴 약품명: $name');
          continue;
        }
      }

      // ⭐ 우선순위 3: mg/g 포함 라인에서 약품명 추출
      if (RegExp(r'\d+(?:\.\d+)?\s*(?:mg|mcg|g|ml)', caseSensitive: false).hasMatch(line)) {
        final beforeDose = line.split(RegExp(r'[\d_(]'))[0].trim();
        final name = _cleanMedicineName(
          beforeDose.startsWith('*') ? beforeDose.substring(1) : beforeDose,
        );
        if (_isValidMedicineName(name) && !names.contains(name)) {
          names.add(name);
          print('💊 용량라인 약품명: $name');
        }
      }
    }

    // ⭐ 보완: 전체 텍스트에서 별표 약품명 추가 스캔 (줄바꿈 실패 대비)
    _extractStarNamesFromFullText(ocrText, names);
    return names;
  }

  // ────────────────────────────────────────────────────────────────────────────
  // 전체 텍스트에서 별표 약품명 추가 스캔
  // ────────────────────────────────────────────────────────────────────────────
  void _extractStarNamesFromFullText(String text, List<String> existing) {
    // *약품명 패턴 전체 탐색
    final starPattern = RegExp(
      r'\*([가-힣a-zA-Z][가-힣a-zA-Z\d]+(?:정|캡슐|시럽|액|산|환|연고|크림|겔|서방정)?)',
    );
    for (final match in starPattern.allMatches(text)) {
      final name = _trimDosage(_cleanMedicineName(match.group(1)!));
      if (_isValidMedicineName(name) && !existing.contains(name)) {
        existing.add(name);
        print('🔍 전체텍스트 별표 약품명: $name');
      }
    }

    // "1회투약량" 앞의 약품명 추출
    final dosePattern = RegExp(
      r'([가-힣a-zA-Z]{3,}(?:정|캡슐|시럽|액|산|연고|서방정)[\d가-힣]*)\s*\d*회투약량',
    );
    for (final match in dosePattern.allMatches(text)) {
      final name = _cleanMedicineName(match.group(1)!);
      if (_isValidMedicineName(name) && !existing.contains(name)) {
        existing.add(name);
        print('🔍 투약량 앞 약품명: $name');
      }
    }
  }

  // ────────────────────────────────────────────────────────────────────────────
  // 헬퍼 함수들
  // ────────────────────────────────────────────────────────────────────────────
  bool _shouldExcludeLine(String line) {
    for (final kw in _excludeKeywords) {
      if (line.contains(kw)) return true;
    }
    for (final color in _colorWords) {
      if (line.contains(color)) return true;
    }
    return false;
  }

  String _cleanMedicineName(String raw) {
    return raw
        .replaceAll(RegExp(r'[*•\[\]"|!@#%^&]'), '')
        .replaceAll("'", '')
        .replaceAll('_', '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  // 용량 부분 제거: "뮤테란캡슐200밀리그람" → "뮤테란캡슐"
  String _trimDosage(String name) {
    return name
        .replaceAll(
          RegExp(r'\d+(?:\.\d+)?(?:밀리그람|밀리|mg|mcg|g|ml|밀).*$',
              caseSensitive: false),
          '')
        .trim();
  }

  bool _isValidMedicineName(String name) {
    if (name.length < 3 || name.length > 50) return false;
    if (!RegExp(r'[가-힣a-zA-Z]').hasMatch(name)) return false;
    for (final color in _colorWords) {
      if (name.contains(color)) return false;
    }
    for (final kw in _excludeKeywords) {
      if (name.contains(kw)) return false;
    }
    return true;
  }

  String _determineSetName(Map<String, int> categoryTally, List<String> rawNames) {
    if (categoryTally.isNotEmpty) {
      final sorted = categoryTally.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      if (sorted.length == 1 || sorted[0].value > sorted[1].value) {
        return sorted.first.key;
      }
      return '${sorted[0].key}·${sorted[1].key}';
    }
    // DB 미매칭 시 첫 번째 약품명 사용
    if (rawNames.isNotEmpty) {
      final best = rawNames.firstWhere(
        (n) => n.length >= 4,
        orElse: () => rawNames.first,
      );
      final simplified = best.split(RegExp(r'[\d(]'))[0].trim();
      if (simplified.length >= 3) return simplified;
      return best;
    }
    return '처방약';
  }

  // ────────────────────────────────────────────────────────────────────────────
  // 며칠치 추출
  // ────────────────────────────────────────────────────────────────────────────
  int? _extractSupplyDays(String text) {
    final patterns = [
      RegExp(r'총\s*투약\s*일수\s*[:\s]*(\d+)'),  // ⭐ 약봉투 실제 패턴
      RegExp(r'총투약일수\s*(\d+)'),
      RegExp(r'(\d+)\s*일분'),
      RegExp(r'(\d+)\s*일치'),
      RegExp(r'투약\s*일수\s*[:\s]\s*(\d+)'),
      RegExp(r'처방\s*일수\s*[:\s]\s*(\d+)'),
      RegExp(r'조제\s*일수\s*[:\s]\s*(\d+)'),
    ];
    for (final pattern in patterns) {
      final match = pattern.firstMatch(text);
      if (match != null) {
        final days = int.tryParse(match.group(1)!);
        if (days != null && days > 0 && days <= 365) {
          print('📦 며칠치 발견: $days일');
          return days;
        }
      }
    }
    return null;
  }

  // ────────────────────────────────────────────────────────────────────────────
  // 복용 횟수 추출
  // ────────────────────────────────────────────────────────────────────────────
  int _extractDailyCount(String text) {
    final patterns = [
      RegExp(r'1\s*일\s*투여\s*횟수\s*(\d)'),        // ⭐ 약봉투 실제 패턴
      RegExp(r'1\s*일\s*투약\s*횟수\s*[:\s]*(\d)'),
      RegExp(r'일\s*투여\s*횟수\s*(\d)'),
      RegExp(r'1\s*일\s*(\d)\s*회'),
      RegExp(r'하루\s*(\d)\s*[회번]'),
      RegExp(r'(\d)\s*회\s*/\s*일'),
    ];
    for (final pattern in patterns) {
      final match = pattern.firstMatch(text);
      if (match != null) {
        final count = int.tryParse(match.group(1)!);
        if (count != null && count >= 1 && count <= 3) {
          print('🔁 복용횟수: $count회');
          return count;
        }
      }
    }
    return 3; // 기본값: 3회
  }

  // ────────────────────────────────────────────────────────────────────────────
  // DB 카테고리 매칭
  // ────────────────────────────────────────────────────────────────────────────
  String? _lookupCategory(String medicineName) {
    final normalized = medicineName
        .toLowerCase()
        .replaceAll(RegExp(r'\s+'), '')
        .replaceAll(RegExp(r'[^\w가-힣]'), '');
    for (final entry in _medicineDatabase.entries) {
      final key = entry.key.toLowerCase().replaceAll(RegExp(r'\s+'), '');
      if (normalized.contains(key) || key.contains(normalized)) {
        print('   🏷️ "$medicineName" → ${entry.value}');
        return entry.value;
      }
    }
    print('   ❓ "$medicineName" → 미분류');
    return null;
  }

  // ────────────────────────────────────────────────────────────────────────────
  // 복용 시간 생성
  // ────────────────────────────────────────────────────────────────────────────
  List<TimeOfDay> _buildRecommendedTimes(int count) {
    switch (count) {
      case 1:
        return [const TimeOfDay(hour: 8, minute: 0)];
      case 2:
        return [
          const TimeOfDay(hour: 8, minute: 0),
          const TimeOfDay(hour: 20, minute: 0),
        ];
      case 3:
      default:
        return [
          const TimeOfDay(hour: 8, minute: 0),
          const TimeOfDay(hour: 13, minute: 0),
          const TimeOfDay(hour: 18, minute: 0),
        ];
    }
  }

  void dispose() {
    print('✅ OCR 리소스 정리 완료');
  }
}