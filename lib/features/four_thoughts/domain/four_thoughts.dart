/// One of the four thoughts that turn the mind: the reflections that come
/// before the counted practices.
class FourThought {
  const FourThought({
    required this.heading,
    required this.verse,
    required this.meaning,
  });

  /// In Tibetan.
  final String heading;

  /// The Tibetan verse, line by line.
  final List<String> verse;

  /// The verse in English.
  final String meaning;
}

/// PLACEHOLDER TEXT, not approved for release. The English is a draft
/// paraphrase and the Tibetan follows a prototype; a practitioner has to
/// approve or replace both. It stays here rather than in the ARB files so that
/// draft text doesn't reach the shared translation project.
const fourThoughts = [
  FourThought(
    // Precious human life.
    heading: 'དལ་འབྱོར་གྱི་མི་ལུས་རིན་ཆེན་བསམ་པ།',
    verse: [
      // The source has དུམྺ་ར, which the app's Tibetan font can't draw.
      'དལ་འབྱོར་རྙེད་དཀའ་ཨུ་དུམྦ་ར་འདྲ། །',
      'རྙེད་ན་དོན་ཆེ་ཡིད་བཞིན་ནོར་ལས་ལྷག །',
      'འདི་འདྲ་རྙེད་པ་ད་རིས་ཙམ་ཞིག་ལ། །',
      'དོན་ཆེན་གཏན་གྱི་འདུན་མ་མི་སྒྲུབ་པར། །',
      'དོན་མེད་ཆུད་ཟར་གྱུར་པ་བདག་ཅག་ལ། །',
      'དཀོན་མཆོག་ཀུན་འདུས་བླ་མའི་ཐུགས་རྗེ་གཟིགས། །',
      'དལ་འབྱོར་དོན་ཡོད་བྱེད་པར་བྱིན་གྱིས་རློབས། །',
    ],
    meaning:
        'This free and fortunate life is as rare as the udumbara flower and worth more than a wish-fulfilling jewel. '
        'We have it this once, and still we let it slip by. '
        'Guru, union of all the Jewels, look on us with compassion. '
        'Bless us to make this life meaningful.',
  ),
  FourThought(
    // Impermanence.
    heading: 'འཆི་བ་དང་མི་རྟག་པར་བསམ་པ།',
    verse: [
      'འདུས་བྱས་ཐམས་ཅད་མི་རྟག་གློག་བཞིན་གཡོ། །',
      'སྣོད་བཅུད་གང་ལ་བསམས་ཀྱང་འཇིག་པའི་ཆོས། །',
      'འཆི་བ་ངེས་ཤིང་ནམ་འཆི་ཆ་མེད་ཀྱང་། །',
      'རྟག་འཛིན་སེམས་ཀྱིས་རང་མགོ་བསྐོར་ནས་སུ། །',
      'བག་མེད་ངང་དུ་གནས་པ་བདག་ཅག་ལ། །',
      'དཀོན་མཆོག་ཀུན་འདུས་བླ་མའི་ཐུགས་རྗེས་གཟིགས། །',
      'མི་རྟག་འཆི་བ་དྲན་པར་བྱིན་གྱིས་རློབས། །',
    ],
    meaning:
        'Everything made is impermanent, flickering like lightning. '
        'The world and all who live in it will pass. '
        'We are sure to die and cannot know when, yet we fool ourselves that things last. '
        'Guru, look on us with compassion. '
        'Bless us to remember impermanence and death.',
  ),
  FourThought(
    // Karma, cause and effect.
    heading: 'ལས་རྒྱུ་འབྲས་ལ་བསམ་པ།',
    verse: [
      'དཀར་ནག་ལས་འབྲས་ནམ་ཡང་ཆུད་མི་ཟ། །',
      'རྒྱུ་འབྲས་བསླུ་བ་མེད་པའི་ལམ་འདི་ལས། །',
      'འཁོར་དང་མྱ་ངན་འདས་པའི་ཆོས་སུ་སྣང་། །',
      'རང་བྱས་རང་ལ་སྨིན་པར་ངེས་ན་ཡང་། །',
      'ཚུལ་བཞིན་འཇུག་ལྡོག་མི་ནུས་བདག་ཅག་ལ། །',
      'དཀོན་མཆོག་ཀུན་འདུས་བླ་མའི་ཐུགས་རྗེས་གཟིགས། །',
      'དགེ་སྡིག་བླང་དོར་བགྱིད་པར་བྱིན་གྱིས་རློབས། །',
    ],
    meaning:
        'Good and harmful acts never go to waste. '
        'From unfailing cause and effect, samsara and nirvana appear. '
        'What we do ripens on us alone, yet we do not act on this as we should. '
        'Guru, look on us with compassion. '
        'Bless us to take up virtue and give up harm.',
  ),
  FourThought(
    // The faults of samsara.
    heading: 'འཁོར་བའི་ཉེས་དམིགས་བསམ་པ།',
    verse: [
      'བཟོད་པར་དཀའ་བའི་སྡུག་བསྔལ་མང་དང་ལྡན། །',
      'བདེ་བར་སྣང་བས་ཡིད་བསླུས་འགྱུར་བ་ཅན། །',
      'ཟག་བཅས་ཕུང་པོ་མཐའ་དག་སྡུག་བསྔལ་རྒྱུ། །',
      'ཁམས་གསུམ་འཁོར་བ་མེ་ཡི་འབོས་འདྲ་ཡང་། །',
      'དེ་ལྟར་མི་ཤེས་ཆགས་ལྡན་བདག་ཅག་ལ། །',
      'དཀོན་མཆོག་ཀུན་འདུས་བླ་མའི་ཐུགས་རྗེས་གཟིགས། །',
      'ངེས་འབྱུང་བསམ་པ་སྐྱེ་བར་བྱིན་གྱིས་རློབས། །',
    ],
    meaning:
        'Samsara is full of suffering that is hard to bear. '
        'Its pleasures deceive us and then change. '
        'The three realms are like a pit of fire, yet we do not see it and stay attached. '
        'Guru, look on us with compassion. '
        'Bless us with the wish to be free.',
  ),
];

/// The index in [fourThoughts] for [date]'s calendar day: the next thought each
/// day, the same one all day.
int fourThoughtOfDay(DateTime date) {
  final day = DateTime.utc(date.year, date.month, date.day);
  return day.millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay %
      fourThoughts.length;
}
