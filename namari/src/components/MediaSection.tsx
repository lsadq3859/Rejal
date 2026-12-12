import {BookOpen, Camera, ExternalLink, Headphones, Video, WifiOff} from 'lucide-react';
import {MEDIA_ITEMS, PHOTO_ITEMS} from '../data/archiveData';
import type {AppSection, PoemRecord} from '../types/archive';

interface MediaSectionProps {
  activeSubSection: 'audio' | 'video' | 'photos';
  onChangeSubSection: (section: AppSection) => void;
  poems: PoemRecord[];
  onOpenPoem: (poem: PoemRecord) => void;
}

export function MediaSection({
  activeSubSection,
  onChangeSubSection,
  poems,
  onOpenPoem,
}: MediaSectionProps) {
  const audioItems = MEDIA_ITEMS.filter((m) => m.kind === 'audio');
  const videoItems = MEDIA_ITEMS.filter((m) => m.kind === 'video');

  const findPoem = (id?: string) => (id ? poems.find((p) => p.id === id) : undefined);

  return (
    <section className="mx-auto max-w-7xl px-4 py-8 sm:px-6 lg:px-8">
      <div className="flex flex-wrap items-end justify-between gap-4 border-b border-[var(--border-hairline)] pb-6">
        <div>
          <p className="text-xs font-medium text-[var(--accent-gold)]">
            الأرشيف السمعي والبصري الموثق
          </p>
          <h1 className="mt-1 font-poem text-3xl font-bold text-[var(--text-primary)] sm:text-4xl">
            الصوتيات والمرئيات والصور الحقيقية
          </h1>
          <p className="mt-2 max-w-2xl text-sm text-[var(--text-secondary)]">
            الملفات الصوتية والمرئية المحلية مرخصة بصريح «وقف للاستخدام العام» ومخزنة للعمل دون إنترنت؛ أما الروابط الخارجية فقد وُسمت صراحةً بأنها تتطلب اتصالاً.
          </p>
        </div>

        <div className="flex items-center gap-2">
          <button
            type="button"
            onClick={() => onChangeSubSection('audio')}
            className={`inline-flex min-h-[40px] items-center gap-1.5 border px-3.5 text-xs font-medium whitespace-nowrap ${
              activeSubSection === 'audio'
                ? 'border-[var(--accent-gold)] bg-[var(--bg-subtle)] text-[var(--accent-gold)]'
                : 'border-[var(--border-hairline)] text-[var(--text-secondary)] hover:text-[var(--text-primary)]'
            }`}
          >
            <Headphones className="h-3.5 w-3.5" />
            <span>الصوتيات ({audioItems.length})</span>
          </button>

          <button
            type="button"
            onClick={() => onChangeSubSection('video')}
            className={`inline-flex min-h-[40px] items-center gap-1.5 border px-3.5 text-xs font-medium whitespace-nowrap ${
              activeSubSection === 'video'
                ? 'border-[var(--accent-gold)] bg-[var(--bg-subtle)] text-[var(--accent-gold)]'
                : 'border-[var(--border-hairline)] text-[var(--text-secondary)] hover:text-[var(--text-primary)]'
            }`}
          >
            <Video className="h-3.5 w-3.5" />
            <span>المرئيات ({videoItems.length})</span>
          </button>

          <button
            type="button"
            onClick={() => onChangeSubSection('photos')}
            className={`inline-flex min-h-[40px] items-center gap-1.5 border px-3.5 text-xs font-medium whitespace-nowrap ${
              activeSubSection === 'photos'
                ? 'border-[var(--accent-gold)] bg-[var(--bg-subtle)] text-[var(--accent-gold)]'
                : 'border-[var(--border-hairline)] text-[var(--text-secondary)] hover:text-[var(--text-primary)]'
            }`}
          >
            <Camera className="h-3.5 w-3.5" />
            <span>الصور ({PHOTO_ITEMS.length})</span>
          </button>
        </div>
      </div>

      {activeSubSection === 'audio' && (
        <div className="mt-8 grid gap-5 md:grid-cols-2">
          {audioItems.map((item) => {
            const linkedPoem = findPoem(item.relatedPoemId);
            return (
              <article
                key={item.id}
                className="flex flex-col justify-between border border-[var(--border-hairline)] bg-[var(--bg-surface)] p-5"
              >
                <div>
                  <div className="flex flex-wrap items-center gap-x-2 gap-y-1 text-xs text-[var(--text-muted)]">
                    <span className="font-medium text-[var(--accent-gold)]">
                      {item.isOfflineReady ? 'تشغيل محلي دون إنترنت' : 'رابط خارجي — يتطلب إنترنت'}
                    </span>
                    <span>·</span>
                    <span>{item.performer}</span>
                    <span>·</span>
                    <span className="tabular-nums">{item.publishedDate}</span>
                  </div>

                  <h2 className="mt-2 font-poem text-2xl font-bold text-[var(--text-primary)]">
                    {item.title}
                  </h2>

                  <p className="mt-1.5 text-xs text-[var(--text-secondary)]">
                    {item.sourceName} — {item.licenseNote}
                  </p>
                </div>

                <div className="mt-4 space-y-3">
                  {item.localPath ? (
                    <audio controls preload="metadata" className="w-full" src={item.localPath}>
                      متصفحك لا يدعم تشغيل الصوت.
                    </audio>
                  ) : (
                    <div className="flex items-center justify-between border border-[var(--border-hairline)] bg-[var(--bg-canvas)] px-3.5 py-2.5 text-xs text-[var(--text-secondary)]">
                      <span className="inline-flex items-center gap-1.5">
                        <WifiOff className="h-3.5 w-3.5 text-[var(--text-muted)]" />
                        <span>غير مخزن محلياً نظراً لحجم الملف</span>
                      </span>
                      <a
                        href={item.originalUrl}
                        target="_blank"
                        rel="noopener noreferrer"
                        className="inline-flex items-center gap-1 font-medium text-[var(--accent-gold)] hover:underline"
                      >
                        <span>الاستماع من المصدر</span>
                        <ExternalLink className="h-3 w-3" />
                      </a>
                    </div>
                  )}

                  <div className="flex flex-wrap items-center justify-between gap-2 border-t border-[var(--border-hairline)] pt-3 text-xs">
                    <a
                      href={item.originalUrl}
                      target="_blank"
                      rel="noopener noreferrer"
                      className="inline-flex items-center gap-1 text-[var(--text-muted)] hover:text-[var(--accent-gold)]"
                    >
                      <span>صفحة المصدر</span>
                      <ExternalLink className="h-3 w-3" />
                    </a>

                    {linkedPoem && (
                      <button
                        type="button"
                        onClick={() => onOpenPoem(linkedPoem)}
                        className="inline-flex items-center gap-1.5 font-medium text-[var(--accent-gold)] hover:opacity-80"
                      >
                        <BookOpen className="h-3.5 w-3.5" />
                        <span>قراءة نص القصيدة</span>
                      </button>
                    )}
                  </div>
                </div>
              </article>
            );
          })}
        </div>
      )}

      {activeSubSection === 'video' && (
        <div className="mt-8 grid gap-6 lg:grid-cols-2">
          {videoItems.map((item) => {
            const linkedPoem = findPoem(item.relatedPoemId);
            return (
              <article
                key={item.id}
                className="flex flex-col justify-between border border-[var(--border-hairline)] bg-[var(--bg-surface)] p-5"
              >
                <div>
                  <div className="flex flex-wrap items-center gap-x-2 gap-y-1 text-xs text-[var(--text-muted)]">
                    <span className="font-medium text-[var(--accent-gold)]">
                      فيديو محلي جاهز دون إنترنت
                    </span>
                    <span>·</span>
                    <span>{item.durationLabel}</span>
                    <span>·</span>
                    <span className="tabular-nums">{item.publishedDate}</span>
                  </div>

                  <h2 className="mt-2 font-poem text-2xl font-bold text-[var(--text-primary)]">
                    {item.title}
                  </h2>

                  <p className="mt-1 text-xs text-[var(--text-secondary)]">
                    {item.performer} · {item.licenseNote}
                  </p>
                </div>

                <div className="mt-4 space-y-3">
                  {item.localPath && (
                    <video
                      controls
                      preload="metadata"
                      className="aspect-video w-full border border-[var(--border-hairline)] bg-black"
                      src={item.localPath}
                    >
                      متصفحك لا يدعم تشغيل الفيديو.
                    </video>
                  )}

                  <div className="flex flex-wrap items-center justify-between gap-2 border-t border-[var(--border-hairline)] pt-3 text-xs">
                    <a
                      href={item.originalUrl}
                      target="_blank"
                      rel="noopener noreferrer"
                      className="inline-flex items-center gap-1 text-[var(--text-muted)] hover:text-[var(--accent-gold)]"
                    >
                      <span>{item.sourceName}</span>
                      <ExternalLink className="h-3 w-3" />
                    </a>

                    {linkedPoem && (
                      <button
                        type="button"
                        onClick={() => onOpenPoem(linkedPoem)}
                        className="inline-flex items-center gap-1.5 font-medium text-[var(--accent-gold)] hover:opacity-80"
                      >
                        <BookOpen className="h-3.5 w-3.5" />
                        <span>قراءة النص المرفق</span>
                      </button>
                    )}
                  </div>
                </div>
              </article>
            );
          })}
        </div>
      )}

      {activeSubSection === 'photos' && (
        <div className="mt-8 space-y-6">
          {PHOTO_ITEMS.map((photo) => (
            <article
              key={photo.id}
              className="grid gap-6 border border-[var(--border-hairline)] bg-[var(--bg-surface)] p-5 md:grid-cols-12 md:p-6"
            >
              <div className="md:col-span-5">
                <div className="overflow-hidden border border-[var(--border-strong)] bg-[var(--bg-canvas)]">
                  <img
                    src={photo.localPath}
                    alt={photo.title}
                    referrerPolicy="no-referrer"
                    className="aspect-[4/3] w-full object-cover object-top"
                  />
                </div>
              </div>

              <div className="flex flex-col justify-between md:col-span-7">
                <div>
                  <p className="text-xs font-medium text-[var(--accent-gold)]">
                    صورة أرشيفية موثقة · محفوظة محلياً
                  </p>
                  <h2 className="mt-2 font-poem text-2xl font-bold text-[var(--text-primary)] sm:text-3xl">
                    {photo.title}
                  </h2>
                  <p className="mt-3 text-sm leading-relaxed text-[var(--text-secondary)]">
                    {photo.caption}
                  </p>
                  <div className="mt-4 border-t border-[var(--border-hairline)] pt-4 text-sm leading-relaxed text-[var(--text-secondary)]">
                    <strong className="block text-xs font-semibold text-[var(--accent-gold)]">
                      ضوابط التحقق والمصداقية:
                    </strong>
                    <p className="mt-1">{photo.verificationNote}</p>
                  </div>
                </div>

                <div className="mt-5 flex flex-wrap items-center justify-between gap-3 border-t border-[var(--border-hairline)] pt-4 text-xs text-[var(--text-muted)]">
                  <span>المصدر: {photo.sourceName}</span>
                  <a
                    href={photo.sourceUrl}
                    target="_blank"
                    rel="noopener noreferrer"
                    className="inline-flex items-center gap-1 font-medium text-[var(--accent-gold)] hover:underline"
                  >
                    <span>عرض المصدر الأصلي</span>
                    <ExternalLink className="h-3 w-3" />
                  </a>
                </div>
              </div>
            </article>
          ))}

          <div className="border border-[var(--border-hairline)] bg-[var(--bg-surface)] p-4 text-xs leading-relaxed text-[var(--text-muted)]">
            التزاماً بمنهج التوثيق الصارم، يقتصر قسم الصور على الصور الفوتوغرافية الحقيقية المنشورة للشاعر في الصحافة اليمنية، ولا يتضمن أي صور مولدة أو منسوبة لشخص آخر.
          </div>
        </div>
      )}
    </section>
  );
}
