/// تسجيلات صوتية — تعمل دون إنترنت (مدمجة داخل التطبيق)
class DuaaAudio {
  final String title;
  final String subtitle;
  final String source;
  final String asset;
  final String duration;
  const DuaaAudio({
    required this.title,
    required this.subtitle,
    required this.source,
    required this.asset,
    required this.duration,
  });
}

const List<DuaaAudio> duaAudios = [
  DuaaAudio(
    title: 'أَدْعِيَةٌ قُرْآنِيَّة — مجموعة',
    subtitle: 'من البرامج الإذاعية',
    source: 'أسامة المحطوري',
    asset: 'assets/duas/quranic_usama.mp3',
    duration: '١٦:٢٥',
  ),
  DuaaAudio(
    title: 'دُعَاءُ الطَّلَبِ وَالرَّجَاء',
    subtitle: 'من قناة زوامل',
    source: 'أسامة المحطوري',
    asset: 'assets/duas/talab_waraja.mp3',
    duration: '١١:٣٧',
  ),
  DuaaAudio(
    title: 'دُعَاءُ الِافْتِتَاح',
    subtitle: 'البرنامج الرمضاني',
    source: 'ياسر المطري',
    asset: 'assets/duas/iftitah_yasser.mp3',
    duration: '٨:٤٠',
  ),
  DuaaAudio(
    title: 'دُعَاءُ الِافْتِتَاح',
    subtitle: 'من قناة زوامل',
    source: 'السيد عبدالملك الحوثي',
    asset: 'assets/duas/iftitah_abdulmalik.mp3',
    duration: '٧:٣٢',
  ),
  DuaaAudio(
    title: 'البَرْنَامَجُ الرَّمَضَانِيّ',
    subtitle: 'دعاء مختار',
    source: 'عبدالوهاب الجلال',
    asset: 'assets/duas/ramadan_program.mp3',
    duration: '١٨:١٨',
  ),
  DuaaAudio(
    title: 'الأَدْعِيَةُ المُخْتَارَةُ لِشَهْرِ رَمَضَان',
    subtitle: 'من برنامج رجال الله',
    source: 'قناة حسن الهادي',
    asset: 'assets/duas/ramadan_selected.mp3',
    duration: '٢١:٣٨',
  ),
  DuaaAudio(
    title: 'مُنَاجَاةُ الإِمَامِ عَلِيٍّ عَلَيْهِ السَّلَام',
    subtitle: 'دعاء ومناجاة',
    source: 'الإمام علي عليه السلام',
    asset: 'assets/duas/manajat_ali.mp3',
    duration: '٩:٣٦',
  ),
  DuaaAudio(
    title: 'تَسْبِيحُ رَجَب',
    subtitle: 'بدون موسيقى',
    source: 'عبدالعظيم عزالدين',
    asset: 'assets/duas/tasbih_rajab.mp3',
    duration: '٠:٣٧',
  ),
  DuaaAudio(
    title: 'الإسْتِغْفَار الجماعي',
    subtitle: 'من برنامج رجال الله',
    source: ':@Hassen_Al_hadi قناة',
    asset: 'assets/duas/istighfar.mp3',
    duration: '١٠:٤٠',
  ),
  DuaaAudio(
    title: 'التَّسْبِيح الجماعي',
    subtitle: 'من برنامج رجال الله',
    source: ':@Hassen_Al_hadi قناة',
    asset: 'assets/duas/tasbih.mp3',
    duration: '٩:٢٠',
  ),
  DuaaAudio(
    title: 'وَسَبِّحُوهُ بُكْرَةً وَأَصِيلاً',
    subtitle: 'أذكار الصباح والمساء',
    source: ':@Hassen_Al_hadi قناة',
    asset: 'assets/duas/subh.mp3',
    duration: '٩:٠٢',
  ),
];
