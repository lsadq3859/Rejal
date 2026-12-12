import {Download, ExternalLink, FileSpreadsheet, FileText, Info, X} from 'lucide-react';
import {useState} from 'react';
import {RESEARCH_LOGS} from '../data/archiveData';
import type {PoemRecord} from '../types/archive';
import {
  downloadArchiveExcel,
  downloadArchiveJson,
  downloadArchiveWord,
  downloadResearchReportWord,
  downloadUserGuideWord,
} from '../utils/exportGenerators';

interface ExportsAndDocsPanelProps {
  isOpen: boolean;
  onClose: () => void;
  userPoems: PoemRecord[];
}

export function ExportsAndDocsPanel({
  isOpen,
  onClose,
  userPoems,
}: ExportsAndDocsPanelProps) {
  const [busyAction, setBusyAction] = useState<string | null>(null);

  if (!isOpen) return null;

  const runAsyncDownload = async (key: string, fn: () => Promise<void>) => {
    setBusyAction(key);
    try {
      await fn();
    } finally {
      setBusyAction(null);
    }
  };

  return (
    <div
      role="dialog"
      aria-modal="true"
      aria-labelledby="exports-panel-title"
      className="fixed inset-0 z-50 flex items-center justify-center bg-black/75 p-4 backdrop-blur-sm"
      onClick={onClose}
    >
      <div
        className="flex max-h-[90dvh] w-full max-w-4xl flex-col overflow-hidden border border-[var(--border-strong)] bg-[var(--bg-canvas)] shadow-2xl"
        onClick={(e) => e.stopPropagation()}
      >
        <div className="flex items-center justify-between border-b border-[var(--border-hairline)] bg-[var(--bg-surface)] px-5 py-4">
          <div>
            <h2 id="exports-panel-title" className="font-poem text-2xl font-bold text-[var(--text-primary)]">
              ملفات التوثيق والمخرجات الرقمية
            </h2>
            <p className="text-xs text-[var(--text-muted)]">
              إعداد وتطوير: صادق الظاهري · تصدير فوري دون إنترنت بصيغ Word وExcel وJSON ({userPoems.length} إضافة محلية)
            </p>
          </div>
          <button
            type="button"
            onClick={onClose}
            aria-label="إغلاق"
            className="flex min-h-[36px] min-w-[36px] items-center justify-center border border-[var(--border-hairline)] text-[var(--text-secondary)] hover:text-[var(--text-primary)]"
          >
            <X className="h-4 w-4" />
          </button>
        </div>

        <div className="flex-1 space-y-6 overflow-y-auto p-5 sm:p-6">
          {/* Technical Transparency Banner about PWA vs APK */}
          <div className="flex items-start gap-3 border border-[var(--border-strong)] bg-[var(--bg-surface)] p-4 text-xs leading-relaxed text-[var(--text-secondary)]">
            <Info className="mt-0.5 h-4 w-4 shrink-0 text-[var(--accent-gold)]" />
            <div>
              <strong className="block text-[var(--text-primary)]">
                ملاحظة تقنية حول بناء ملف APK لأندرويد:
              </strong>
              بيئة الخادم الحالية لا تتضمن حزمة Java JDK أو Android SDK أو Gradle اللازمة لترجمة ملف APK مباشرة؛ لذلك بُني التطبيق كـ PWA كامل يعمل دون إنترنت على أندرويد مباشرة، ويمكنك تحويل رابط التطبيق المنشور إلى ملف APK رسمي خلال دقائق عبر خدمة PWABuilder أو أداة Bubblewrap / Capacitor على جهاز يحوي Android Studio.
            </div>
          </div>

          {/* Live Dynamic Exports */}
          <div>
            <h3 className="text-sm font-semibold text-[var(--accent-gold)]">
              تصدير القاعدة الحالية (Word · Excel · JSON)
            </h3>
            <div className="mt-3 grid gap-3 sm:grid-cols-3">
              <button
                type="button"
                disabled={busyAction !== null}
                onClick={() => runAsyncDownload('word', () => downloadArchiveWord(userPoems))}
                className="flex items-center justify-between border border-[var(--border-strong)] bg-[var(--bg-surface)] p-4 text-right transition-colors hover:border-[var(--accent-gold)]"
              >
                <div>
                  <span className="block text-sm font-semibold text-[var(--text-primary)]">
                    الأرشيف الشامل (Word)
                  </span>
                  <span className="mt-0.5 block text-xs text-[var(--text-muted)]">
                    {busyAction === 'word' ? 'جارٍ التوليد...' : 'ملف .docx منسق بالعربية'}
                  </span>
                </div>
                <FileText className="h-5 w-5 shrink-0 text-[var(--accent-gold)]" />
              </button>

              <button
                type="button"
                disabled={busyAction !== null}
                onClick={() => downloadArchiveExcel(userPoems)}
                className="flex items-center justify-between border border-[var(--border-strong)] bg-[var(--bg-surface)] p-4 text-right transition-colors hover:border-[var(--accent-gold)]"
              >
                <div>
                  <span className="block text-sm font-semibold text-[var(--text-primary)]">
                    الفهرس الإحصائي (Excel)
                  </span>
                  <span className="mt-0.5 block text-xs text-[var(--text-muted)]">
                    ملف .xlsx بأربع أوراق عمل
                  </span>
                </div>
                <FileSpreadsheet className="h-5 w-5 shrink-0 text-[var(--accent-gold)]" />
              </button>

              <button
                type="button"
                disabled={busyAction !== null}
                onClick={() => downloadArchiveJson(userPoems)}
                className="flex items-center justify-between border border-[var(--border-strong)] bg-[var(--bg-surface)] p-4 text-right transition-colors hover:border-[var(--accent-gold)]"
              >
                <div>
                  <span className="block text-sm font-semibold text-[var(--text-primary)]">
                    قاعدة البيانات (JSON)
                  </span>
                  <span className="mt-0.5 block text-xs text-[var(--text-muted)]">
                    هيكل بيانات كامل ومفهرس
                  </span>
                </div>
                <Download className="h-5 w-5 shrink-0 text-[var(--accent-gold)]" />
              </button>
            </div>
          </div>

          {/* Reports & User Guide */}
          <div>
            <h3 className="text-sm font-semibold text-[var(--accent-gold)]">
              التقرير البحثي ودليل الاستخدام
            </h3>
            <div className="mt-3 grid gap-3 sm:grid-cols-2">
              <button
                type="button"
                disabled={busyAction !== null}
                onClick={() => runAsyncDownload('report', downloadResearchReportWord)}
                className="flex items-center justify-between border border-[var(--border-hairline)] bg-[var(--bg-surface)] p-4 text-right transition-colors hover:border-[var(--border-strong)]"
              >
                <div>
                  <span className="block text-sm font-semibold text-[var(--text-primary)]">
                    التقرير البحثي ومنهجية التحقق (Word)
                  </span>
                  <span className="mt-0.5 block text-xs text-[var(--text-muted)]">
                    {busyAction === 'report'
                      ? 'جارٍ التوليد...'
                      : 'توثيق المصادر وفصل الروايات والتنبيهات'}
                  </span>
                </div>
                <Download className="h-4 w-4 shrink-0 text-[var(--accent-gold)]" />
              </button>

              <button
                type="button"
                disabled={busyAction !== null}
                onClick={() => runAsyncDownload('guide', downloadUserGuideWord)}
                className="flex items-center justify-between border border-[var(--border-hairline)] bg-[var(--bg-surface)] p-4 text-right transition-colors hover:border-[var(--border-strong)]"
              >
                <div>
                  <span className="block text-sm font-semibold text-[var(--text-primary)]">
                    دليل الاستخدام والتثبيت (Word)
                  </span>
                  <span className="mt-0.5 block text-xs text-[var(--text-muted)]">
                    {busyAction === 'guide'
                      ? 'جارٍ التوليد...'
                      : 'شرح البحث والقارئ والتشغيل دون إنترنت'}
                  </span>
                </div>
                <Download className="h-4 w-4 shrink-0 text-[var(--accent-gold)]" />
              </button>
            </div>

            <div className="mt-3 flex flex-wrap gap-3 text-xs text-[var(--text-muted)]">
              <span>النسخ الثابتة المرفقة في الخادم:</span>
              <a
                href="/exports/research_report.md"
                download
                className="text-[var(--accent-gold)] hover:underline"
              >
                research_report.md
              </a>
              <span>·</span>
              <a
                href="/exports/user_guide.md"
                download
                className="text-[var(--accent-gold)] hover:underline"
              >
                user_guide.md
              </a>
              <span>·</span>
              <a
                href="/exports/namari_archive_database.json"
                download
                className="text-[var(--accent-gold)] hover:underline"
              >
                namari_archive_database.json
              </a>
            </div>
          </div>

          {/* Research Audit Table */}
          <div>
            <h3 className="text-sm font-semibold text-[var(--accent-gold)]">
              سجل فحص المصادر والروابط ({RESEARCH_LOGS.length} مصدراً)
            </h3>
            <div className="mt-3 divide-y divide-[var(--border-hairline)] border border-[var(--border-hairline)] bg-[var(--bg-surface)]">
              {RESEARCH_LOGS.map((log) => (
                <div key={log.id} className="p-3.5 text-xs">
                  <div className="flex flex-wrap items-center justify-between gap-2">
                    <span className="font-semibold text-[var(--text-primary)]">{log.name}</span>
                    <span className="text-[var(--accent-gold)]">{log.accessStatus}</span>
                  </div>
                  <p className="mt-1 leading-relaxed text-[var(--text-secondary)]">
                    {log.findings}
                  </p>
                  <a
                    href={log.url}
                    target="_blank"
                    rel="noopener noreferrer"
                    dir="ltr"
                    className="mt-1 inline-flex items-center gap-1 text-[11px] text-[var(--text-muted)] hover:text-[var(--accent-gold)]"
                  >
                    <ExternalLink className="h-3 w-3" />
                    <span className="truncate max-w-md">{log.url}</span>
                  </a>
                </div>
              ))}
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
