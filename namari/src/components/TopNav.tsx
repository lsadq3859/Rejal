import {Download, Menu, Moon, Search, Sun, WifiOff, X} from 'lucide-react';
import {useState} from 'react';
import type {AppSection} from '../types/archive';

interface TopNavProps {
  activeSection: AppSection;
  onSelectSection: (section: AppSection) => void;
  favoritesCount: number;
  theme: 'obsidian' | 'parchment';
  onToggleTheme: () => void;
  isOnline: boolean;
  isInstallable: boolean;
  isInstalled: boolean;
  isIOS: boolean;
  onInstallApp: () => void;
  onOpenDocsDrawer: () => void;
}

const PRIMARY_NAV: {id: AppSection; label: string}[] = [
  {id: 'home', label: 'الرئيسية'},
  {id: 'biography', label: 'السيرة'},
  {id: 'library', label: 'المكتبة الشعرية'},
  {id: 'zamil', label: 'الزوامل'},
  {id: 'audio', label: 'الوسائط'},
];

const SECONDARY_NAV: {id: AppSection; label: string}[] = [
  {id: 'diwans', label: 'الدواوين'},
  {id: 'video', label: 'المرئيات'},
  {id: 'photos', label: 'الصور'},
  {id: 'studies', label: 'الدراسات'},
  {id: 'favorites', label: 'المفضلة'},
];

export function TopNav({
  activeSection,
  onSelectSection,
  favoritesCount,
  theme,
  onToggleTheme,
  isOnline,
  isInstallable,
  isInstalled,
  isIOS,
  onInstallApp,
  onOpenDocsDrawer,
}: TopNavProps) {
  const [mobileMenuOpen, setMobileMenuOpen] = useState(false);
  const [showIOSGuide, setShowIOSGuide] = useState(false);

  const handleNavClick = (section: AppSection) => {
    onSelectSection(section);
    setMobileMenuOpen(false);
  };

  return (
    <header className="sticky top-0 z-40 border-b border-[var(--border-hairline)] bg-[var(--bg-canvas)]/92 backdrop-blur-md">
      {/* Strict 3-Zone Top Bar Contract */}
      <div className="mx-auto flex h-16 max-w-7xl items-center justify-between gap-4 px-4 sm:px-6 lg:px-8">
        {/* Zone 1: Brand Identity */}
        <button
          type="button"
          onClick={() => handleNavClick('home')}
          className="flex shrink-0 items-center gap-3 text-right transition-opacity hover:opacity-90"
        >
          <span className="flex h-9 w-9 shrink-0 items-center justify-center border border-[var(--border-strong)] bg-[var(--bg-surface)] text-[var(--accent-gold)]">
            <svg viewBox="0 0 24 24" className="h-5 w-5" fill="none" stroke="currentColor" strokeWidth="1.5">
              <path d="M12 2L14.8 7.5L21 8.5L16.5 12.8L17.6 19L12 16L6.4 19L7.5 12.8L3 8.5L9.2 7.5L12 2Z" />
              <circle cx="12" cy="12" r="2.2" fill="currentColor" />
            </svg>
          </span>
          <span className="flex flex-col items-start">
            <span className="font-poem text-lg font-bold leading-tight text-[var(--text-primary)] whitespace-nowrap sm:text-xl">
              الشاعر عبدالمحسن النمري
            </span>
            <span className="hidden text-[11px] tracking-wide text-[var(--text-muted)] sm:block">
              الأرشيف التوثيقي · إعداد وتطوير: صادق الظاهري
            </span>
          </span>
        </button>

        {/* Zone 2: Concise Primary Navigation (Desktop) */}
        <nav aria-label="التنقل الرئيسي" className="hidden items-center gap-1 lg:flex">
          {PRIMARY_NAV.map((item) => {
            const isActive =
              activeSection === item.id ||
              (item.id === 'audio' && (activeSection === 'video' || activeSection === 'photos'));
            return (
              <button
                key={item.id}
                type="button"
                onClick={() => handleNavClick(item.id)}
                className={`relative px-3.5 py-2 text-sm font-medium whitespace-nowrap shrink-0 transition-colors ${
                  isActive
                    ? 'text-[var(--accent-gold)]'
                    : 'text-[var(--text-secondary)] hover:text-[var(--text-primary)]'
                }`}
              >
                {item.label}
                {isActive && (
                  <span className="absolute inset-x-3.5 bottom-0 h-[1.5px] bg-[var(--accent-gold)]" />
                )}
              </button>
            );
          })}
        </nav>

        {/* Zone 3: Single Primary Action + Mobile Menu */}
        <div className="flex shrink-0 items-center gap-2">
          {!isOnline && (
            <span
              title="تصفح محلي دون اتصال بالإنترنت"
              className="hidden items-center gap-1.5 text-xs text-[var(--accent-gold)] sm:inline-flex whitespace-nowrap shrink-0"
            >
              <WifiOff className="h-3.5 w-3.5" />
              وضع دون إنترنت
            </span>
          )}

          <button
            type="button"
            onClick={() => handleNavClick('search')}
            className="inline-flex min-h-[40px] items-center gap-2 border border-[var(--border-strong)] bg-[var(--bg-surface)] px-3.5 py-1.5 text-xs font-medium text-[var(--text-primary)] transition-colors hover:border-[var(--accent-gold)] hover:text-[var(--accent-gold)] whitespace-nowrap shrink-0"
          >
            <Search className="h-3.5 w-3.5" />
            <span>البحث الشامل</span>
          </button>

          <button
            type="button"
            onClick={() => setMobileMenuOpen((v) => !v)}
            aria-label={mobileMenuOpen ? 'إغلاق القائمة' : 'فتح القائمة'}
            className="inline-flex min-h-[40px] min-w-[40px] items-center justify-center border border-[var(--border-hairline)] bg-[var(--bg-surface)] text-[var(--text-primary)] lg:hidden"
          >
            {mobileMenuOpen ? <X className="h-4 w-4" /> : <Menu className="h-4 w-4" />}
          </button>
        </div>
      </div>

      {/* Secondary Editorial Index Strip (Desktop) */}
      <div className="hidden border-t border-[var(--border-hairline)] bg-[var(--bg-surface)]/75 lg:block">
        <div className="mx-auto flex h-10 max-w-7xl items-center justify-between px-4 sm:px-6 lg:px-8">
          <div className="flex items-center gap-5">
            {SECONDARY_NAV.map((item) => {
              const isActive = activeSection === item.id;
              return (
                <button
                  key={item.id}
                  type="button"
                  onClick={() => handleNavClick(item.id)}
                  className={`text-xs whitespace-nowrap shrink-0 transition-colors ${
                    isActive
                      ? 'font-semibold text-[var(--accent-gold)]'
                      : 'text-[var(--text-muted)] hover:text-[var(--text-primary)]'
                  }`}
                >
                  {item.label}
                  {item.id === 'favorites' && favoritesCount > 0 ? (
                    <span className="mr-1 tabular-nums text-[var(--accent-gold)]">
                      ({favoritesCount})
                    </span>
                  ) : null}
                </button>
              );
            })}
            <span className="text-[var(--border-strong)]">·</span>
            <button
              type="button"
              onClick={onOpenDocsDrawer}
              className="text-xs text-[var(--text-muted)] transition-colors hover:text-[var(--accent-gold)] whitespace-nowrap shrink-0"
            >
              ملفات التوثيق (Word · Excel · JSON)
            </button>
          </div>

          <div className="flex items-center gap-4">
            <button
              type="button"
              onClick={onToggleTheme}
              className="inline-flex items-center gap-1.5 text-xs text-[var(--text-secondary)] transition-colors hover:text-[var(--accent-gold)] whitespace-nowrap shrink-0"
            >
              {theme === 'obsidian' ? (
                <>
                  <Sun className="h-3.5 w-3.5" />
                  <span>الوضع الورقي</span>
                </>
              ) : (
                <>
                  <Moon className="h-3.5 w-3.5" />
                  <span>الوضع الليلي التراثي</span>
                </>
              )}
            </button>

            {isInstallable && !isInstalled && (
              <button
                type="button"
                onClick={onInstallApp}
                className="inline-flex items-center gap-1.5 text-xs font-medium text-[var(--accent-gold)] transition-opacity hover:opacity-80 whitespace-nowrap shrink-0"
              >
                <Download className="h-3.5 w-3.5" />
                <span>تثبيت التطبيق دون إنترنت</span>
              </button>
            )}

            {isIOS && !isInstalled && !isInstallable && (
              <button
                type="button"
                onClick={() => setShowIOSGuide((s) => !s)}
                className="inline-flex items-center gap-1.5 text-xs font-medium text-[var(--accent-gold)] whitespace-nowrap shrink-0"
              >
                <Download className="h-3.5 w-3.5" />
                <span>تثبيت على آيفون</span>
              </button>
            )}
          </div>
        </div>
      </div>

      {/* Mobile Overflow Drawer */}
      {mobileMenuOpen && (
        <div className="border-t border-[var(--border-hairline)] bg-[var(--bg-surface)] px-4 py-4 lg:hidden">
          <div className="grid grid-cols-2 gap-2">
            {[...PRIMARY_NAV, ...SECONDARY_NAV, {id: 'search' as AppSection, label: 'البحث الشامل'}].map(
              (item) => (
                <button
                  key={item.id}
                  type="button"
                  onClick={() => handleNavClick(item.id)}
                  className={`flex min-h-[44px] items-center justify-between border px-3 text-xs font-medium transition-colors ${
                    activeSection === item.id
                      ? 'border-[var(--accent-gold)] bg-[var(--bg-subtle)] text-[var(--accent-gold)]'
                      : 'border-[var(--border-hairline)] text-[var(--text-secondary)]'
                  }`}
                >
                  <span>{item.label}</span>
                  {item.id === 'favorites' && favoritesCount > 0 ? (
                    <span className="tabular-nums text-[var(--accent-gold)]">{favoritesCount}</span>
                  ) : null}
                </button>
              ),
            )}
          </div>

          <div className="mt-3 flex flex-wrap items-center justify-between gap-2 border-t border-[var(--border-hairline)] pt-3">
            <button
              type="button"
              onClick={() => {
                onToggleTheme();
                setMobileMenuOpen(false);
              }}
              className="inline-flex min-h-[44px] items-center gap-2 border border-[var(--border-hairline)] px-3 text-xs text-[var(--text-secondary)]"
            >
              {theme === 'obsidian' ? <Sun className="h-3.5 w-3.5" /> : <Moon className="h-3.5 w-3.5" />}
              <span>{theme === 'obsidian' ? 'الوضع الورقي' : 'الوضع الليلي التراثي'}</span>
            </button>

            <button
              type="button"
              onClick={() => {
                onOpenDocsDrawer();
                setMobileMenuOpen(false);
              }}
              className="inline-flex min-h-[44px] items-center gap-2 border border-[var(--border-strong)] px-3 text-xs text-[var(--accent-gold)]"
            >
              <Download className="h-3.5 w-3.5" />
              <span>تنزيل Word · Excel · JSON</span>
            </button>

            {isInstallable && !isInstalled && (
              <button
                type="button"
                onClick={onInstallApp}
                className="inline-flex min-h-[44px] w-full items-center justify-center gap-2 bg-[var(--accent-gold)] px-4 text-xs font-semibold text-[var(--accent-gold-ink)]"
              >
                <Download className="h-4 w-4" />
                <span>تثبيت التطبيق على الهاتف (يعمل دون إنترنت)</span>
              </button>
            )}
          </div>
        </div>
      )}

      {showIOSGuide && (
        <div className="border-t border-[var(--border-strong)] bg-[var(--bg-elevated)] px-4 py-3 text-xs text-[var(--text-secondary)]">
          <div className="mx-auto flex max-w-7xl items-center justify-between gap-4">
            <p>
              لتثبيت التطبيق على جهاز آيفون أو آيباد: اضغط على أيقونة <strong className="text-[var(--text-primary)]">مشاركة</strong> في Safari ثم اختر <strong className="text-[var(--text-primary)]">إضافة إلى الشاشة الرئيسية</strong>.
            </p>
            <button
              type="button"
              onClick={() => setShowIOSGuide(false)}
              className="shrink-0 text-[var(--accent-gold)]"
            >
              إغلاق
            </button>
          </div>
        </div>
      )}
    </header>
  );
}
