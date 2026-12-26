import { useEffect, useRef, type FormEvent } from 'react';
import {
  BookIcon,
  CloseIcon,
  CompassIcon,
  MoonIcon,
  SearchIcon,
  SunIcon,
} from './Icons';

interface TopBarProps {
  darkMode: boolean;
  onToggleDarkMode: () => void;
  searchOpen: boolean;
  onToggleSearch: () => void;
  searchQuery: string;
  onSearchChange: (value: string) => void;
  jumpOpen: boolean;
  onToggleJump: () => void;
  jumpPage: string;
  onJumpPageChange: (value: string) => void;
  onJumpSubmit: (e: FormEvent<HTMLFormElement>) => void;
  onClosePanels: () => void;
}

export function TopBar({
  darkMode,
  onToggleDarkMode,
  searchOpen,
  onToggleSearch,
  searchQuery,
  onSearchChange,
  jumpOpen,
  onToggleJump,
  jumpPage,
  onJumpPageChange,
  onJumpSubmit,
  onClosePanels,
}: TopBarProps) {
  const searchInputRef = useRef<HTMLInputElement | null>(null);
  const jumpInputRef = useRef<HTMLInputElement | null>(null);

  useEffect(() => {
    if (searchOpen) {
      searchInputRef.current?.focus();
    }
  }, [searchOpen]);

  useEffect(() => {
    if (jumpOpen) {
      jumpInputRef.current?.focus();
    }
  }, [jumpOpen]);

  useEffect(() => {
    if (!searchOpen && !jumpOpen) return;
    const handleKeyDown = (e: KeyboardEvent) => {
      if (e.key === 'Escape') {
        onClosePanels();
      }
    };
    window.addEventListener('keydown', handleKeyDown);
    return () => window.removeEventListener('keydown', handleKeyDown);
  }, [searchOpen, jumpOpen, onClosePanels]);

  return (
    <header className="sticky top-0 z-30 border-b border-slate-200/70 bg-[#F5F7F8]/80 backdrop-blur-xl dark:border-white/[0.06] dark:bg-[#090D10]/80">
      <div className="mx-auto max-w-3xl px-4 sm:px-6">
        <div className="flex h-16 items-center justify-between gap-3">
          {/* Brand Wordmark */}
          <div className="flex items-center gap-2.5">
            <div className="flex h-9 w-9 shrink-0 items-center justify-center rounded-xl bg-gradient-to-br from-[#10B981] to-[#0D9488] text-white shadow-md shadow-emerald-500/20">
              <BookIcon className="h-4 w-4" strokeWidth={2.2} />
            </div>
            <h1 className="font-display text-xl font-bold tracking-tight text-slate-900 dark:text-[#F8FAFC]">
              Quran
            </h1>
          </div>

          {/* Action Pill Cluster */}
          <div className="flex items-center gap-1.5 rounded-full border border-slate-200/80 bg-white/90 p-1 shadow-sm dark:border-white/10 dark:bg-[#12181E]">
            <button
              id="btn-toggle-search"
              type="button"
              onClick={onToggleSearch}
              aria-label={searchOpen ? 'Close search' : 'Search Surahs'}
              aria-expanded={searchOpen}
              className={`flex h-8 w-8 cursor-pointer items-center justify-center rounded-full transition-all ${
                searchOpen
                  ? 'bg-[#10B981] text-white shadow-sm'
                  : 'text-slate-600 hover:bg-slate-100 dark:text-slate-300 dark:hover:bg-white/10'
              }`}
            >
              {searchOpen ? (
                <CloseIcon className="h-4 w-4" />
              ) : (
                <SearchIcon className="h-4 w-4" />
              )}
            </button>

            <button
              id="btn-toggle-jump"
              type="button"
              onClick={onToggleJump}
              aria-label={jumpOpen ? 'Close jump to page' : 'Jump to page'}
              aria-expanded={jumpOpen}
              className={`flex h-8 w-8 cursor-pointer items-center justify-center rounded-full transition-all ${
                jumpOpen
                  ? 'bg-[#10B981] text-white shadow-sm'
                  : 'text-slate-600 hover:bg-slate-100 dark:text-slate-300 dark:hover:bg-white/10'
              }`}
            >
              <CompassIcon className="h-4 w-4" />
            </button>

            <div className="h-4 w-px bg-slate-200 dark:bg-white/10" aria-hidden="true" />

            <button
              id="btn-toggle-theme"
              type="button"
              onClick={onToggleDarkMode}
              aria-label={darkMode ? 'Switch to light mode' : 'Switch to dark mode'}
              aria-pressed={darkMode}
              className="flex h-8 w-8 cursor-pointer items-center justify-center rounded-full text-slate-600 transition-all hover:bg-slate-100 dark:text-amber-300 dark:hover:bg-white/10"
            >
              {darkMode ? (
                <SunIcon className="h-4 w-4" />
              ) : (
                <MoonIcon className="h-4 w-4" />
              )}
            </button>
          </div>
        </div>

        {/* Expandable Search Bar */}
        {searchOpen && (
          <div className="pb-3.5 pt-1">
            <div className="relative flex items-center">
              <SearchIcon className="pointer-events-none absolute left-3.5 h-4 w-4 text-slate-400" />
              <input
                ref={searchInputRef}
                id="surah-search-input"
                type="text"
                value={searchQuery}
                onChange={(e) => onSearchChange(e.target.value)}
                placeholder="Search Surah, number, or page..."
                aria-label="Search Surah, number, or page"
                className="w-full rounded-2xl border border-slate-200 bg-white py-2.5 pl-10 pr-9 text-sm text-slate-900 placeholder-slate-400 shadow-sm outline-none transition focus:border-[#10B981] focus:ring-2 focus:ring-[#10B981]/20 dark:border-white/10 dark:bg-[#12181E] dark:text-[#F8FAFC] dark:placeholder-slate-500"
              />
              {searchQuery && (
                <button
                  id="btn-clear-search"
                  type="button"
                  onClick={() => onSearchChange('')}
                  aria-label="Clear search query"
                  className="absolute right-2.5 cursor-pointer rounded-full p-1 text-slate-400 transition hover:bg-slate-100 hover:text-slate-600 dark:hover:bg-white/10 dark:hover:text-slate-200"
                >
                  <CloseIcon className="h-3.5 w-3.5" />
                </button>
              )}
            </div>
          </div>
        )}

        {/* Expandable Quick Jump-to-Page Form */}
        {jumpOpen && (
          <form onSubmit={onJumpSubmit} className="pb-3.5 pt-1">
            <div className="flex items-center gap-2">
              <input
                ref={jumpInputRef}
                id="jump-page-input"
                type="number"
                min={1}
                max={604}
                inputMode="numeric"
                value={jumpPage}
                onChange={(e) => onJumpPageChange(e.target.value)}
                placeholder="Enter page number (1–604)..."
                aria-label="Page number from 1 to 604"
                className="min-w-0 flex-1 rounded-2xl border border-slate-200 bg-white px-4 py-2.5 text-sm text-slate-900 placeholder-slate-400 shadow-sm outline-none transition focus:border-[#10B981] focus:ring-2 focus:ring-[#10B981]/20 dark:border-white/10 dark:bg-[#12181E] dark:text-[#F8FAFC] dark:placeholder-slate-500"
              />
              <button
                id="btn-jump-go"
                type="submit"
                className="shrink-0 cursor-pointer rounded-2xl bg-[#047857] px-5 py-2.5 text-sm font-semibold text-white shadow-sm transition-colors hover:bg-[#059669]"
              >
                Go
              </button>
            </div>
          </form>
        )}
      </div>
    </header>
  );
}
