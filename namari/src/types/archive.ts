export type PoemCategory =
  | 'الزوامل'
  | 'الشعر الشعبي'
  | 'الشعر الفصيح'
  | 'الشعر الديني'
  | 'الشعر الوطني'
  | 'الشعر الوجداني'
  | 'الشعر الاجتماعي'
  | 'القصائد الثورية والمناسبات'
  | 'القصائد المتفرقة'
  | 'الصوتيات والمرئيات';

export type VerificationStatus =
  | 'موثقة من مصدر أصلي'
  | 'منشورة في مصدر موثوق'
  | 'تحتاج إلى مقارنة نسخ'
  | 'نسبة غير مؤكدة'
  | 'عنوان أو مطلع يحتاج إلى تحقق';

export interface PoemRecord {
  id: string;
  title: string;
  alternativeTitles?: string[];
  openingVerse: string;
  verses: string[];
  fullTextAvailable: boolean;
  fullTextNote?: string;
  diwan: string;
  diwanPage: string;
  category: PoemCategory;
  secondaryCategories?: PoemCategory[];
  sourceName: string;
  sourceUrl: string;
  additionalSources?: {name: string; url: string}[];
  publishedDate: string;
  mediaUrl?: string;
  localAudioPath?: string;
  localVideoPath?: string;
  verificationStatus: VerificationStatus;
  variantNotes: string;
  isUserAdded?: boolean;
}

export interface DiwanRecord {
  id: string;
  title: string;
  subtitle: string;
  publisher: string;
  edition: string;
  pageCount: string;
  year: string;
  catalogSourceName: string;
  catalogSourceUrl: string;
  description: string;
  availabilityNote: string;
}

export interface MediaRecord {
  id: string;
  title: string;
  kind: 'audio' | 'video';
  performer: string;
  sourceName: string;
  originalUrl: string;
  localPath?: string;
  isOfflineReady: boolean;
  licenseNote: string;
  relatedPoemId?: string;
  durationLabel?: string;
  publishedDate: string;
}

export interface PhotoRecord {
  id: string;
  title: string;
  caption: string;
  localPath: string;
  sourceName: string;
  sourceUrl: string;
  verificationNote: string;
}

export interface StudyArticle {
  id: string;
  title: string;
  author: string;
  sourceName: string;
  sourceUrl: string;
  publishedDate: string;
  summary: string;
  keyExcerpts: string[];
}

export interface ResearchSourceLog {
  id: string;
  name: string;
  url: string;
  accessStatus: 'متاح ومقروء بالكامل' | 'مفهرس جزئياً عبر محركات البحث' | 'محجوب آلياً (403 / تحدي JS)' | 'تعذر الاتصال بالخادم';
  findings: string;
}

export type AppSection =
  | 'home'
  | 'biography'
  | 'library'
  | 'zamil'
  | 'diwans'
  | 'audio'
  | 'video'
  | 'photos'
  | 'studies'
  | 'favorites'
  | 'search';
