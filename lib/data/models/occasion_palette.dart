import 'package:equatable/equatable.dart';

class OccasionPalette extends Equatable {
  final String occasion;
  final List<String> emphasizedColors;
  final String styleNote;

  const OccasionPalette({
    required this.occasion,
    required this.emphasizedColors,
    required this.styleNote,
  });

  @override
  List<Object?> get props => [occasion, emphasizedColors, styleNote];
}
