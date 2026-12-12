import {
  ArrowLeft,
  BookOpen,
  Download,
  ExternalLink,
  Heart,
  Library,
  Plus,
  Search,
  Volume2,
} from 'lucide-react';
import {useMemo, useState} from 'react';
import diwanCoverImg from './assets/images/diwan_manuscript_cover_1797114050759.jpg';
import saadaBackdropImg from './assets/images/saada_heritage_backdrop_1797114047730.jpg';
import {AddPoemModal} from './components/AddPoemModal';
import {ExportsAndDocsPanel} from './components/ExportsAndDocsPanel';
import {MediaSection} from './components/MediaSection';
import {MobileTabBar} from './components/MobileTabBar';
import {PoemCard} from './components/PoemCard';
import {PoemModalReader} from './components/PoemModalReader';
import {TopNav} from './components/TopNav';
import {
  BIOGRAPHY_DATA,
  DIWANS,
  MEDIA_ITEMS,
  PHOTO_ITEMS,
  POEMS,
  STUDY_ARTICLES,
} from './data/archiveData';
import {useLocalArchiveState} from './hooks/useLocalArchive';
import {useOnlineStatus, usePWAInstall} from './hooks/usePWAInstall';
import type {
  AppSection,
  PoemCategory,
  PoemRecord,
  VerificationStatus,
} from './types/archive';

const ALL_CATEGORIES: PoemCategory[] = [
  'الزوامل',
  'الشعر الشعبي',
  'الشعر الفصيح',
  'الشعر الديني',
  'الشعر الوطني',
  'الشعر الوجداني',
  'الشعر الاجتماعي',
  'القصائد الثورية والمناسبات',
  'القصائد المتفرقة',
  'الصوتيات والمرئيات',
];

const VERIFICATION_OPTIONS: VerificationStatus[] = [
  'موثقة من مصدر أصلي',
  'منشورة في مصدر موثوق',
  'تحتاج إلى مقارنة نسخ',
  'نسبة غير مؤكدة',
  'عنوان أو مطلع يحتاج إلى تحقق',
];

function normalizeArabic(input: string): string {
  return input
    .replace(/[\u064B-\u065F\u0670]/g, '')
    .replace(/[أإآ]/g, 'ا')
    .replace(/ى/g, 'ي')
    .replace(/ة/g, 'ه')
    .toLowerCase()
    .trim();
}

export default function App() {
  const [activeSection, setActiveSection] = useState<AppSection>('home');
  const [selectedCategory, setSelectedCategory] = useState<PoemCategory | 'الكل'>('الكل');
  const [selectedDiwan, setSelectedDiwan] = useState<string>('الكل');
  const [selectedVerification, setSelectedVerification] = useState<VerificationStatus | 'الكل'>(
    'الكل',
  );
  const [searchQuery, setSearchQuery] = useState('');
  const [activePoem, setActivePoem] = useState<PoemRecord | null>(null);
  const [isAddModalOpen, setIsAddModalOpen] = useState(false);
  const [isDocsOpen, setIsDocsOpen] = useState(false);
  const [portraitLoadError, setPortraitLoadError] = useState(false);

  const {
    favorites,
    toggleFavorite,
    lastReadId,
    setLastReadId,
    fontSize,
    setFontSize,
    theme,
    setTheme,
    userPoems,
    addUserPoem,
    removeUserPoem,
  } = useLocalArchiveState();

  const {isInstallable, isInstalled, isIOS, install} = usePWAInstall();
  const isOnline = useOnlineStatus();

  const allPoems = useMemo(() => [...userPoems, ...POEMS], [userPoems]);

  const lastReadPoem = useMemo(
    () => (lastReadId ? allPoems.find((p) => p.id === lastReadId) ?? null : null),
    [allPoems, lastReadId],
  );

  const handleOpenPoem = (poem: PoemRecord) => {
    setActivePoem(poem);
    setLastReadId(poem.id);
  };

  const navigateSection = (section: AppSection) => {
    setActiveSection(section);
    if (section === 'zamil') {
      setSelectedCategory('الزوامل');
    } else if (section === 'library') {
      setSelectedCategory('الكل');
    }
    window.scrollTo({top: 0, behavior: 'smooth'});
  };

  const filteredPoems = useMemo(() => {
    const q = normalizeArabic(searchQuery);
    return allPoems.filter((poem) => {
      const effectiveCategory =
        activeSection === 'zamil' ? 'الزوامل' : selectedCategory;

      if (effectiveCategory !== 'الكل') {
        const matchesPrimary = poem.category === effectiveCategory;
        const matchesSecondary = poem.secondaryCategories?.includes(effectiveCategory) ?? false;
        if (!matchesPrimary && !matchesSecondary) return false;
      }

      if (selectedDiwan !== 'الكل' && poem.diwan !== selectedDiwan) {
        return false;
      }

      if (
        selectedVerification !== 'الكل' &&
        poem.verificationStatus !== selectedVerification
      ) {
        return false;
      }

      if (activeSection === 'favorites' && !favorites.includes(poem.id)) {
        return false;
      }

      if (!q) return true;

      const haystack = normalizeArabic(
        [
          poem.title,
          ...(poem.alternativeTitles ?? []),
          poem.openingVerse,
          poem.verses.join(' '),
          poem.diwan,
          poem.category,
          poem.sourceName,
        ].join(' '),
      );
      return haystack.includes(q);
    });
  }, [
    allPoems,
    activeSection,
    selectedCategory,
    selectedDiwan,
    selectedVerification,
    favorites,
    searchQuery,
  ]);

  const globalSearchMatches = useMemo(() => {
    const q = normalizeArabic(searchQuery);
    if (!q) {
      return {
        poems: allPoems.slice(0, 8),
        studies: STUDY_ARTICLES,
        media: MEDIA_ITEMS,
      };
    }
    return {
      poems: allPoems.filter((p) =>
        normalizeArabic(
          [
            p.title,
            ...(p.alternativeTitles ?? []),
            p.openingVerse,
            p.verses.join(' '),
            p.diwan,
          ].join(' '),
        ).includes(q),
      ),
      studies: STUDY_ARTICLES.filter((s) =>
        normalizeArabic([s.title, s.author, s.summary, s.keyExcerpts.join(' ')].join(' ')).includes(q),
      ),
      media: MEDIA_ITEMS.filter((m) =>
        normalizeArabic([m.title, m.performer, m.sourceName].join(' ')).includes(q),
      ),
    };
  }, [allPoems, searchQuery]);

  const offlineMediaCount = MEDIA_ITEMS.filter((m) => m.isOfflineReady).length;

  return (
    <div className="min-h-dvh bg-[var(--bg-canvas)] pb-20 text-[var(--text-primary)] lg:pb-12">
      <TopNav
        activeSection={activeSection}
        onSelectSection={navigateSection}
        favoritesCount={favorites.length}
        theme={theme}
        onToggleTheme={() => setTheme(theme === 'obsidian' ? 'parchment' : 'obsidian')}
        isOnline={isOnline}
        isInstallable={isInstallable}
        isInstalled={isInstalled}
        isIOS={isIOS}
        onInstallApp={install}
        onOpenDocsDrawer={() => setIsDocsOpen(true)}
      />

      <main>
        {/* ================= HOME SECTION ================= */}
        {activeSection === 'home' && (
          <>
            {/* Editorial Heritage Hero */}
            <section className="relative overflow-hidden border-b border-[var(--border-hairline)]">
              <div className="absolute inset-0">
                <img
                  src={saadaBackdropImg}
                  alt="جبال ومباني صعدة الحجرية التراثية"
                  className="h-full w-full object-cover opacity-25"
                />
                <div className="absolute inset-0 bg-gradient-to-t from-[var(--bg-canvas)] via-[var(--bg-canvas)]/82 to-[var(--bg-canvas)]/65" />
              </div>

              <div className="relative mx-auto grid max-w-7xl items-center gap-8 px-4 py-10 sm:px-6 sm:py-14 lg:grid-cols-12 lg:gap-12 lg:px-8">
                <div className="lg:col-span-7">
                  <p className="text-xs font-medium tracking-wide text-[var(--accent-gold)]">
                    مكتبة رقمية وأرشيف توثيقي محقق · إعداد وتطوير: صادق الظاهري
                  </p>
                  <h1 className="mt-3 font-display text-4xl font-bold leading-tight text-[var(--text-primary)] sm:text-5xl lg:text-[54px]">
                    الشاعر عبدالمحسن النمري
                  </h1>
                  <p className="mt-4 max-w-2xl text-base leading-relaxed text-[var(--text-secondary)]">
                    الأرشيف الشامل لأعمال الشاعر اليمني عبدالمحسن حسين النمري (1973–2007م)، جامعاً بين القصيدة الشعبية والزامل اليمني الأصيل والشعر الفصيح مع توثيق المصادر ومقارنة الروايات وتشغيل الوسائط المحلية دون إنترنت.
                  </p>

                  {/* Quick Hero Search */}
                  <form
                    onSubmit={(e) => {
                      e.preventDefault();
                      setActiveSection('search');
                    }}
                    className="mt-6 flex max-w-xl flex-col gap-2 sm:flex-row"
                  >
                    <div className="relative flex-1">
                      <Search className="pointer-events-none absolute right-3.5 top-1/2 h-4 w-4 -translate-y-1/2 text-[var(--text-muted)]" />
                      <input
                        type="search"
                        value={searchQuery}
                        onChange={(e) => setSearchQuery(e.target.value)}
                        placeholder="ابحث باسم القصيدة، المطلع، أو بيت شعري..."
                        className="min-h-[46px] w-full border border-[var(--border-strong)] bg-[var(--bg-surface)]/95 pr-10 pl-3 text-sm text-[var(--text-primary)] placeholder:text-[var(--text-muted)]"
                      />
                    </div>
                    <button
                      type="submit"
                      className="min-h-[46px] bg-[var(--accent-gold)] px-6 text-xs font-semibold text-[var(--accent-gold-ink)] transition-opacity hover:opacity-90 whitespace-nowrap shrink-0"
                    >
                      بحث في الأرشيف
                    </button>
                  </form>

                  <div className="mt-5 flex flex-wrap items-center gap-3">
                    <button
                      type="button"
                      onClick={() => navigateSection('library')}
                      className="inline-flex min-h-[42px] items-center gap-2 border border-[var(--border-strong)] bg-[var(--bg-surface)] px-4 text-xs font-medium text-[var(--text-primary)] hover:border-[var(--accent-gold)] hover:text-[var(--accent-gold)]"
                    >
                      <BookOpen className="h-4 w-4 text-[var(--accent-gold)]" />
                      <span>تصفح المكتبة الشعرية</span>
                    </button>

                    <button
                      type="button"
                      onClick={() => setIsAddModalOpen(true)}
                      className="inline-flex min-h-[42px] items-center gap-2 border border-[var(--border-hairline)] bg-[var(--bg-surface)]/80 px-4 text-xs text-[var(--text-secondary)] hover:border-[var(--border-strong)] hover:text-[var(--text-primary)]"
                    >
                      <Plus className="h-4 w-4 text-[var(--accent-gold)]" />
                      <span>إضافة قصيدة أو رواية</span>
                    </button>

                    <button
                      type="button"
                      onClick={() => setIsDocsOpen(true)}
                      className="inline-flex min-h-[42px] items-center gap-2 border border-[var(--border-hairline)] bg-[var(--bg-surface)]/80 px-4 text-xs text-[var(--text-secondary)] hover:border-[var(--border-strong)] hover:text-[var(--accent-gold)]"
                    >
                      <Download className="h-4 w-4 text-[var(--accent-gold)]" />
                      <span>Word · Excel · JSON</span>
                    </button>
                  </div>
                </div>

                {/* Verified Portrait Frame */}
                <div className="lg:col-span-5">
                  <div className="mx-auto max-w-sm border border-[var(--border-strong)] bg-[var(--bg-surface)] p-3">
                    {!portraitLoadError ? (
                      <img
                        src={PHOTO_ITEMS[0].localPath}
                        alt={PHOTO_ITEMS[0].title}
                        referrerPolicy="no-referrer"
                        onError={() => setPortraitLoadError(true)}
                        className="aspect-[4/3] w-full object-cover object-top"
                      />
                    ) : (
                      <div className="flex aspect-[4/3] w-full items-center justify-center bg-[var(--bg-canvas)] text-sm text-[var(--text-muted)]">
                        صورة الشاعر عبدالمحسن النمري
                      </div>
                    )}
                    <div className="mt-3 flex items-center justify-between gap-2 border-t border-[var(--border-hairline)] pt-2.5 text-[11px] text-[var(--text-muted)]">
                      <span>صورة أرشيفية حقيقية للشاعر</span>
                      <button
                        type="button"
                        onClick={() => navigateSection('photos')}
                        className="text-[var(--accent-gold)] hover:underline whitespace-nowrap shrink-0"
                      >
                        توثيق الصورة
                      </button>
                    </div>
                  </div>
                </div>
              </div>
            </section>

            {/* Archive Metrics Strip (Clean Editorial Stats) */}
            <section className="border-b border-[var(--border-hairline)] bg-[var(--bg-surface)]">
              <div className="mx-auto grid max-w-7xl grid-cols-2 divide-x divide-x-reverse divide-[var(--border-hairline)] sm:grid-cols-4">
                <div className="px-4 py-5 text-center sm:text-right sm:px-6">
                  <div className="font-poem text-3xl font-bold tabular-nums text-[var(--accent-gold)]">
                    {allPoems.length}
                  </div>
                  <div className="mt-1 text-xs text-[var(--text-secondary)]">
                    قصيدة وزامل ومقتطف موثق
                  </div>
                </div>

                <div className="px-4 py-5 text-center sm:text-right sm:px-6">
                  <div className="font-poem text-3xl font-bold tabular-nums text-[var(--accent-gold)]">
                    {DIWANS.length}
                  </div>
                  <div className="mt-1 text-xs text-[var(--text-secondary)]">
                    دواوين ومجموعات مفهرسة
                  </div>
                </div>

                <div className="px-4 py-5 text-center sm:text-right sm:px-6">
                  <div className="font-poem text-3xl font-bold tabular-nums text-[var(--accent-gold)]">
                    {offlineMediaCount}
                  </div>
                  <div className="mt-1 text-xs text-[var(--text-secondary)]">
                    تسجيل صوتي ومرئي دون إنترنت
                  </div>
                </div>

                <div className="px-4 py-5 text-center sm:text-right sm:px-6">
                  <div className="font-poem text-3xl font-bold tabular-nums text-[var(--accent-gold)]">
                    {STUDY_ARTICLES.length}
                  </div>
                  <div className="mt-1 text-xs text-[var(--text-secondary)]">
                    مقالات ودراسات نقدية وسيرية
                  </div>
                </div>
              </div>
            </section>

            {/* Last Read Quick Resume Card */}
            {lastReadPoem && (
              <section className="mx-auto max-w-7xl px-4 pt-8 sm:px-6 lg:px-8">
                <div className="flex flex-wrap items-center justify-between gap-4 border border-[var(--border-strong)] bg-[var(--bg-surface)] px-5 py-4">
                  <div>
                    <p className="text-xs font-medium text-[var(--accent-gold)]">
                      متابعة آخر قصيدة قرأتها
                    </p>
                    <h2 className="mt-0.5 font-poem text-2xl font-bold text-[var(--text-primary)]">
                      {lastReadPoem.title}
                    </h2>
                    <p className="mt-0.5 font-poem text-sm text-[var(--text-secondary)]">
                      «{lastReadPoem.openingVerse}»
                    </p>
                  </div>
                  <button
                    type="button"
                    onClick={() => handleOpenPoem(lastReadPoem)}
                    className="inline-flex min-h-[40px] items-center gap-2 bg-[var(--accent-gold)] px-5 text-xs font-semibold text-[var(--accent-gold-ink)] whitespace-nowrap shrink-0"
                  >
                    <span>فتح القارئ</span>
                    <ArrowLeft className="h-3.5 w-3.5" />
                  </button>
                </div>
              </section>
            )}

            {/* Ten Poem Categories Index */}
            <section className="mx-auto max-w-7xl px-4 py-10 sm:px-6 lg:px-8">
              <div className="flex flex-wrap items-end justify-between gap-4">
                <div>
                  <p className="text-xs font-medium text-[var(--accent-gold)]">تصنيف الأرشيف</p>
                  <h2 className="mt-1 font-poem text-3xl font-bold text-[var(--text-primary)]">
                    أقسام الشعر العشرة
                  </h2>
                </div>
                <button
                  type="button"
                  onClick={() => navigateSection('library')}
                  className="text-xs font-medium text-[var(--accent-gold)] hover:underline"
                >
                  عرض جميع النصوص ←
                </button>
              </div>

              <div className="mt-5 grid gap-3 sm:grid-cols-2 lg:grid-cols-5">
                {ALL_CATEGORIES.map((category) => {
                  const count = allPoems.filter(
                    (p) =>
                      p.category === category ||
                      (p.secondaryCategories?.includes(category) ?? false),
                  ).length;
                  return (
                    <button
                      key={category}
                      type="button"
                      onClick={() => {
                        setSelectedCategory(category);
                        setActiveSection('library');
                        window.scrollTo({top: 0, behavior: 'smooth'});
                      }}
                      className="flex min-h-[68px] flex-col justify-between border border-[var(--border-hairline)] bg-[var(--bg-surface)] p-4 text-right transition-colors hover:border-[var(--accent-gold)]"
                    >
                      <span className="font-poem text-lg font-bold text-[var(--text-primary)]">
                        {category}
                      </span>
                      <span className="mt-1 text-xs tabular-nums text-[var(--text-muted)]">
                        {count} {count === 1 ? 'مادة موثقة' : 'مواد موثقة'}
                      </span>
                    </button>
                  );
                })}
              </div>
            </section>

            {/* Featured Verified Works */}
            <section className="mx-auto max-w-7xl px-4 pb-12 sm:px-6 lg:px-8">
              <div className="flex flex-wrap items-end justify-between gap-4 border-t border-[var(--border-hairline)] pt-8">
                <div>
                  <p className="text-xs font-medium text-[var(--accent-gold)]">
                    مختارات ديوان جهاد القوافي وبداية الأحداث
                  </p>
                  <h2 className="mt-1 font-poem text-3xl font-bold text-[var(--text-primary)]">
                    أبرز الروائع الموثقة
                  </h2>
                </div>
                <button
                  type="button"
                  onClick={() => navigateSection('audio')}
                  className="inline-flex items-center gap-1.5 text-xs font-medium text-[var(--accent-gold)] hover:underline"
                >
                  <Volume2 className="h-3.5 w-3.5" />
                  <span>الانتقال إلى الصوتيات والمرئيات</span>
                </button>
              </div>

              <div className="mt-6 grid gap-5 md:grid-cols-2 lg:grid-cols-3">
                {allPoems.slice(0, 6).map((poem) => (
                  <PoemCard
                    key={poem.id}
                    poem={poem}
                    isFavorite={favorites.includes(poem.id)}
                    isLastRead={lastReadId === poem.id}
                    onToggleFavorite={toggleFavorite}
                    onOpenPoem={handleOpenPoem}
                  />
                ))}
              </div>
            </section>
          </>
        )}

        {/* ================= BIOGRAPHY SECTION ================= */}
        {activeSection === 'biography' && (
          <section className="mx-auto max-w-5xl px-4 py-8 sm:px-6 lg:px-8">
            <div className="border-b border-[var(--border-hairline)] pb-6">
              <p className="text-xs font-medium text-[var(--accent-gold)]">السيرة والتوثيق التاريخي</p>
              <h1 className="mt-1 font-poem text-3xl font-bold text-[var(--text-primary)] sm:text-4xl">
                {BIOGRAPHY_DATA.fullName}
              </h1>
              <p className="mt-2 text-sm text-[var(--text-secondary)]">
                {BIOGRAPHY_DATA.knownAs.join(' · ')}
              </p>
            </div>

            <div className="mt-8 grid gap-8 md:grid-cols-12">
              <div className="md:col-span-4">
                <div className="border border-[var(--border-strong)] bg-[var(--bg-surface)] p-3">
                  <img
                    src={PHOTO_ITEMS[0].localPath}
                    alt={PHOTO_ITEMS[0].title}
                    referrerPolicy="no-referrer"
                    className="aspect-[4/3] w-full object-cover object-top"
                  />
                  <div className="mt-3 space-y-2 border-t border-[var(--border-hairline)] pt-3 text-xs text-[var(--text-secondary)]">
                    <div>
                      <span className="text-[var(--text-muted)]">الميلاد: </span>
                      <span>{BIOGRAPHY_DATA.birthYear}</span>
                    </div>
                    <div>
                      <span className="text-[var(--text-muted)]">الموطن: </span>
                      <span>{BIOGRAPHY_DATA.birthPlace}</span>
                    </div>
                    <div>
                      <span className="text-[var(--text-muted)]">الاستشهاد: </span>
                      <span>{BIOGRAPHY_DATA.martyrdomYear}</span>
                    </div>
                  </div>
                </div>
              </div>

              <div className="space-y-6 md:col-span-8">
                <div className="border border-[var(--border-hairline)] bg-[var(--bg-surface)] p-5">
                  <h2 className="font-poem text-2xl font-bold text-[var(--accent-gold)]">
                    التجربة الشعرية والسياق
                  </h2>
                  <p className="mt-3 text-sm leading-loose text-[var(--text-secondary)]">
                    {BIOGRAPHY_DATA.summary}
                  </p>
                  <p className="mt-3 border-t border-[var(--border-hairline)] pt-3 text-sm leading-loose text-[var(--text-secondary)]">
                    <strong className="text-[var(--text-primary)]">الإرث الأسري والأدبي: </strong>
                    {BIOGRAPHY_DATA.familyLegacy}
                  </p>
                </div>

                <div>
                  <h2 className="font-poem text-2xl font-bold text-[var(--text-primary)]">
                    المحطات الزمنية الموثقة
                  </h2>
                  <div className="mt-4 divide-y divide-[var(--border-hairline)] border border-[var(--border-hairline)] bg-[var(--bg-surface)]">
                    {BIOGRAPHY_DATA.milestones.map((m, idx) => (
                      <div key={idx} className="p-4 sm:p-5">
                        <div className="text-xs font-semibold tabular-nums text-[var(--accent-gold)]">
                          {m.period}
                        </div>
                        <h3 className="mt-1 font-poem text-xl font-bold text-[var(--text-primary)]">
                          {m.title}
                        </h3>
                        <p className="mt-1.5 text-sm leading-relaxed text-[var(--text-secondary)]">
                          {m.detail}
                        </p>
                      </div>
                    ))}
                  </div>
                </div>
              </div>
            </div>
          </section>
        )}

        {/* ================= LIBRARY / ZAMIL / FAVORITES SECTIONS ================= */}
        {(activeSection === 'library' ||
          activeSection === 'zamil' ||
          activeSection === 'favorites') && (
          <section className="mx-auto max-w-7xl px-4 py-8 sm:px-6 lg:px-8">
            <div className="flex flex-wrap items-end justify-between gap-4 border-b border-[var(--border-hairline)] pb-6">
              <div>
                <p className="text-xs font-medium text-[var(--accent-gold)]">
                  {activeSection === 'zamil'
                    ? 'التراث الشعبي الحماسي'
                    : activeSection === 'favorites'
                      ? 'المحفوظات الشخصية'
                      : 'الفهرس الشعري الشامل'}
                </p>
                <h1 className="mt-1 font-poem text-3xl font-bold text-[var(--text-primary)] sm:text-4xl">
                  {activeSection === 'zamil'
                    ? 'قسم الزوامل'
                    : activeSection === 'favorites'
                      ? 'القصائد والزوامل المفضلة'
                      : 'المكتبة الشعرية'}
                </h1>
              </div>

              <button
                type="button"
                onClick={() => setIsAddModalOpen(true)}
                className="inline-flex min-h-[40px] items-center gap-1.5 bg-[var(--accent-gold)] px-4 text-xs font-semibold text-[var(--accent-gold-ink)] whitespace-nowrap shrink-0"
              >
                <Plus className="h-4 w-4" />
                <span>إضافة عمل جديد</span>
              </button>
            </div>

            {/* Filter & Search Bar */}
            <div className="mt-6 space-y-4">
              <div className="grid gap-3 md:grid-cols-12">
                <div className="relative md:col-span-5">
                  <Search className="pointer-events-none absolute right-3 top-1/2 h-4 w-4 -translate-y-1/2 text-[var(--text-muted)]" />
                  <input
                    type="search"
                    value={searchQuery}
                    onChange={(e) => setSearchQuery(e.target.value)}
                    placeholder="ابحث في العنوان أو المطلع أو الأبيات..."
                    className="min-h-[42px] w-full border border-[var(--border-hairline)] bg-[var(--bg-surface)] pr-9 pl-3 text-sm text-[var(--text-primary)]"
                  />
                </div>

                <div className="md:col-span-4">
                  <select
                    aria-label="تصفية حسب الديوان"
                    value={selectedDiwan}
                    onChange={(e) => setSelectedDiwan(e.target.value)}
                    className="min-h-[42px] w-full border border-[var(--border-hairline)] bg-[var(--bg-surface)] px-3 text-sm text-[var(--text-primary)]"
                  >
                    <option value="الكل">جميع الدواوين والمجموعات</option>
                    {DIWANS.map((d) => (
                      <option key={d.id} value={d.title}>
                        {d.title}
                      </option>
                    ))}
                    <option value="قصائد منشورة ومتفرقة">قصائد منشورة ومتفرقة</option>
                  </select>
                </div>

                <div className="md:col-span-3">
                  <select
                    aria-label="تصفية حسب حالة التحقق"
                    value={selectedVerification}
                    onChange={(e) =>
                      setSelectedVerification(e.target.value as VerificationStatus | 'الكل')
                    }
                    className="min-h-[42px] w-full border border-[var(--border-hairline)] bg-[var(--bg-surface)] px-3 text-sm text-[var(--text-primary)]"
                  >
                    <option value="الكل">جميع حالات التوثيق</option>
                    {VERIFICATION_OPTIONS.map((v) => (
                      <option key={v} value={v}>
                        {v}
                      </option>
                    ))}
                  </select>
                </div>
              </div>

              {activeSection !== 'zamil' && (
                <div className="flex flex-wrap gap-2">
                  <button
                    type="button"
                    onClick={() => setSelectedCategory('الكل')}
                    className={`min-h-[36px] border px-3 text-xs transition-colors ${
                      selectedCategory === 'الكل'
                        ? 'border-[var(--accent-gold)] bg-[var(--bg-subtle)] font-semibold text-[var(--accent-gold)]'
                        : 'border-[var(--border-hairline)] text-[var(--text-secondary)] hover:text-[var(--text-primary)]'
                    }`}
                  >
                    الكل ({allPoems.length})
                  </button>
                  {ALL_CATEGORIES.map((cat) => (
                    <button
                      key={cat}
                      type="button"
                      onClick={() => setSelectedCategory(cat)}
                      className={`min-h-[36px] border px-3 text-xs transition-colors ${
                        selectedCategory === cat
                          ? 'border-[var(--accent-gold)] bg-[var(--bg-subtle)] font-semibold text-[var(--accent-gold)]'
                          : 'border-[var(--border-hairline)] text-[var(--text-secondary)] hover:text-[var(--text-primary)]'
                      }`}
                    >
                      {cat}
                    </button>
                  ))}
                </div>
              )}
            </div>

            {/* Results */}
            <div className="mt-6">
              <p className="mb-4 text-xs text-[var(--text-muted)]">
                النتائج المعروضة: <span className="tabular-nums text-[var(--accent-gold)]">{filteredPoems.length}</span>
              </p>

              {filteredPoems.length > 0 ? (
                <div className="grid gap-5 md:grid-cols-2 lg:grid-cols-3">
                  {filteredPoems.map((poem) => (
                    <PoemCard
                      key={poem.id}
                      poem={poem}
                      isFavorite={favorites.includes(poem.id)}
                      isLastRead={lastReadId === poem.id}
                      onToggleFavorite={toggleFavorite}
                      onOpenPoem={handleOpenPoem}
                    />
                  ))}
                </div>
              ) : (
                <div className="border border-[var(--border-hairline)] bg-[var(--bg-surface)] p-10 text-center">
                  <Heart className="mx-auto h-7 w-7 text-[var(--text-muted)]" />
                  <p className="mt-3 font-poem text-xl text-[var(--text-primary)]">
                    {activeSection === 'favorites'
                      ? 'لا توجد أعمال محفوظة في المفضلة بعد'
                      : 'لم نعثر على قصائد تطابق خيارات التصفية الحالية'}
                  </p>
                  <button
                    type="button"
                    onClick={() => {
                      setSearchQuery('');
                      setSelectedCategory('الكل');
                      setSelectedDiwan('الكل');
                      setSelectedVerification('الكل');
                      if (activeSection === 'favorites') navigateSection('library');
                    }}
                    className="mt-4 border border-[var(--border-strong)] px-4 py-2 text-xs text-[var(--accent-gold)]"
                  >
                    {activeSection === 'favorites' ? 'استعراض المكتبة' : 'إعادة ضبط المرشحات'}
                  </button>
                </div>
              )}
            </div>
          </section>
        )}

        {/* ================= DIWANS SECTION ================= */}
        {activeSection === 'diwans' && (
          <section className="mx-auto max-w-7xl px-4 py-8 sm:px-6 lg:px-8">
            <div className="grid gap-8 border-b border-[var(--border-hairline)] pb-8 lg:grid-cols-12 lg:items-center">
              <div className="lg:col-span-8">
                <p className="text-xs font-medium text-[var(--accent-gold)]">
                  الفهرسة الببليوغرافية والطبعات
                </p>
                <h1 className="mt-1 font-poem text-3xl font-bold text-[var(--text-primary)] sm:text-4xl">
                  الدواوين والمجموعات الشعرية
                </h1>
                <p className="mt-3 max-w-2xl text-sm leading-relaxed text-[var(--text-secondary)]">
                  توثيق البيانات الطباعية والمكتبية لدواوين الشاعر مع الالتزام بحدود النشر الرقمي وإتاحة النصوص المعتمدة دون افتراض أرقام صفحات غير متحققة.
                </p>
              </div>
              <div className="lg:col-span-4">
                <div className="overflow-hidden border border-[var(--border-strong)] bg-[var(--bg-surface)] p-2">
                  <img
                    src={diwanCoverImg}
                    alt="غلاف رمزي لمخطوطات الدواوين الشعرية"
                    className="aspect-[3/2] w-full object-cover"
                  />
                </div>
              </div>
            </div>

            <div className="mt-8 grid gap-6 lg:grid-cols-3">
              {DIWANS.map((diwan) => {
                const count = allPoems.filter((p) => p.diwan === diwan.title).length;
                return (
                  <article
                    key={diwan.id}
                    className="flex flex-col justify-between border border-[var(--border-hairline)] bg-[var(--bg-surface)] p-6"
                  >
                    <div>
                      <div className="flex items-center justify-between gap-2 text-xs text-[var(--accent-gold)]">
                        <span>{diwan.edition}</span>
                        <span className="tabular-nums">{diwan.pageCount}</span>
                      </div>
                      <h2 className="mt-2 font-poem text-2xl font-bold text-[var(--text-primary)]">
                        {diwan.title}
                      </h2>
                      <p className="mt-1 text-xs text-[var(--text-muted)]">{diwan.subtitle}</p>
                      <p className="mt-3 text-sm leading-relaxed text-[var(--text-secondary)]">
                        {diwan.description}
                      </p>

                      <div className="mt-4 space-y-1.5 border-t border-[var(--border-hairline)] pt-3 text-xs text-[var(--text-muted)]">
                        <div>
                          <strong className="text-[var(--text-secondary)]">الناشر: </strong>
                          {diwan.publisher}
                        </div>
                        <div>
                          <strong className="text-[var(--text-secondary)]">التاريخ: </strong>
                          {diwan.year}
                        </div>
                        <div>
                          <strong className="text-[var(--text-secondary)]">الحالة والحقوق: </strong>
                          {diwan.availabilityNote}
                        </div>
                      </div>
                    </div>

                    <div className="mt-5 flex flex-wrap items-center justify-between gap-3 border-t border-[var(--border-hairline)] pt-4 text-xs">
                      <button
                        type="button"
                        onClick={() => {
                          setSelectedDiwan(diwan.title);
                          setSelectedCategory('الكل');
                          setActiveSection('library');
                        }}
                        className="inline-flex items-center gap-1.5 font-semibold text-[var(--accent-gold)] hover:underline"
                      >
                        <Library className="h-3.5 w-3.5" />
                        <span>قصائد الديوان ({count})</span>
                      </button>

                      <a
                        href={diwan.catalogSourceUrl}
                        target="_blank"
                        rel="noopener noreferrer"
                        className="inline-flex items-center gap-1 text-[var(--text-muted)] hover:text-[var(--accent-gold)]"
                      >
                        <span>الفهرس المرجعي</span>
                        <ExternalLink className="h-3 w-3" />
                      </a>
                    </div>
                  </article>
                );
              })}
            </div>
          </section>
        )}

        {/* ================= AUDIO / VIDEO / PHOTOS SECTIONS ================= */}
        {(activeSection === 'audio' ||
          activeSection === 'video' ||
          activeSection === 'photos') && (
          <MediaSection
            activeSubSection={activeSection}
            onChangeSubSection={navigateSection}
            poems={allPoems}
            onOpenPoem={handleOpenPoem}
          />
        )}

        {/* ================= STUDIES & ARTICLES SECTION ================= */}
        {activeSection === 'studies' && (
          <section className="mx-auto max-w-6xl px-4 py-8 sm:px-6 lg:px-8">
            <div className="flex flex-wrap items-end justify-between gap-4 border-b border-[var(--border-hairline)] pb-6">
              <div>
                <p className="text-xs font-medium text-[var(--accent-gold)]">النقد والقراءات الأدبية</p>
                <h1 className="mt-1 font-poem text-3xl font-bold text-[var(--text-primary)] sm:text-4xl">
                  المقالات والدراسات حول تجربته
                </h1>
              </div>

              <button
                type="button"
                onClick={() => setIsDocsOpen(true)}
                className="inline-flex min-h-[40px] items-center gap-2 border border-[var(--border-strong)] px-4 text-xs font-medium text-[var(--accent-gold)] hover:bg-[var(--bg-subtle)]"
              >
                <Download className="h-3.5 w-3.5" />
                <span>التقرير البحثي وسجل المصادر</span>
              </button>
            </div>

            <div className="mt-8 space-y-5">
              {STUDY_ARTICLES.map((article) => (
                <article
                  key={article.id}
                  className="border border-[var(--border-hairline)] bg-[var(--bg-surface)] p-5 sm:p-6"
                >
                  <div className="flex flex-wrap items-center gap-x-2 gap-y-1 text-xs text-[var(--text-muted)]">
                    <span className="font-semibold text-[var(--accent-gold)]">
                      {article.sourceName}
                    </span>
                    <span>·</span>
                    <span>بقلم: {article.author}</span>
                    <span>·</span>
                    <span className="tabular-nums">{article.publishedDate}</span>
                  </div>

                  <h2 className="mt-2 font-poem text-2xl font-bold text-[var(--text-primary)]">
                    {article.title}
                  </h2>

                  <p className="mt-3 text-sm leading-relaxed text-[var(--text-secondary)]">
                    {article.summary}
                  </p>

                  {article.keyExcerpts.length > 0 && (
                    <div className="mt-4 space-y-2 border-t border-[var(--border-hairline)] pt-4">
                      {article.keyExcerpts.map((ex, i) => (
                        <p key={i} className="font-poem text-base leading-relaxed text-[var(--text-primary)]">
                          {ex}
                        </p>
                      ))}
                    </div>
                  )}

                  <div className="mt-4 border-t border-[var(--border-hairline)] pt-3 text-xs">
                    <a
                      href={article.sourceUrl}
                      target="_blank"
                      rel="noopener noreferrer"
                      className="inline-flex items-center gap-1.5 font-medium text-[var(--accent-gold)] hover:underline"
                    >
                      <span>قراءة المادة في مصدرها الأصلي</span>
                      <ExternalLink className="h-3.5 w-3.5" />
                    </a>
                  </div>
                </article>
              ))}
            </div>
          </section>
        )}

        {/* ================= GLOBAL SEARCH SECTION ================= */}
        {activeSection === 'search' && (
          <section className="mx-auto max-w-7xl px-4 py-8 sm:px-6 lg:px-8">
            <div className="border-b border-[var(--border-hairline)] pb-6">
              <p className="text-xs font-medium text-[var(--accent-gold)]">محرك البحث الفوري دون إنترنت</p>
              <h1 className="mt-1 font-poem text-3xl font-bold text-[var(--text-primary)] sm:text-4xl">
                البحث الشامل في الأرشيف
              </h1>

              <div className="relative mt-4 max-w-2xl">
                <Search className="pointer-events-none absolute right-3.5 top-1/2 h-4 w-4 -translate-y-1/2 text-[var(--text-muted)]" />
                <input
                  type="search"
                  autoFocus
                  value={searchQuery}
                  onChange={(e) => setSearchQuery(e.target.value)}
                  placeholder="ابحث في القصائد، الزوامل، المطالع، الدواوين، الدراسات، والوسائط..."
                  className="min-h-[48px] w-full border border-[var(--border-strong)] bg-[var(--bg-surface)] pr-10 pl-4 text-sm text-[var(--text-primary)]"
                />
              </div>
            </div>

            <div className="mt-8 space-y-10">
              <div>
                <h2 className="font-poem text-2xl font-bold text-[var(--text-primary)]">
                  القصائد والزوامل ({globalSearchMatches.poems.length})
                </h2>
                <div className="mt-4 grid gap-5 md:grid-cols-2 lg:grid-cols-3">
                  {globalSearchMatches.poems.map((poem) => (
                    <PoemCard
                      key={poem.id}
                      poem={poem}
                      isFavorite={favorites.includes(poem.id)}
                      isLastRead={lastReadId === poem.id}
                      onToggleFavorite={toggleFavorite}
                      onOpenPoem={handleOpenPoem}
                    />
                  ))}
                </div>
              </div>

              <div>
                <h2 className="font-poem text-2xl font-bold text-[var(--text-primary)]">
                  الصوتيات والمرئيات ({globalSearchMatches.media.length})
                </h2>
                <div className="mt-4 grid gap-4 md:grid-cols-2">
                  {globalSearchMatches.media.map((m) => (
                    <div
                      key={m.id}
                      className="flex items-center justify-between gap-4 border border-[var(--border-hairline)] bg-[var(--bg-surface)] p-4"
                    >
                      <div>
                        <p className="text-xs text-[var(--accent-gold)]">
                          {m.kind === 'audio' ? 'تسجيل صوتي' : 'مقطع مرئي'} ·{' '}
                          {m.isOfflineReady ? 'محلي دون إنترنت' : 'رابط خارجي'}
                        </p>
                        <h3 className="mt-1 font-poem text-xl font-bold text-[var(--text-primary)]">
                          {m.title}
                        </h3>
                        <p className="text-xs text-[var(--text-muted)]">{m.performer}</p>
                      </div>
                      <button
                        type="button"
                        onClick={() => navigateSection(m.kind === 'audio' ? 'audio' : 'video')}
                        className="border border-[var(--border-strong)] px-3 py-2 text-xs text-[var(--accent-gold)] whitespace-nowrap shrink-0"
                      >
                        تشغيل
                      </button>
                    </div>
                  ))}
                </div>
              </div>

              <div>
                <h2 className="font-poem text-2xl font-bold text-[var(--text-primary)]">
                  المقالات والدراسات ({globalSearchMatches.studies.length})
                </h2>
                <div className="mt-4 grid gap-4 md:grid-cols-2">
                  {globalSearchMatches.studies.map((st) => (
                    <div
                      key={st.id}
                      className="border border-[var(--border-hairline)] bg-[var(--bg-surface)] p-4"
                    >
                      <p className="text-xs text-[var(--accent-gold)]">
                        {st.sourceName} · {st.author}
                      </p>
                      <h3 className="mt-1 font-poem text-xl font-bold text-[var(--text-primary)]">
                        {st.title}
                      </h3>
                      <p className="mt-1.5 text-xs leading-relaxed text-[var(--text-secondary)]">
                        {st.summary}
                      </p>
                    </div>
                  ))}
                </div>
              </div>
            </div>
          </section>
        )}
      </main>

      {/* Clean Minimal Footer */}
      <footer className="mt-12 border-t border-[var(--border-hairline)] bg-[var(--bg-surface)] px-4 py-8 text-xs text-[var(--text-muted)] sm:px-6 lg:px-8">
        <div className="mx-auto flex max-w-7xl flex-col justify-between gap-4 sm:flex-row sm:items-center">
          <div>
            <p className="font-poem text-base font-bold text-[var(--text-primary)]">
              أرشيف الشاعر عبدالمحسن حسين النمري
            </p>
            <p className="mt-1">
              إعداد وتطوير: <strong className="text-[var(--accent-gold)]">صادق الظاهري</strong> · مكتبة رقمية موثقة المصادر تدعم التثبيت والعمل دون إنترنت.
            </p>
          </div>
          <div className="flex flex-wrap items-center gap-4">
            <button
              type="button"
              onClick={() => setIsDocsOpen(true)}
              className="text-[var(--accent-gold)] hover:underline"
            >
              تصدير Word / Excel / JSON
            </button>
            <button
              type="button"
              onClick={() => navigateSection('studies')}
              className="hover:text-[var(--text-primary)]"
            >
              الدراسات والمصادر
            </button>
            <button
              type="button"
              onClick={() => setIsAddModalOpen(true)}
              className="hover:text-[var(--text-primary)]"
            >
              إضافة مادة للأرشيف
            </button>
          </div>
        </div>
      </footer>

      <MobileTabBar
        activeSection={activeSection}
        onSelectSection={navigateSection}
        favoritesCount={favorites.length}
      />

      <PoemModalReader
        poem={activePoem}
        fontSize={fontSize}
        onChangeFontSize={setFontSize}
        isFavorite={activePoem ? favorites.includes(activePoem.id) : false}
        onToggleFavorite={toggleFavorite}
        onClose={() => setActivePoem(null)}
        onDeleteUserPoem={removeUserPoem}
      />

      <AddPoemModal
        isOpen={isAddModalOpen}
        onClose={() => setIsAddModalOpen(false)}
        onAddPoem={addUserPoem}
      />

      <ExportsAndDocsPanel
        isOpen={isDocsOpen}
        onClose={() => setIsDocsOpen(false)}
        userPoems={userPoems}
      />
    </div>
  );
}
