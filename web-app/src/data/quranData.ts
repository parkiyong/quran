export type RevelationType = 'Makki' | 'Madani';

export type TabId = 'surahs' | 'juz' | 'bookmarks';

export type RevelationFilter = 'All' | RevelationType;

export interface Surah {
  number: number;
  name: string;
  arabic: string;
  revelation: RevelationType;
  ayahs: number;
  page: number;
  previewArabic: string;
  previewEng: string;
}

export interface RecentPage {
  page: number;
  surahNumber: number;
  surahName: string;
  heroTitle: string;
  detail: string;
  progress: number;
}

export interface JuzItem {
  number: number;
  name: string;
  arabic: string;
  range: string;
  page: number;
  surahNumber: number;
}

export interface ActiveReading {
  page: number;
  surahNumber: number;
  surahName: string;
  heroTitle: string;
  detail: string;
  progress: number;
}

export const SURAHS: Surah[] = [
  {
    number: 1,
    name: 'Al-Fātihah',
    arabic: 'الفَاتِحَة',
    revelation: 'Makki',
    ayahs: 7,
    page: 1,
    previewArabic:
      'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ ۝ الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ',
    previewEng:
      'In the name of Allah, the Entirely Merciful, the Especially Merciful. All praise is due to Allah, Lord of the worlds.',
  },
  {
    number: 2,
    name: 'Al-Baqarah',
    arabic: 'البَقَرَة',
    revelation: 'Madani',
    ayahs: 286,
    page: 2,
    previewArabic:
      'الم ۝ ذَٰلِكَ الْكِتَابُ لَا رَيْبَ ۛ فِيهِ ۛ هُدًى لِّلْمُتَّقِينَ',
    previewEng:
      'Alif, Lam, Meem. This is the Book about which there is no doubt, a guidance for those conscious of Allah.',
  },
  {
    number: 3,
    name: 'Āli-‘Imrān',
    arabic: 'آل عِمْرَان',
    revelation: 'Madani',
    ayahs: 200,
    page: 50,
    previewArabic: 'الم ۝ اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ',
    previewEng:
      'Alif, Lam, Meem. Allah — there is no deity except Him, the Ever-Living, the Sustainer of existence.',
  },
  {
    number: 4,
    name: 'An-Nisā’',
    arabic: 'النِّسَاء',
    revelation: 'Madani',
    ayahs: 176,
    page: 77,
    previewArabic:
      'يَا أَيُّهَا النَّاسُ اتَّقُوا رَبَّكُمُ الَّذِي خَلَقَكُم مِّن نَّفْسٍ وَاحِدَةٍ',
    previewEng:
      'O mankind, fear your Lord, who created you from one soul and created from it its mate.',
  },
  {
    number: 5,
    name: 'Al-Mā’idah',
    arabic: 'المَائِدَة',
    revelation: 'Madani',
    ayahs: 120,
    page: 106,
    previewArabic: 'يَا أَيُّهَا الَّذِينَ آمَنُوا أَوْفُوا بِالْعُقُودِ',
    previewEng: 'O you who have believed, fulfill all contracts.',
  },
  {
    number: 6,
    name: 'Al-An‘ām',
    arabic: 'الأَنْعَام',
    revelation: 'Makki',
    ayahs: 165,
    page: 128,
    previewArabic:
      'الْحَمْدُ لِلَّهِ الَّذِي خَلَقَ السَّمَاوَاتِ وَالْأَرْضَ وَجَعَلَ الظُّلُمَاتِ وَالنُّورَ',
    previewEng:
      'All praise is due to Allah, who created the heavens and the earth and made the darkness and the light.',
  },
  {
    number: 7,
    name: 'Al-A‘rāf',
    arabic: 'الأَعْرَاف',
    revelation: 'Makki',
    ayahs: 206,
    page: 151,
    previewArabic:
      'المص ۝ كِتَابٌ أُنزِلَ إِلَيْكَ فَلَا يَكُن فِي صَدْرِكَ حَرَجٌ مِّنْهُ',
    previewEng:
      'Alif, Lam, Meem, Sad. A Book revealed to you — so let there not be in your breast any distress therefrom.',
  },
  {
    number: 8,
    name: 'Al-Anfāl',
    arabic: 'الأَنْفَال',
    revelation: 'Madani',
    ayahs: 75,
    page: 177,
    previewArabic:
      'يَسْأَلُونَكَ عَنِ الْأَنفَالِ ۖ قُلِ الْأَنفَالُ لِلَّهِ وَالرَّسُولِ',
    previewEng:
      "They ask you about the bounties of war. Say, 'The bounties belong to Allah and the Messenger.'",
  },
  {
    number: 9,
    name: 'At-Tawbah',
    arabic: 'التَّوْبَة',
    revelation: 'Madani',
    ayahs: 129,
    page: 187,
    previewArabic:
      'بَرَاءَةٌ مِّنَ اللَّهِ وَرَسُولِهِ إِلَى الَّذِينَ عَاهَدتُّم مِّنَ الْمُشْرِكِينَ',
    previewEng:
      'A declaration of disassociation from Allah and His Messenger to those with whom you had made a treaty.',
  },
  {
    number: 10,
    name: 'Yūnus',
    arabic: 'يُونُس',
    revelation: 'Makki',
    ayahs: 109,
    page: 208,
    previewArabic: 'الر ۚ تِلْكَ آيَاتُ الْكِتَابِ الْحَكِيمِ',
    previewEng: 'Alif, Lam, Ra. These are the verses of the wise Book.',
  },
];

export const RECENT_PAGES: RecentPage[] = [
  {
    page: 2,
    surahNumber: 2,
    surahName: 'Al-Baqarah',
    heroTitle: 'Surah Al-Baqarah',
    detail: "Ayah 1–5 • Juz' 1",
    progress: 22,
  },
  {
    page: 77,
    surahNumber: 4,
    surahName: 'An-Nisā’',
    heroTitle: 'Surah An-Nisā’',
    detail: "Ayah 1–6 • Juz' 4",
    progress: 54,
  },
  {
    page: 49,
    surahNumber: 2,
    surahName: 'Al-Baqarah',
    heroTitle: 'Surah Al-Baqarah',
    detail: "Ayah 283–286 • Juz' 3",
    progress: 98,
  },
  {
    page: 50,
    surahNumber: 3,
    surahName: 'Āli-‘Imrān',
    heroTitle: 'Surah Āli-‘Imrān',
    detail: "Ayah 1–9 • Juz' 3",
    progress: 12,
  },
  {
    page: 51,
    surahNumber: 3,
    surahName: 'Āli-‘Imrān',
    heroTitle: 'Surah Āli-‘Imrān',
    detail: "Ayah 10–15 • Juz' 3",
    progress: 18,
  },
];

export const JUZ_LIST: JuzItem[] = [
  {
    number: 1,
    name: 'Alif-Lām-Mīm',
    arabic: 'الم',
    range: 'Al-Fātihah 1 – Al-Baqarah 141',
    page: 1,
    surahNumber: 1,
  },
  {
    number: 2,
    name: 'Sayaqūlu',
    arabic: 'سَيَقُولُ',
    range: 'Al-Baqarah 142 – 252',
    page: 22,
    surahNumber: 2,
  },
  {
    number: 3,
    name: 'Tilka r-Rusul',
    arabic: 'تِلْكَ الرُّسُلُ',
    range: 'Al-Baqarah 253 – Āli-‘Imrān 92',
    page: 42,
    surahNumber: 2,
  },
  {
    number: 4,
    name: 'Lan Tanālū',
    arabic: 'لَنْ تَنَالُوا',
    range: 'Āli-‘Imrān 93 – An-Nisā’ 23',
    page: 62,
    surahNumber: 3,
  },
  {
    number: 5,
    name: 'Wal-Muḥṣanāt',
    arabic: 'وَالْمُحْصَنَاتُ',
    range: 'An-Nisā’ 24 – 147',
    page: 82,
    surahNumber: 4,
  },
];

const JUZ_START_PAGES = [
  1, 22, 42, 62, 82, 102, 121, 142, 162, 182, 201, 222, 242, 262, 282, 302, 322,
  342, 362, 382, 402, 422, 442, 462, 482, 502, 522, 542, 562, 582,
];

export function getJuzForPage(page: number): number {
  let juz = 1;
  for (let i = 0; i < JUZ_START_PAGES.length; i += 1) {
    if (page >= JUZ_START_PAGES[i]) {
      juz = i + 1;
    } else {
      break;
    }
  }
  return juz;
}

export function normalizeSearchText(str: string): string {
  return str
    .toLowerCase()
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .replace(/['’‘ʿʾ\-\s]/g, '');
}
