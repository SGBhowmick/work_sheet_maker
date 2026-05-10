class HeaderLine {
  final String text;
  final double fontSize;
  final bool isBold;
  final bool isUnderlined; // New
  final String align; // New: 'left', 'center', 'right'

  HeaderLine({
    required this.text,
    required this.fontSize,
    this.isBold = false,
    this.isUnderlined = false,
    this.align = 'left',
  });

  Map<String, dynamic> toMap() => {
    'text': text,
    'fontSize': fontSize,
    'isBold': isBold,
    'isUnderlined': isUnderlined,
    'align': align,
  };

  factory HeaderLine.fromMap(Map<String, dynamic> map) {
    return HeaderLine(
      text: map['text'] ?? '',
      fontSize: (map['fontSize'] ?? 14.0).toDouble(),
      isBold: map['isBold'] ?? false,
      isUnderlined: map['isUnderlined'] ?? false,
      align: map['align'] ?? 'left',
    );
  }
}
