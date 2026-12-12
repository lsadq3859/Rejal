import {BookOpen, Heart, Headphones, Video} from 'lucide-react';
import type {PoemRecord} from '../types/archive';

interface PoemCardProps {
  poem: PoemRecord;
  isFavorite: boolean;
  isLastRead?: boolean;
  onToggleFavorite: (id: string) => void;
  onOpenPoem: (poem: PoemRecord) => void;
}

export function PoemCard({
  poem,
  isFavorite,
  isLastRead,
  onToggleFavorite,
  onOpenPoem,
}: PoemCardProps) {
  return (
    <article className="group flex flex-col justify-between border border-[var(--border-hairline)] bg-[var(--bg-surface)] p-5 transition-colors hover:border-[var(--border-strong)]">
      <div>
        {/* Unboxed micro-typography metadata line (Zero-pill discipline) */}
        <div className="flex flex-wrap items-center justify-between gap-2 text-xs text-[var(--text-muted)]">
          <div className="flex flex-wrap items-center gap-x-2 gap-y-1">
            <span className="font-medium text-[var(--accent-gold)]">{poem.category}</span>
            <span>·</span>
            <span>{poem.verificationStatus}</span>
            {poem.isUserAdded && (
              <>
                <span>·</span>
                <span className="text-[var(--text-primary)]">إضافة محلية</span>
              </>
            )}
          </div>

          <button
            type="button"
            onClick={(e) => {
              e.stopPropagation();
              onToggleFavorite(poem.id);
            }}
            aria-label={isFavorite ? 'إزالة من المفضلة' : 'إضافة إلى المفضلة'}
            className={`inline-flex min-h-[36px] min-w-[36px] items-center justify-center transition-colors ${
              isFavorite
                ? 'text-[var(--accent-gold)]'
                : 'text-[var(--text-muted)] hover:text-[var(--accent-gold)]'
            }`}
          >
            <Heart className={`h-4 w-4 ${isFavorite ? 'fill-current' : ''}`} />
          </button>
        </div>

        <h3 className="mt-2 font-poem text-2xl font-bold leading-snug text-[var(--text-primary)] group-hover:text-[var(--accent-gold)]">
          <button
            type="button"
            onClick={() => onOpenPoem(poem)}
            className="text-right transition-colors"
          >
            {poem.title}
          </button>
        </h3>

        <p className="mt-2.5 font-poem text-lg leading-relaxed text-[var(--text-secondary)]">
          «{poem.openingVerse}»
        </p>
      </div>

      <div className="mt-5 flex flex-wrap items-center justify-between gap-3 border-t border-[var(--border-hairline)] pt-3.5 text-xs">
        <div className="flex flex-wrap items-center gap-x-2 gap-y-1 text-[var(--text-muted)]">
          <span>{poem.diwan}</span>
          {poem.publishedDate && poem.publishedDate !== 'غير محدد' && (
            <>
              <span>·</span>
              <span className="tabular-nums">{poem.publishedDate}</span>
            </>
          )}
          {poem.localAudioPath && (
            <span className="inline-flex items-center gap-1 text-[var(--accent-gold)]" title="يتضمن تسجيلاً صوتياً محلياً">
              · <Headphones className="h-3.5 w-3.5" />
            </span>
          )}
          {poem.localVideoPath && (
            <span className="inline-flex items-center gap-1 text-[var(--accent-gold)]" title="يتضمن مادة مرئية محلية">
              · <Video className="h-3.5 w-3.5" />
            </span>
          )}
        </div>

        <button
          type="button"
          onClick={() => onOpenPoem(poem)}
          className="inline-flex min-h-[36px] items-center gap-1.5 font-medium text-[var(--accent-gold)] transition-opacity hover:opacity-80 whitespace-nowrap shrink-0"
        >
          <BookOpen className="h-3.5 w-3.5" />
          <span>{isLastRead ? 'متابعة القراءة' : poem.fullTextAvailable ? 'قراءة النص' : 'بيانات التوثيق'}</span>
        </button>
      </div>
    </article>
  );
}
