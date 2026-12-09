import 'dart:convert';
import 'dart:math' as math;

class BanglaQrPayload {
  final String raw;
  final String guid;
  final String accountNumber;
  final String accountType;
  final String merchantName;
  final String city;
  final String currencyCode;
  final double? amount;
  final bool isDynamic;
  final bool isValidCrc;

  const BanglaQrPayload({
    required this.raw,
    required this.guid,
    required this.accountNumber,
    required this.accountType,
    required this.merchantName,
    required this.city,
    required this.currencyCode,
    this.amount,
    required this.isDynamic,
    required this.isValidCrc,
  });

  static String crc16Ccitt(String input) {
    int crc = 0xFFFF;
    final bytes = utf8.encode(input);
    for (final b in bytes) {
      crc ^= (b & 0xFF) << 8;
      for (int j = 0; j < 8; j++) {
        if ((crc & 0x8000) != 0) {
          crc = ((crc << 1) ^ 0x1021) & 0xFFFF;
        } else {
          crc = (crc << 1) & 0xFFFF;
        }
      }
    }
    return crc.toRadixString(16).toUpperCase().padStart(4, '0');
  }

  static String _tlv(String tag, String value) {
    final len = value.length.toString().padLeft(2, '0');
    return '$tag$len$value';
  }

  static String build({
    required String phone,
    required String name,
    double amount = 0,
    String accountType = 'PERSONAL',
    String city = 'Dhaka',
  }) {
    final cleanPhone = phone.replaceAll(RegExp(r'\D'), '');
    final asciiName = name
        .replaceAll(RegExp(r'[^\x20-\x7E]'), '')
        .trim();
    final safeName = (asciiName.isEmpty ? 'My Cash User' : asciiName)
        .substring(0, math.min(25, (asciiName.isEmpty ? 'My Cash User' : asciiName).length));

    final mai = _tlv('00', 'bd.banglaqr') +
        _tlv('01', cleanPhone.isEmpty ? '01712345678' : cleanPhone) +
        _tlv('02', accountType);

    final buffer = StringBuffer()
      ..write(_tlv('00', '01'))
      ..write(_tlv('01', amount > 0 ? '12' : '11'))
      ..write(_tlv('26', mai))
      ..write(_tlv('52', '5999'))
      ..write(_tlv('53', '050'));

    if (amount > 0) {
      final formattedAmt = amount == amount.roundToDouble()
          ? amount.toInt().toString()
          : amount.toStringAsFixed(2);
      buffer.write(_tlv('54', formattedAmt));
    }

    buffer
      ..write(_tlv('58', 'BD'))
      ..write(_tlv('59', safeName))
      ..write(_tlv('60', city))
      ..write('6304');

    final withoutCrc = buffer.toString();
    return '$withoutCrc${crc16Ccitt(withoutCrc)}';
  }

  static Map<String, String> _parseTlvMap(String data) {
    final map = <String, String>{};
    int idx = 0;
    while (idx + 4 <= data.length) {
      final tag = data.substring(idx, idx + 2);
      final lenStr = data.substring(idx + 2, idx + 4);
      final len = int.tryParse(lenStr);
      if (len == null || len < 0 || idx + 4 + len > data.length) {
        break;
      }
      final val = data.substring(idx + 4, idx + 4 + len);
      map[tag] = val;
      idx += 4 + len;
    }
    return map;
  }

  static BanglaQrPayload? parse(String rawInput) {
    final trimmed = rawInput.trim();
    if (trimmed.isEmpty) return null;

    if (trimmed.startsWith('0002')) {
      final top = _parseTlvMap(trimmed);
      if (top.isEmpty) return null;

      bool validCrc = false;
      final crcIdx = trimmed.lastIndexOf('6304');
      if (crcIdx != -1 && crcIdx + 8 == trimmed.length) {
        final body = trimmed.substring(0, crcIdx + 4);
        final givenCrc = trimmed.substring(crcIdx + 4).toUpperCase();
        validCrc = crc16Ccitt(body) == givenCrc;
      }

      String guid = 'bd.banglaqr';
      String accountNumber = '';
      String accountType = 'MERCHANT';
      for (final tag in ['26', '27', '28', '29']) {
        if (top.containsKey(tag)) {
          final sub = _parseTlvMap(top[tag]!);
          guid = sub['00'] ?? guid;
          accountNumber = sub['01'] ?? accountNumber;
          accountType = sub['02'] ?? accountType;
          break;
        }
      }

      final amountVal = top['54'] != null ? double.tryParse(top['54']!) : null;
      return BanglaQrPayload(
        raw: trimmed,
        guid: guid,
        accountNumber: accountNumber.isEmpty ? '01700000000' : accountNumber,
        accountType: accountType,
        merchantName: top['59'] ?? 'Bangla QR Merchant',
        city: top['60'] ?? 'Dhaka',
        currencyCode: top['53'] ?? '050',
        amount: amountVal,
        isDynamic: top['01'] == '12' || (amountVal != null && amountVal > 0),
        isValidCrc: validCrc,
      );
    }

    var digits = trimmed.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('8801') && digits.length == 13) {
      digits = digits.substring(2);
    }
    if (digits.length == 11 && RegExp(r'^01[3-9]\d{8}$').hasMatch(digits)) {
      return BanglaQrPayload(
        raw: trimmed,
        guid: 'bd.banglaqr',
        accountNumber: digits,
        accountType: 'PERSONAL',
        merchantName: 'My Cash ($digits)',
        city: 'Dhaka',
        currencyCode: '050',
        isDynamic: false,
        isValidCrc: true,
      );
    }

    return null;
  }
}

class QrCodeMatrix {
  final int version;
  final int size;
  final List<List<bool>> modules;

  const QrCodeMatrix({
    required this.version,
    required this.size,
    required this.modules,
  });

  static const List<int> _capM = [0, 14, 26, 42, 62, 84, 106, 122, 152, 180, 213];

  static const List<List<int>> _ecSpecM = [
    [],
    [16, 26, 1],
    [28, 44, 1],
    [44, 70, 1],
    [32, 50, 2],
    [43, 67, 2],
    [27, 43, 4],
    [31, 49, 4],
    [38, 60, 2, 39, 61, 2],
    [36, 58, 3, 37, 59, 2],
    [43, 69, 4, 44, 70, 1],
  ];

  static const List<List<int>> _alignCoords = [
    [],
    [],
    [6, 18],
    [6, 22],
    [6, 26],
    [6, 30],
    [6, 34],
    [6, 22, 38],
    [6, 24, 42],
    [6, 26, 46],
    [6, 28, 50],
  ];

  static final List<int> _gfExp = List<int>.filled(512, 0);
  static final List<int> _gfLog = List<int>.filled(256, 0);
  static bool _gfReady = false;

  static void _initGf() {
    if (_gfReady) return;
    int x = 1;
    for (int i = 0; i < 255; i++) {
      _gfExp[i] = x;
      _gfLog[x] = i;
      x <<= 1;
      if ((x & 0x100) != 0) x ^= 0x11D;
    }
    for (int i = 255; i < 512; i++) {
      _gfExp[i] = _gfExp[i - 255];
    }
    _gfReady = true;
  }

  static int _gfMul(int a, int b) {
    if (a == 0 || b == 0) return 0;
    return _gfExp[_gfLog[a] + _gfLog[b]];
  }

  static List<int> _rsGenPoly(int deg) {
    List<int> g = [1];
    for (int i = 0; i < deg; i++) {
      final next = List<int>.filled(g.length + 1, 0);
      for (int j = 0; j < g.length; j++) {
        next[j] ^= g[j];
        next[j + 1] ^= _gfMul(g[j], _gfExp[i]);
      }
      g = next;
    }
    return g;
  }

  static List<int> _rsEncode(List<int> data, int ecCount) {
    final gen = _rsGenPoly(ecCount);
    final res = [...data, ...List<int>.filled(ecCount, 0)];
    for (int i = 0; i < data.length; i++) {
      final coef = res[i];
      if (coef != 0) {
        for (int j = 0; j < gen.length; j++) {
          res[i + j] ^= _gfMul(gen[j], coef);
        }
      }
    }
    return res.sublist(data.length);
  }

  static QrCodeMatrix encode(String text) {
    _initGf();
    final bytes = utf8.encode(text);
    int ver = 1;
    while (ver <= 10 && bytes.length > _capM[ver]) {
      ver++;
    }
    if (ver > 10) {
      throw ArgumentError('Bangla QR payload exceeds maximum supported length');
    }

    final spec = _ecSpecM[ver];
    final blockDataCounts = <int>[];
    final blockEcCounts = <int>[];
    int totalDataCodewords = 0;

    for (int i = 0; i < spec.length; i += 3) {
      final d = spec[i];
      final t = spec[i + 1];
      final c = spec[i + 2];
      for (int k = 0; k < c; k++) {
        blockDataCounts.add(d);
        blockEcCounts.add(t - d);
        totalDataCodewords += d;
      }
    }

    final bits = <int>[];
    void pushBits(int val, int len) {
      for (int i = len - 1; i >= 0; i--) {
        bits.add((val >> i) & 1);
      }
    }

    pushBits(0x4, 4);
    pushBits(bytes.length, ver <= 9 ? 8 : 16);
    for (final b in bytes) {
      pushBits(b, 8);
    }

    final maxBits = totalDataCodewords * 8;
    final term = math.min(4, maxBits - bits.length);
    pushBits(0, term);
    while (bits.length % 8 != 0) {
      bits.add(0);
    }

    final dataCodewords = <int>[];
    for (int i = 0; i < bits.length; i += 8) {
      int v = 0;
      for (int j = 0; j < 8; j++) {
        v = (v << 1) | bits[i + j];
      }
      dataCodewords.add(v);
    }

    int padIdx = 0;
    while (dataCodewords.length < totalDataCodewords) {
      dataCodewords.add(padIdx.isEven ? 0xEC : 0x11);
      padIdx++;
    }

    int offset = 0;
    final dataBlocks = <List<int>>[];
    final ecBlocks = <List<int>>[];
    for (int i = 0; i < blockDataCounts.length; i++) {
      final dCount = blockDataCounts[i];
      final slice = dataCodewords.sublist(offset, offset + dCount);
      offset += dCount;
      dataBlocks.add(slice);
      ecBlocks.add(_rsEncode(slice, blockEcCounts[i]));
    }

    final finalCodewords = <int>[];
    final maxDataLen = dataBlocks.map((b) => b.length).reduce(math.max);
    for (int i = 0; i < maxDataLen; i++) {
      for (final b in dataBlocks) {
        if (i < b.length) finalCodewords.add(b[i]);
      }
    }
    final maxEcLen = ecBlocks.map((b) => b.length).reduce(math.max);
    for (int i = 0; i < maxEcLen; i++) {
      for (final b in ecBlocks) {
        if (i < b.length) finalCodewords.add(b[i]);
      }
    }

    final size = ver * 4 + 17;
    final grid = List.generate(size, (_) => List<bool>.filled(size, false));
    final isFunc = List.generate(size, (_) => List<bool>.filled(size, false));

    void setFunc(int r, int c, bool val) {
      if (r >= 0 && r < size && c >= 0 && c < size) {
        grid[r][c] = val;
        isFunc[r][c] = true;
      }
    }

    void drawFinder(int r0, int c0) {
      for (int dr = -1; dr <= 7; dr++) {
        for (int dc = -1; dc <= 7; dc++) {
          final r = r0 + dr;
          final c = c0 + dc;
          if (r < 0 || r >= size || c < 0 || c >= size) continue;
          final inOuter = dr >= 0 && dr <= 6 && dc >= 0 && dc <= 6;
          final val = inOuter &&
              (dr == 0 ||
                  dr == 6 ||
                  dc == 0 ||
                  dc == 6 ||
                  (dr >= 2 && dr <= 4 && dc >= 2 && dc <= 4));
          setFunc(r, c, val);
        }
      }
    }

    drawFinder(0, 0);
    drawFinder(0, size - 7);
    drawFinder(size - 7, 0);

    final align = _alignCoords[ver];
    for (final r in align) {
      for (final c in align) {
        if ((r < 9 && c < 9) ||
            (r < 9 && c >= size - 8) ||
            (r >= size - 8 && c < 9)) {
          continue;
        }
        for (int dr = -2; dr <= 2; dr++) {
          for (int dc = -2; dc <= 2; dc++) {
            final val = dr.abs() == 2 || dc.abs() == 2 || (dr == 0 && dc == 0);
            setFunc(r + dr, c + dc, val);
          }
        }
      }
    }

    for (int i = 8; i < size - 8; i++) {
      setFunc(6, i, i.isEven);
      setFunc(i, 6, i.isEven);
    }
    setFunc(size - 8, 8, true);

    for (int i = 0; i < 9; i++) {
      if (i != 6) {
        isFunc[8][i] = true;
        isFunc[i][8] = true;
      }
    }
    for (int i = 0; i < 8; i++) {
      isFunc[8][size - 1 - i] = true;
      if (i < 7) isFunc[size - 1 - i][8] = true;
    }

    if (ver >= 7) {
      int rem = ver << 12;
      const gen = 0x1F25;
      for (int i = 17; i >= 12; i--) {
        if (((rem >> i) & 1) != 0) rem ^= gen << (i - 12);
      }
      final vbits = (ver << 12) | rem;
      for (int i = 0; i < 18; i++) {
        final bit = ((vbits >> i) & 1) != 0;
        final r = i ~/ 3;
        final c = size - 11 + (i % 3);
        setFunc(r, c, bit);
        setFunc(c, r, bit);
      }
    }

    final allBits = <bool>[];
    for (final cw in finalCodewords) {
      for (int i = 7; i >= 0; i--) {
        allBits.add(((cw >> i) & 1) != 0);
      }
    }

    int bitIdx = 0;
    bool up = true;
    for (int col = size - 1; col >= 1; col -= 2) {
      if (col == 6) col--;
      for (int step = 0; step < size; step++) {
        final r = up ? (size - 1 - step) : step;
        for (int dc = 0; dc < 2; dc++) {
          final c = col - dc;
          if (!isFunc[r][c]) {
            grid[r][c] = bitIdx < allBits.length ? allBits[bitIdx++] : false;
          }
        }
      }
      up = !up;
    }

    int bestPenalty = 1 << 30;
    List<List<bool>> bestMatrix = grid;

    for (int mask = 0; mask < 8; mask++) {
      final candidate = List.generate(size, (r) {
        return List.generate(size, (c) {
          if (isFunc[r][c]) return grid[r][c];
          final inv = switch (mask) {
            0 => (r + c) % 2 == 0,
            1 => r % 2 == 0,
            2 => c % 3 == 0,
            3 => (r + c) % 3 == 0,
            4 => ((r ~/ 2) + (c ~/ 3)) % 2 == 0,
            5 => ((r * c) % 2 + (r * c) % 3) == 0,
            6 => (((r * c) % 2 + (r * c) % 3) % 2) == 0,
            _ => (((r + c) % 2 + (r * c) % 3) % 2) == 0,
          };
          return inv ? !grid[r][c] : grid[r][c];
        });
      });

      _applyFormatInfo(candidate, size, mask);
      final penalty = _evaluatePenalty(candidate, size);
      if (penalty < bestPenalty) {
        bestPenalty = penalty;
        bestMatrix = candidate;
      }
    }

    return QrCodeMatrix(version: ver, size: size, modules: bestMatrix);
  }

  static void _applyFormatInfo(List<List<bool>> m, int size, int mask) {
    final data = mask;
    int rem = data << 10;
    const gen = 0x537;
    for (int i = 14; i >= 10; i--) {
      if (((rem >> i) & 1) != 0) rem ^= gen << (i - 10);
    }
    final fmt = ((data << 10) | rem) ^ 0x5412;

    bool bitAt(int idx) => ((fmt >> idx) & 1) != 0;

    for (int i = 0; i <= 5; i++) {
      m[8][i] = bitAt(14 - i);
      m[i][8] = bitAt(i);
    }
    m[8][7] = bitAt(8);
    m[8][8] = bitAt(7);
    m[7][8] = bitAt(6);

    for (int i = 0; i < 7; i++) {
      m[size - 1 - i][8] = bitAt(14 - i);
    }
    for (int i = 0; i < 8; i++) {
      m[8][size - 8 + i] = bitAt(7 - i);
    }
  }

  static int _evaluatePenalty(List<List<bool>> m, int size) {
    int penalty = 0;
    for (int r = 0; r < size; r++) {
      int run = 1;
      for (int c = 1; c < size; c++) {
        if (m[r][c] == m[r][c - 1]) {
          run++;
        } else {
          if (run >= 5) penalty += 3 + (run - 5);
          run = 1;
        }
      }
      if (run >= 5) penalty += 3 + (run - 5);
    }
    for (int c = 0; c < size; c++) {
      int run = 1;
      for (int r = 1; r < size; r++) {
        if (m[r][c] == m[r - 1][c]) {
          run++;
        } else {
          if (run >= 5) penalty += 3 + (run - 5);
          run = 1;
        }
      }
      if (run >= 5) penalty += 3 + (run - 5);
    }
    for (int r = 0; r < size - 1; r++) {
      for (int c = 0; c < size - 1; c++) {
        final v = m[r][c];
        if (v == m[r][c + 1] && v == m[r + 1][c] && v == m[r + 1][c + 1]) {
          penalty += 3;
        }
      }
    }
    return penalty;
  }
}
