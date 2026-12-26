import type { ActiveReading, RecentPage } from '../data/quranData';
import { ArrowRightIcon, FlameIcon, PauseIcon, PlayIcon } from './Icons';

interface BentoHeroProps {
  activeReading: ActiveReading;
  recentPages: RecentPage[];
  isPlaying: boolean;
  onSelectRecent: (recent: RecentPage) => void;
  onResume: () => void;
  onToggleAudio: () => void;
}

export function BentoHero({
  activeReading,
  recentPages,
  isPlaying,
  onSelectRecent,
  onResume,
  onToggleAudio,
}: BentoHeroProps) {
  return (
    <section
      aria-label="Reading overview"
      className="mb-6 grid grid-cols-1 gap-3 sm:grid-cols-3"
    >
      {/* Continue Reading Aurora Hero Card (2/3 width on tablet/desktop) */}
      <div className="relative min-w-0 overflow-hidden rounded-3xl bg-gradient-to-br from-[#064E3B] via-[#047857] to-[#0D9488] p-5 text-white shadow-xl shadow-emerald-900/15 sm:col-span-2 sm:p-6">
        {/* Subtle Glass Orbs */}
        <div
          className="pointer-events-none absolute -right-12 -top-12 h-44 w-44 rounded-full bg-emerald-300/20 blur-2xl"
          aria-hidden="true"
        />
        <div
          className="pointer-events-none absolute -bottom-14 left-10 h-36 w-36 rounded-full bg-teal-300/15 blur-2xl"
          aria-hidden="true"
        />

        <div className="relative flex items-start justify-between gap-3">
          <div className="min-w-0">
            <div className="mb-2 inline-flex items-center gap-1.5 rounded-full border border-white/15 bg-white/10 px-2.5 py-1 text-[11px] font-semibold uppercase tracking-wider text-emerald-100 backdrop-blur-md">
              <span className="h-1.5 w-1.5 animate-pulse rounded-full bg-emerald-300" />
              Continue Reading
            </div>
            <h2 className="truncate font-display text-2xl font-bold tracking-tight text-white sm:text-[26px]">
              {activeReading.heroTitle}
            </h2>
            <p className="mt-0.5 truncate text-xs font-medium text-emerald-100/85 sm:text-sm">
              {activeReading.detail}
            </p>
          </div>

          <button
            id="btn-hero-resume"
            type="button"
            onClick={onResume}
            className="inline-flex shrink-0 cursor-pointer items-center gap-1.5 rounded-full bg-white px-4 py-2 text-xs font-bold text-[#064E3B] shadow-md transition-transform hover:scale-[1.03] active:scale-95 sm:text-sm"
          >
            <span>Resume</span>
            <ArrowRightIcon className="h-3.5 w-3.5" />
          </button>
        </div>

        {/* Linear Progress Bar */}
        <div className="relative mt-4">
          <div className="mb-1.5 flex items-center justify-between text-[11px] font-medium text-emerald-100/85">
            <span>Page {activeReading.page}</span>
            <span>{activeReading.progress}% complete</span>
          </div>
          <div
            className="h-1.5 w-full overflow-hidden rounded-full bg-black/20"
            role="progressbar"
            aria-valuenow={activeReading.progress}
            aria-valuemin={0}
            aria-valuemax={100}
            aria-label="Reading progress"
          >
            <div
              className="h-full rounded-full bg-gradient-to-r from-emerald-200 to-white transition-all duration-500"
              style={{ width: `${activeReading.progress}%` }}
            />
          </div>
        </div>

        {/* Horizontally Scrollable Recent Pills */}
        <div className="relative mt-4 flex min-w-0 items-center gap-2 border-t border-white/15 pt-3.5">
          <span className="shrink-0 text-[11px] font-semibold uppercase tracking-wider text-emerald-100/75">
            Recent
          </span>
          <div className="no-scrollbar flex min-w-0 flex-1 items-center gap-1.5 overflow-x-auto pb-0.5">
            {recentPages.map((item) => {
              const isActive = activeReading.page === item.page;
              return (
                <button
                  key={item.page}
                  id={`btn-recent-page-${item.page}`}
                  type="button"
                  onClick={() => onSelectRecent(item)}
                  aria-pressed={isActive}
                  className={`shrink-0 cursor-pointer rounded-full px-3 py-1 text-xs font-semibold transition-all ${
                    isActive
                      ? 'bg-white text-[#064E3B] shadow-sm'
                      : 'bg-white/10 text-white/90 hover:bg-white/20'
                  }`}
                >
                  Page {item.page}
                </button>
              );
            })}
          </div>
        </div>
      </div>

      {/* Right Column: 2 Mini Bento Tiles (2-col on mobile, stacked on sm+) */}
      <div className="grid min-w-0 grid-cols-2 gap-3 sm:grid-cols-1">
        {/* Daily Reading Goal Tile */}
        <div className="flex min-w-0 flex-col justify-between rounded-3xl border border-slate-200/80 bg-white p-3.5 shadow-sm dark:border-white/[0.08] dark:bg-[#12181E] sm:p-4">
          <div className="flex items-center justify-between gap-2">
            <span className="inline-flex shrink-0 items-center gap-1 rounded-full bg-amber-500/10 px-2.5 py-0.5 text-[11px] font-bold text-amber-600 dark:text-amber-400">
              <FlameIcon className="h-3 w-3" /> 7d streak
            </span>
            <span className="text-[11px] font-semibold text-slate-400 dark:text-[#94A3B8]">
              80%
            </span>
          </div>
          <div className="mt-3">
            <p className="font-display text-lg font-bold text-slate-900 dark:text-[#F8FAFC]">
              12{' '}
              <span className="text-xs font-medium text-slate-400 dark:text-[#94A3B8]">
                / 15 min
              </span>
            </p>
            <p className="text-[11px] font-medium text-slate-500 dark:text-[#94A3B8]">
              Daily reading goal
            </p>
            <div className="mt-2 h-1 w-full overflow-hidden rounded-full bg-slate-100 dark:bg-white/[0.08]">
              <div className="h-full w-4/5 rounded-full bg-gradient-to-r from-[#047857] to-[#10B981]" />
            </div>
          </div>
        </div>

        {/* Interactive Quick Audio Tile */}
        <button
          id="btn-quick-audio"
          type="button"
          onClick={onToggleAudio}
          aria-pressed={isPlaying}
          aria-label={
            isPlaying
              ? `Pause recitation of ${activeReading.surahName}`
              : `Play recitation of ${activeReading.surahName}`
          }
          className="group flex min-w-0 cursor-pointer flex-col justify-between rounded-3xl border border-slate-200/80 bg-white p-3.5 text-left shadow-sm transition-all hover:border-[#10B981]/40 dark:border-white/[0.08] dark:bg-[#12181E] sm:p-4"
        >
          <div className="flex w-full items-center justify-between gap-2">
            <div
              className={`flex h-8 w-8 shrink-0 items-center justify-center rounded-full transition-colors ${
                isPlaying
                  ? 'bg-[#10B981] text-white'
                  : 'bg-[#10B981]/10 text-[#047857] group-hover:bg-[#10B981] group-hover:text-white dark:text-[#10B981]'
              }`}
            >
              {isPlaying ? (
                <PauseIcon className="h-3.5 w-3.5" />
              ) : (
                <PlayIcon className="ml-0.5 h-3.5 w-3.5" />
              )}
            </div>

            {/* Animated CSS Equalizer Bars */}
            <div className="flex h-4 items-end gap-0.5" aria-hidden="true">
              <span
                className={`w-1 rounded-full bg-[#10B981] transition-all ${
                  isPlaying ? 'eq-1 h-4' : 'h-1.5 opacity-40'
                }`}
              />
              <span
                className={`w-1 rounded-full bg-[#10B981] transition-all ${
                  isPlaying ? 'eq-2 h-4' : 'h-2.5 opacity-40'
                }`}
              />
              <span
                className={`w-1 rounded-full bg-[#10B981] transition-all ${
                  isPlaying ? 'eq-3 h-4' : 'h-1.5 opacity-40'
                }`}
              />
            </div>
          </div>

          <div className="mt-3 min-w-0 w-full">
            <p className="truncate font-display text-sm font-bold text-slate-900 dark:text-[#F8FAFC]">
              {activeReading.surahName}
            </p>
            <p className="truncate text-[11px] font-medium text-slate-500 dark:text-[#94A3B8]">
              {isPlaying ? 'Reciting • Alafasy' : 'Tap to listen'}
            </p>
          </div>
        </button>
      </div>
    </section>
  );
}
