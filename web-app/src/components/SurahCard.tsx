import type { KeyboardEvent, MouseEvent } from 'react';
import type { Surah } from '../data/quranData';
import { BookmarkIcon } from './Icons';

interface SurahCardProps {
  surah: Surah;
  isCurrent: boolean;
  isBookmarked: boolean;
  onOpen: (surah: Surah) => void;
  onToggleBookmark: (surahNumber: number, e: MouseEvent<HTMLButtonElement>) => void;
}

export function SurahCard({
  surah,
  isCurrent,
  isBookmarked,
  onOpen,
  onToggleBookmark,
}: SurahCardProps) {
  const handleKeyDown = (e: KeyboardEvent<HTMLDivElement>) => {
    if (e.key === 'Enter' || e.key === ' ') {
      e.preventDefault();
      onOpen(surah);
    }
  };

  return (
    <div
      id={`surah-card-${surah.number}`}
      role="button"
      tabIndex={0}
      onClick={() => onOpen(surah)}
      onKeyDown={handleKeyDown}
      className={`group flex min-w-0 cursor-pointer items-center justify-between gap-3 rounded-2xl border p-3.5 transition-all duration-200 hover:-translate-y-0.5 active:scale-[0.99] sm:p-4 ${
        isCurrent
          ? 'border-[#10B981]/40 bg-emerald-50/60 shadow-sm dark:border-[#10B981]/30 dark:bg-[#10B981]/[0.07]'
          : 'border-slate-200/80 bg-white shadow-sm hover:border-[#10B981]/30 hover:shadow-md dark:border-white/[0.08] dark:bg-[#12181E] dark:hover:border-[#10B981]/30'
      }`}
    >
      {/* Left: Squircle Number + Name + Clean Meta */}
      <div className="flex min-w-0 items-center gap-3.5">
        <div
          className={`flex h-11 w-11 shrink-0 items-center justify-center rounded-2xl font-display text-sm font-bold transition-colors ${
            isCurrent
              ? 'bg-[#10B981] text-white shadow-sm shadow-emerald-500/30'
              : 'bg-slate-100 text-slate-700 group-hover:bg-[#10B981]/15 group-hover:text-[#047857] dark:bg-white/[0.06] dark:text-[#F8FAFC] dark:group-hover:bg-[#10B981]/20 dark:group-hover:text-emerald-300'
          }`}
        >
          {String(surah.number).padStart(2, '0')}
        </div>

        <div className="min-w-0">
          <h3 className="truncate font-display text-[15px] font-bold tracking-tight text-slate-900 group-hover:text-[#047857] dark:text-[#F8FAFC] dark:group-hover:text-[#10B981]">
            {surah.name}
          </h3>
          <div className="mt-0.5 flex items-center gap-1.5 text-xs font-medium text-slate-500 dark:text-[#94A3B8]">
            <span>{surah.revelation}</span>
            <span className="text-slate-300 dark:text-slate-600">•</span>
            <span>{surah.ayahs} Ayahs</span>
          </div>
        </div>
      </div>

      {/* Right: Crisp RTL Arabic + Page Number + Bookmark Toggle */}
      <div className="flex shrink-0 items-center gap-2.5">
        <div className="text-right">
          <div
            dir="rtl"
            lang="ar"
            className="font-arabic text-xl font-semibold leading-tight text-slate-900 dark:text-[#F8FAFC] sm:text-[22px]"
          >
            {surah.arabic}
          </div>
          <span className="mt-0.5 inline-block text-[11px] font-medium text-slate-400 dark:text-[#94A3B8]">
            Page {surah.page}
          </span>
        </div>

        <button
          id={`btn-bookmark-${surah.number}`}
          type="button"
          onClick={(e) => onToggleBookmark(surah.number, e)}
          aria-label={
            isBookmarked
              ? `Remove bookmark for ${surah.name}`
              : `Bookmark ${surah.name}`
          }
          aria-pressed={isBookmarked}
          className={`flex h-7 w-7 cursor-pointer items-center justify-center rounded-full transition-colors ${
            isBookmarked
              ? 'bg-[#10B981]/15 text-[#047857] dark:text-[#10B981]'
              : 'text-slate-300 opacity-75 hover:bg-slate-100 hover:text-slate-600 group-hover:opacity-100 dark:text-slate-600 dark:hover:bg-white/10 dark:hover:text-slate-300'
          }`}
        >
          <BookmarkIcon filled={isBookmarked} className="h-3.5 w-3.5" />
        </button>
      </div>
    </div>
  );
}
