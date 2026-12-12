import {Plus, X} from 'lucide-react';
import {useState, type FormEvent} from 'react';
import type {PoemCategory, PoemRecord, VerificationStatus} from '../types/archive';

interface AddPoemModalProps {
  isOpen: boolean;
  onClose: () => void;
  onAddPoem: (poem: PoemRecord) => void;
}

const CATEGORIES: PoemCategory[] = [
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

const VERIFICATION_STATUSES: VerificationStatus[] = [
  'موثقة من مصدر أصلي',
  'منشورة في مصدر موثوق',
  'تحتاج إلى مقارنة نسخ',
  'نسبة غير مؤكدة',
  'عنوان أو مطلع يحتاج إلى تحقق',
];

export function AddPoemModal({isOpen, onClose, onAddPoem}: AddPoemModalProps) {
  const [title, setTitle] = useState('');
  const [openingVerse, setOpeningVerse] = useState('');
  const [versesText, setVersesText] = useState('');
  const [category, setCategory] = useState<PoemCategory>('الشعر الشعبي');
  const [diwan, setDiwan] = useState('جهاد القوافي: مجموعات شعرية');
  const [diwanPage, setDiwanPage] = useState('غير متوفر رقمياً');
  const [sourceName, setSourceName] = useState('');
  const [sourceUrl, setSourceUrl] = useState('');
  const [publishedDate, setPublishedDate] = useState('');
  const [verificationStatus, setVerificationStatus] =
    useState<VerificationStatus>('تحتاج إلى مقارنة نسخ');
  const [variantNotes, setVariantNotes] = useState('');

  if (!isOpen) return null;

  const handleSubmit = (e: FormEvent) => {
    e.preventDefault();
    if (!title.trim() || !openingVerse.trim()) return;

    const verses = versesText
      .split('\n')
      .map((line) => line.trim())
      .filter(Boolean);

    const newPoem: PoemRecord = {
      id: `user-poem-${Date.now()}`,
      title: title.trim(),
      openingVerse: openingVerse.trim(),
      verses,
      fullTextAvailable: verses.length > 0,
      fullTextNote:
        verses.length === 0 ? 'مُضافة محلياً من المستخدم كمطلع ومرجع توثيقي.' : undefined,
      diwan: diwan.trim() || 'إضافة بحثية محلية',
      diwanPage: diwanPage.trim() || 'غير محدد',
      category,
      sourceName: sourceName.trim() || 'توثيق المستخدم المحلي',
      sourceUrl: sourceUrl.trim() || '#',
      publishedDate: publishedDate.trim() || 'غير محدد',
      verificationStatus,
      variantNotes:
        variantNotes.trim() ||
        'أُضيفت هذه المادة محلياً عبر نافذة الإضافة البحثية وتخضع للمراجعة.',
      isUserAdded: true,
    };

    onAddPoem(newPoem);
    setTitle('');
    setOpeningVerse('');
    setVersesText('');
    setSourceName('');
    setSourceUrl('');
    setPublishedDate('');
    setVariantNotes('');
    onClose();
  };

  return (
    <div
      role="dialog"
      aria-modal="true"
      aria-labelledby="add-poem-title"
      className="fixed inset-0 z-50 flex items-center justify-center bg-black/75 p-4 backdrop-blur-sm"
      onClick={onClose}
    >
      <div
        className="flex max-h-[90dvh] w-full max-w-2xl flex-col overflow-hidden border border-[var(--border-strong)] bg-[var(--bg-canvas)] shadow-2xl"
        onClick={(e) => e.stopPropagation()}
      >
        <div className="flex items-center justify-between border-b border-[var(--border-hairline)] bg-[var(--bg-surface)] px-5 py-4">
          <div>
            <h2 id="add-poem-title" className="font-poem text-2xl font-bold text-[var(--text-primary)]">
              إضافة عمل أو رواية توثيقية
            </h2>
            <p className="text-xs text-[var(--text-muted)]">
              تُحفظ الإضافات محلياً في جهازك وتُضمّن تلقائياً عند تصدير ملفات Word وExcel وJSON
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

        <form onSubmit={handleSubmit} className="flex-1 space-y-4 overflow-y-auto p-5">
          <div className="grid gap-4 sm:grid-cols-2">
            <div>
              <label className="mb-1.5 block text-xs font-medium text-[var(--text-secondary)]">
                العنوان الأصلي المنشور *
              </label>
              <input
                type="text"
                required
                value={title}
                onChange={(e) => setTitle(e.target.value)}
                placeholder="مثال: قصيدة أو زامل جديد"
                className="w-full border border-[var(--border-hairline)] bg-[var(--bg-surface)] px-3 py-2 text-sm text-[var(--text-primary)]"
              />
            </div>

            <div>
              <label className="mb-1.5 block text-xs font-medium text-[var(--text-secondary)]">
                التصنيف *
              </label>
              <select
                value={category}
                onChange={(e) => setCategory(e.target.value as PoemCategory)}
                className="w-full border border-[var(--border-hairline)] bg-[var(--bg-surface)] px-3 py-2 text-sm text-[var(--text-primary)]"
              >
                {CATEGORIES.map((cat) => (
                  <option key={cat} value={cat}>
                    {cat}
                  </option>
                ))}
              </select>
            </div>
          </div>

          <div>
            <label className="mb-1.5 block text-xs font-medium text-[var(--text-secondary)]">
              مطلع القصيدة *
            </label>
            <input
              type="text"
              required
              value={openingVerse}
              onChange={(e) => setOpeningVerse(e.target.value)}
              placeholder="اكتب البيت الأول أو الشطرين مفصولين بـ —"
              className="w-full border border-[var(--border-hairline)] bg-[var(--bg-surface)] px-3 py-2 text-sm text-[var(--text-primary)]"
            />
          </div>

          <div>
            <label className="mb-1.5 block text-xs font-medium text-[var(--text-secondary)]">
              نص الأبيات (كل بيت في سطر، ويمكن تركه فارغاً للتوثيق المرجعي فقط)
            </label>
            <textarea
              rows={5}
              value={versesText}
              onChange={(e) => setVersesText(e.target.value)}
              placeholder={'الصدر الأول — العجز الأول\nالصدر الثاني — العجز الثاني'}
              className="w-full border border-[var(--border-hairline)] bg-[var(--bg-surface)] px-3 py-2 font-poem text-base leading-relaxed text-[var(--text-primary)]"
            />
          </div>

          <div className="grid gap-4 sm:grid-cols-3">
            <div>
              <label className="mb-1.5 block text-xs font-medium text-[var(--text-secondary)]">
                الديوان أو المجموعة
              </label>
              <input
                type="text"
                value={diwan}
                onChange={(e) => setDiwan(e.target.value)}
                className="w-full border border-[var(--border-hairline)] bg-[var(--bg-surface)] px-3 py-2 text-sm text-[var(--text-primary)]"
              />
            </div>

            <div>
              <label className="mb-1.5 block text-xs font-medium text-[var(--text-secondary)]">
                رقم الصفحة
              </label>
              <input
                type="text"
                value={diwanPage}
                onChange={(e) => setDiwanPage(e.target.value)}
                className="w-full border border-[var(--border-hairline)] bg-[var(--bg-surface)] px-3 py-2 text-sm text-[var(--text-primary)]"
              />
            </div>

            <div>
              <label className="mb-1.5 block text-xs font-medium text-[var(--text-secondary)]">
                حالة التحقق
              </label>
              <select
                value={verificationStatus}
                onChange={(e) => setVerificationStatus(e.target.value as VerificationStatus)}
                className="w-full border border-[var(--border-hairline)] bg-[var(--bg-surface)] px-3 py-2 text-sm text-[var(--text-primary)]"
              >
                {VERIFICATION_STATUSES.map((st) => (
                  <option key={st} value={st}>
                    {st}
                  </option>
                ))}
              </select>
            </div>
          </div>

          <div className="grid gap-4 sm:grid-cols-3">
            <div>
              <label className="mb-1.5 block text-xs font-medium text-[var(--text-secondary)]">
                المصدر الأصلي
              </label>
              <input
                type="text"
                value={sourceName}
                onChange={(e) => setSourceName(e.target.value)}
                placeholder="مثال: ذمار نيوز / ديوان مطبوع"
                className="w-full border border-[var(--border-hairline)] bg-[var(--bg-surface)] px-3 py-2 text-sm text-[var(--text-primary)]"
              />
            </div>

            <div>
              <label className="mb-1.5 block text-xs font-medium text-[var(--text-secondary)]">
                رابط المصدر
              </label>
              <input
                type="url"
                value={sourceUrl}
                onChange={(e) => setSourceUrl(e.target.value)}
                placeholder="https://..."
                dir="ltr"
                className="w-full border border-[var(--border-hairline)] bg-[var(--bg-surface)] px-3 py-2 text-sm text-[var(--text-primary)]"
              />
            </div>

            <div>
              <label className="mb-1.5 block text-xs font-medium text-[var(--text-secondary)]">
                تاريخ النشر
              </label>
              <input
                type="text"
                value={publishedDate}
                onChange={(e) => setPublishedDate(e.target.value)}
                placeholder="مثال: 2005م"
                className="w-full border border-[var(--border-hairline)] bg-[var(--bg-surface)] px-3 py-2 text-sm text-[var(--text-primary)]"
              />
            </div>
          </div>

          <div>
            <label className="mb-1.5 block text-xs font-medium text-[var(--text-secondary)]">
              ملاحظات اختلاف الروايات والتوثيق
            </label>
            <textarea
              rows={2}
              value={variantNotes}
              onChange={(e) => setVariantNotes(e.target.value)}
              placeholder="سجّل أي اختلاف في الألفاظ أو الترتيب بين المصادر"
              className="w-full border border-[var(--border-hairline)] bg-[var(--bg-surface)] px-3 py-2 text-sm text-[var(--text-primary)]"
            />
          </div>

          <div className="flex items-center justify-end gap-3 border-t border-[var(--border-hairline)] pt-4">
            <button
              type="button"
              onClick={onClose}
              className="min-h-[40px] border border-[var(--border-hairline)] px-4 text-xs text-[var(--text-secondary)] hover:text-[var(--text-primary)]"
            >
              إلغاء
            </button>
            <button
              type="submit"
              className="inline-flex min-h-[40px] items-center gap-1.5 bg-[var(--accent-gold)] px-5 text-xs font-semibold text-[var(--accent-gold-ink)] transition-opacity hover:opacity-90"
            >
              <Plus className="h-4 w-4" />
              <span>حفظ في الأرشيف المحلي</span>
            </button>
          </div>
        </form>
      </div>
    </div>
  );
}
