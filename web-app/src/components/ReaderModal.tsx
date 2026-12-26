import { useEffect } from 'react';
import type { Surah } from '../data/quranData';
import { BookmarkIcon, CloseIcon, PlayIcon } from './Icons';

interface ReaderModalProps {
  surah: Surah;
  isBookmarked: boolean;
  onClose: () => void;
  onToggleBookmark: (surahNumber: number) => void;
  onListen: (surah: Surah) => void;
}

export function ReaderModal({
  surah,
  isBookmarked,
  onClose,
  onToggleBookmark,
  onListen,
}: ReaderModalProps) {
  useEffect(() => {
    const handleKeyDown = (e: KeyboardEvent) => {
      if (e.key === 'Escape') {
        onClose();
      }
    };
    window.addEventListener('keydown', handleKeyDown);
    return () => window.removeEventListener('keydown', handleKeyDown);
  }, [onClose]);

  return (
    <div
      id="reader-modal-backdrop"
      className="fixed inset-0 z-50 flex items-end justify-center bg-slate-950/50 p-0 backdrop-blur-sm sm:items-center sm:p-4"
      onClick={onClose}
    >
      <div
        id="reader-modal"
        role="dialog"
        aria-modal="true"
        aria-labelledby="reader-modal-title"
        className="w-full max-w-lg rounded-t-3xl border border-slate-200 bg-white p-6 shadow-2xl dark:border-white/10 dark:bg-[#12181E] sm:rounded-3xl"
        onClick={(e) => e.stopPropagation()}
      >
        <div className="mb-4 flex items-center justify-between gap-3">
          <div className="flex items-center gap-2.5">
            <span className="rounded-xl bg-[#10B981]/15 px-2.5 py-1 font-display text-xs font-bold text-[#047857] dark:text-emerald-300">
              Surah {surah.number}
            </span>
            <span className="text-xs font-medium text-slate-500 dark:text-[#94A3B8]">
              Page {surah.page} • {surah.revelation}
            </span>
          </div>
          <button
            id="btn-close-modal"
            type="button"
            onClick={onClose}
            aria-label="Close reader preview"
            className="cursor-pointer rounded-full bg-slate-100 p-1.5 text-slate-500 transition hover:bg-slate-200 dark:bg-white/10 dark:text-slate-300 dark:hover:bg-white/20"
          >
            <CloseIcon className="h-4 w-4" />
          </button>
        </div>

        <div className="mb-5 flex items-baseline justify-between gap-4 border-b border-slate-100 pb-4 dark:border-white/10">
          <h2
            id="reader-modal-title"
            className="font-display text-2xl font-bold text-slate-900 dark:text-[#F8FAFC]"
          >
            {surah.name}
          </h2>
          <span
            dir="rtl"
            lang="ar"
            className="font-arabic text-3xl font-bold text-[#047857] dark:text-[#10B981]"
          >
            {surah.arabic}
          </span>
        </div>

        {/* Opening Verse Preview */}
        <div className="rounded-2xl bg-slate-50 p-5 dark:bg-white/[0.04]">
          <p
            dir="rtl"
            lang="ar"
            className="font-arabic text-right text-2xl leading-[2.1] text-slate-900 dark:text-[#F8FAFC]"
          >
            {surah.previewArabic}
          </p>
          <p className="mt-4 text-sm leading-relaxed text-slate-600 dark:text-[#94A3B8]">
            {surah.previewEng}
          </p>
        </div>

        <div className="mt-5 flex items-center justify-between gap-3">
          <button
            id="btn-modal-bookmark"
            type="button"
            onClick={() => onToggleBookmark(surah.number)}
            aria-pressed={isBookmarked}
            className="inline-flex cursor-pointer items-center gap-2 rounded-2xl border border-slate-200 px-4 py-2.5 text-xs font-semibold text-slate-700 transition hover:bg-slate-50 dark:border-white/10 dark:text-[#F8FAFC] dark:hover:bg-white/5"
          >
            <BookmarkIcon
              filled={isBookmarked}
              className="h-4 w-4 text-[#10B981]"
            />
            <span>{isBookmarked ? 'Bookmarked' : 'Bookmark'}</span>
          </button>

          <button
            id="btn-modal-listen"
            type="button"
            onClick={() => onListen(surah)}
            className="inline-flex flex-1 cursor-pointer items-center justify-center gap-2 rounded-2xl bg-[#047857] px-4 py-2.5 text-xs font-bold text-white shadow-md shadow-emerald-900/20 transition hover:bg-[#059669]"
          >
            <PlayIcon className="h-3.5 w-3.5" />
            <span>Listen to Recitation</span>
          </button>
        </div>
      </div>
    </div>
  );
}
