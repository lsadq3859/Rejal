import {
  Check,
  Copy,
  ExternalLink,
  Heart,
  Minus,
  Plus,
  Share2,
  Trash2,
  X,
} from 'lucide-react';
import {useEffect, useState} from 'react';
import type {PoemRecord} from '../types/archive';

interface PoemModalReaderProps {
  poem: PoemRecord | null;
  fontSize: number;
  onChangeFontSize: (next: number) => void;
  isFavorite: boolean;
  onToggleFavorite: (id: string) => void;
  onClose: () => void;
  onDeleteUserPoem?: (id: string) => void;
}

function splitHemistich(line: string): [string, string] | null {
  if (line.includes(' — ')) {
    const parts = line.split(' — ');
    if (parts.length === 2) return [parts[0].trim(), parts[1].trim()];
  }
  if (line.includes(' —')) {
    const parts = line.split(' —');
    if (parts.length === 2) return [parts[0].trim(), parts[1].trim()];
  }
  return null;
}

export function PoemModalReader({
  poem,
  fontSize,
  onChangeFontSize,
  isFavorite,
  onToggleFavorite,
  onClose,
  onDeleteUserPoem,
}: PoemModalReaderProps) {
  const [copiedMode, setCopiedMode] = useState<'none' | 'full' | 'excerpt' | 'shared'>('none');

  useEffect(() => {
    if (!poem) return;
    const onKeyDown = (e: KeyboardEvent) => {
      if (e.key === 'Escape') onClose();
    };
    window.addEventListener('keydown', onKeyDown);
    return () => window.removeEventListener('keydown', onKeyDown);
  }, [poem, onClose]);

  if (!poem) return null;

  const formattedPoemText = [
    poem.title,
    `الشاعر: عبدالمحسن حسين النمري`,
    `المصدر: ${poem.sourceName} (${poem.sourceUrl})`,
    '',
    ...(poem.verses.length > 0 ? poem.verses : [poem.openingVerse]),
  ].join('\n');

  const formattedExcerptText = [
    poem.title,
    `مطلع القصيدة: ${poem.openingVerse}`,
    poem.verses[1] ? poem.verses[1] : '',
    `المصدر الموثق: ${poem.sourceName} — ${poem.sourceUrl}`,
  ]
    .filter(Boolean)
    .join('\n');

  const copyText = async (text: string, mode: 'full' | 'excerpt') => {
    try {
      await navigator.clipboard.writeText(text);
      setCopiedMode(mode);
      setTimeout(() => setCopiedMode('none'), 2200);
    } catch {
      setCopiedMode('none');
    }
  };

  const handleShare = async () => {
    if (navigator.share) {
      try {
        await navigator.share({
          title: `${poem.title} — الشاعر عبدالمحسن النمري`,
          text: formattedExcerptText,
          url: poem.sourceUrl,
        });
        setCopiedMode('shared');
        setTimeout(() => setCopiedMode('none'), 2200);
        return;
      } catch {
        // fallback to clipboard copy
      }
    }
    await copyText(formattedExcerptText, 'excerpt');
  };

  return (
    <div
      role="dialog"
      aria-modal="true"
      aria-labelledby="poem-reader-title"
      className="fixed inset-0 z-50 flex items-center justify-center bg-black/75 p-3 backdrop-blur-sm sm:p-6"
      onClick={onClose}
    >
      <div
        className="relative flex max-h-[92dvh] w-full max-w-4xl flex-col overflow-hidden border border-[var(--border-strong)] bg-[var(--bg-canvas)] shadow-2xl"
        onClick={(e) => e.stopPropagation()}
      >
        {/* Top Reader Toolbar */}
        <div className="flex flex-wrap items-center justify-between gap-3 border-b border-[var(--border-hairline)] bg-[var(--bg-surface)] px-4 py-3 sm:px-6">
          <div className="flex flex-wrap items-center gap-2 text-xs text-[var(--text-muted)]">
            <span className="font-semibold text-[var(--accent-gold)]">{poem.category}</span>
            <span>·</span>
            <span>{poem.verificationStatus}</span>
          </div>

          <div className="flex flex-wrap items-center gap-2">
            {/* Font Size Controls */}
            <div className="flex items-center border border-[var(--border-hairline)] bg-[var(--bg-canvas)]">
              <button
                type="button"
                onClick={() => onChangeFontSize(Math.max(16, fontSize - 2))}
                aria-label="تصغير الخط"
                className="flex min-h-[36px] min-w-[36px] items-center justify-center text-[var(--text-secondary)] hover:text-[var(--accent-gold)]"
              >
                <Minus className="h-3.5 w-3.5" />
              </button>
              <span className="px-2 text-xs tabular-nums text-[var(--text-muted)]">{fontSize}</span>
              <button
                type="button"
                onClick={() => onChangeFontSize(Math.min(32, fontSize + 2))}
                aria-label="تكبير الخط"
                className="flex min-h-[36px] min-w-[36px] items-center justify-center text-[var(--text-secondary)] hover:text-[var(--accent-gold)]"
              >
                <Plus className="h-3.5 w-3.5" />
              </button>
            </div>

            <button
              type="button"
              onClick={() => onToggleFavorite(poem.id)}
              className={`inline-flex min-h-[36px] items-center gap-1.5 border px-3 text-xs transition-colors ${
                isFavorite
                  ? 'border-[var(--accent-gold)] bg-[var(--bg-subtle)] text-[var(--accent-gold)]'
                  : 'border-[var(--border-hairline)] text-[var(--text-secondary)] hover:border-[var(--border-strong)]'
              }`}
            >
              <Heart className={`h-3.5 w-3.5 ${isFavorite ? 'fill-current' : ''}`} />
              <span>{isFavorite ? 'في المفضلة' : 'تفضيل'}</span>
            </button>

            <button
              type="button"
              onClick={onClose}
              aria-label="إغلاق القارئ"
              className="inline-flex min-h-[36px] min-w-[36px] items-center justify-center border border-[var(--border-hairline)] text-[var(--text-secondary)] hover:text-[var(--text-primary)]"
            >
              <X className="h-4 w-4" />
            </button>
          </div>
        </div>

        {/* Scrollable Content */}
        <div className="flex-1 overflow-y-auto px-5 py-6 sm:px-8 sm:py-8">
          <div className="mx-auto max-w-3xl">
            <h2
              id="poem-reader-title"
              className="font-poem text-3xl font-bold leading-snug text-[var(--text-primary)] sm:text-4xl"
            >
              {poem.title}
            </h2>

            {poem.alternativeTitles && poem.alternativeTitles.length > 0 && (
              <p className="mt-1.5 text-xs text-[var(--text-muted)]">
                عناوين أو مسميات متداولة أخرى: {poem.alternativeTitles.join(' · ')}
              </p>
            )}

            <div className="mt-4 flex flex-wrap gap-x-4 gap-y-1.5 border-y border-[var(--border-hairline)] py-3 text-xs text-[var(--text-secondary)]">
              <span>
                <strong className="text-[var(--text-muted)]">الديوان:</strong> {poem.diwan}
              </span>
              <span>
                <strong className="text-[var(--text-muted)]">الصفحة:</strong> {poem.diwanPage}
              </span>
              <span>
                <strong className="text-[var(--text-muted)]">التاريخ:</strong> {poem.publishedDate}
              </span>
            </div>

            {/* Embedded Local Media if available */}
            {poem.localAudioPath && (
              <div className="mt-5 border border-[var(--border-hairline)] bg-[var(--bg-surface)] p-4">
                <p className="mb-2 text-xs font-medium text-[var(--accent-gold)]">
                  التسجيل الصوتي الموثق (متاح دون إنترنت)
                </p>
                <audio controls preload="metadata" className="w-full" src={poem.localAudioPath}>
                  متصفحك لا يدعم تشغيل الصوت.
                </audio>
              </div>
            )}

            {poem.localVideoPath && (
              <div className="mt-5 border border-[var(--border-hairline)] bg-[var(--bg-surface)] p-4">
                <p className="mb-2 text-xs font-medium text-[var(--accent-gold)]">
                  التسجيل المرئي الموثق (متاح دون إنترنت)
                </p>
                <video
                  controls
                  preload="metadata"
                  className="max-h-72 w-full bg-black"
                  src={poem.localVideoPath}
                >
                  متصفحك لا يدعم تشغيل الفيديو.
                </video>
              </div>
            )}

            {/* Poem Body */}
            <div className="mt-7 space-y-4">
              {poem.verses.length > 0 ? (
                <div className="space-y-3">
                  {poem.verses.map((verse, idx) => {
                    const pair = splitHemistich(verse);
                    if (pair) {
                      return (
                        <div
                          key={idx}
                          style={{fontSize: `${fontSize}px`}}
                          className="grid grid-cols-1 gap-1 border-b border-[var(--border-hairline)]/40 pb-2.5 font-poem leading-loose text-[var(--text-primary)] sm:grid-cols-2 sm:gap-8"
                        >
                          <span className="text-right">{pair[0]}</span>
                          <span className="text-right sm:text-left">{pair[1]}</span>
                        </div>
                      );
                    }
                    return (
                      <p
                        key={idx}
                        style={{fontSize: `${fontSize}px`}}
                        className="border-b border-[var(--border-hairline)]/40 pb-2.5 font-poem leading-loose text-[var(--text-primary)]"
                      >
                        {verse}
                      </p>
                    );
                  })}
                </div>
              ) : (
                <div className="border border-[var(--border-strong)] bg-[var(--bg-surface)] p-5">
                  <p className="font-poem text-xl leading-relaxed text-[var(--text-primary)]">
                    المطلع: «{poem.openingVerse}»
                  </p>
                  <p className="mt-3 text-sm leading-relaxed text-[var(--text-secondary)]">
                    {poem.fullTextNote ||
                      'النص الكامل غير متاح في النسخ الرقمية المفتوحة؛ تم توثيق المطلع والمرجع بدقة.'}
                  </p>
                </div>
              )}
            </div>

            {/* Verification & Variant Notes */}
            <div className="mt-8 border border-[var(--border-hairline)] bg-[var(--bg-surface)] p-4 sm:p-5">
              <h3 className="text-xs font-semibold text-[var(--accent-gold)]">
                حالة التحقق ومقارنة الروايات
              </h3>
              <p className="mt-2 text-sm leading-relaxed text-[var(--text-secondary)]">
                {poem.variantNotes}
              </p>

              <div className="mt-4 flex flex-col gap-2 border-t border-[var(--border-hairline)] pt-3 text-xs text-[var(--text-muted)]">
                <div className="flex flex-wrap items-center gap-2">
                  <strong className="text-[var(--text-secondary)]">المصدر الأصلي:</strong>
                  <a
                    href={poem.sourceUrl}
                    target="_blank"
                    rel="noopener noreferrer"
                    className="inline-flex items-center gap-1 text-[var(--accent-gold)] hover:underline"
                  >
                    <span>{poem.sourceName}</span>
                    <ExternalLink className="h-3 w-3" />
                  </a>
                </div>

                {poem.additionalSources && poem.additionalSources.length > 0 && (
                  <div className="flex flex-wrap items-center gap-x-3 gap-y-1">
                    <strong className="text-[var(--text-secondary)]">مصادر مساندة:</strong>
                    {poem.additionalSources.map((src, i) => (
                      <a
                        key={i}
                        href={src.url}
                        target="_blank"
                        rel="noopener noreferrer"
                        className="inline-flex items-center gap-1 text-[var(--text-secondary)] hover:text-[var(--accent-gold)] hover:underline"
                      >
                        <span>{src.name}</span>
                        <ExternalLink className="h-3 w-3" />
                      </a>
                    ))}
                  </div>
                )}

                {poem.mediaUrl && !poem.localAudioPath && !poem.localVideoPath && (
                  <div className="flex flex-wrap items-center gap-2">
                    <strong className="text-[var(--text-secondary)]">الرابط الإعلامي الخارجي:</strong>
                    <a
                      href={poem.mediaUrl}
                      target="_blank"
                      rel="noopener noreferrer"
                      className="inline-flex items-center gap-1 text-[var(--accent-gold)] hover:underline"
                    >
                      <span>فتح في المصدر الأصلي (يتطلب إنترنت)</span>
                      <ExternalLink className="h-3 w-3" />
                    </a>
                  </div>
                )}
              </div>
            </div>
          </div>
        </div>

        {/* Bottom Action Footer */}
        <div className="flex flex-wrap items-center justify-between gap-2 border-t border-[var(--border-hairline)] bg-[var(--bg-surface)] px-4 py-3 sm:px-6">
          <div className="flex flex-wrap items-center gap-2">
            {poem.verses.length > 0 && (
              <button
                type="button"
                onClick={() => copyText(formattedPoemText, 'full')}
                className="inline-flex min-h-[38px] items-center gap-1.5 border border-[var(--border-strong)] bg-[var(--bg-canvas)] px-3 text-xs font-medium text-[var(--text-primary)] hover:border-[var(--accent-gold)] hover:text-[var(--accent-gold)]"
              >
                {copiedMode === 'full' ? <Check className="h-3.5 w-3.5 text-[var(--accent-gold)]" /> : <Copy className="h-3.5 w-3.5" />}
                <span>{copiedMode === 'full' ? 'تم نسخ النص' : 'نسخ النص الموثق'}</span>
              </button>
            )}

            <button
              type="button"
              onClick={() => copyText(formattedExcerptText, 'excerpt')}
              className="inline-flex min-h-[38px] items-center gap-1.5 border border-[var(--border-hairline)] px-3 text-xs text-[var(--text-secondary)] hover:text-[var(--text-primary)]"
            >
              {copiedMode === 'excerpt' ? <Check className="h-3.5 w-3.5 text-[var(--accent-gold)]" /> : <Copy className="h-3.5 w-3.5" />}
              <span>{copiedMode === 'excerpt' ? 'نُسخ المقتطف' : 'نسخ المطلع والمصدر'}</span>
            </button>

            <button
              type="button"
              onClick={handleShare}
              className="inline-flex min-h-[38px] items-center gap-1.5 border border-[var(--border-hairline)] px-3 text-xs text-[var(--text-secondary)] hover:text-[var(--accent-gold)]"
            >
              <Share2 className="h-3.5 w-3.5" />
              <span>{copiedMode === 'shared' ? 'تمت المشاركة' : 'مشاركة'}</span>
            </button>
          </div>

          {poem.isUserAdded && onDeleteUserPoem && (
            <button
              type="button"
              onClick={() => {
                onDeleteUserPoem(poem.id);
                onClose();
              }}
              className="inline-flex min-h-[38px] items-center gap-1.5 border border-red-900/50 px-3 text-xs text-red-400 hover:bg-red-950/30"
            >
              <Trash2 className="h-3.5 w-3.5" />
              <span>حذف الإضافة المحلية</span>
            </button>
          )}
        </div>
      </div>
    </div>
  );
}
