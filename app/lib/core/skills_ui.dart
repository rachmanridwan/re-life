import '../design_system/design_system.dart';

/// Icon per skill id (config/skills.json). The canvas icon set has no swimming/martial-arts/etc.
/// glyphs, so those use the closest existing one until the artist adds more.
const skillIcons = <String, ReIconId>{
  'walking': ReIconId.walking,
  'running': ReIconId.running,
  'cycling': ReIconId.cycling,
  'swimming': ReIconId.cloud,
  'strength': ReIconId.lifting,
  'calisthenics': ReIconId.str,
  'hiit': ReIconId.timer,
  'yoga': ReIconId.vit,
  'martial_arts': ReIconId.shield,
  'sports': ReIconId.target,
  'sleep': ReIconId.sleep,
  'mindfulness': ReIconId.sparkle,
  'programming': ReIconId.code,
  'design': ReIconId.design,
  'music': ReIconId.music,
  'writing': ReIconId.design,
  'language': ReIconId.language,
  'study': ReIconId.reading,
  'reading': ReIconId.reading,
};

ReIconId skillIcon(String? id) => skillIcons[id] ?? ReIconId.star;

/// Attribute metadata (names, measured vs earned) from GAME_DESIGN §5.
class AttrMeta {
  const AttrMeta(this.code, this.name, this.icon, this.kind);
  final String code;
  final String name;
  final ReIconId icon;
  final AttributeKind kind;
}

const attrOrder = ['STR', 'AGI', 'VIT', 'INT', 'DEX', 'WIL'];

const attrMeta = <String, AttrMeta>{
  'STR': AttrMeta('STR', 'Strength', ReIconId.str, AttributeKind.measured),
  'AGI': AttrMeta('AGI', 'Agility', ReIconId.agi, AttributeKind.measured),
  'VIT': AttrMeta('VIT', 'Vitality', ReIconId.vit, AttributeKind.measured),
  'INT': AttrMeta(
    'INT',
    'Intelligence',
    ReIconId.intelligence,
    AttributeKind.earned,
  ),
  'DEX': AttrMeta('DEX', 'Dexterity', ReIconId.dex, AttributeKind.earned),
  'WIL': AttrMeta('WIL', 'Willpower', ReIconId.wil, AttributeKind.earned),
};
