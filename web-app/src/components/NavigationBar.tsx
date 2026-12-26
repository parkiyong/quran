import type { RevelationFilter, TabId } from '../data/quranData';

interface NavigationBarProps {
  activeTab: TabId;
  onTabChange: (tab: TabId) => void;
  bookmarksCount: number;
  revFilter: RevelationFilter;
  onRevFilterChange: (filter: RevelationFilter) => void;
}

const FILTER_OPTIONS: RevelationFilter[] = ['All', 'Makki', 'Madani'];

export function NavigationBar({
  activeTab,
  onTabChange,
  bookmarksCount,
  revFilter,
  onRevFilterChange,
}: NavigationBarProps) {
  const tabs: { id: TabId; label: string }[] = [
    { id: 'surahs', label: 'Surahs' },
    { id: 'juz', label: "Juz'" },
    { id: 'bookmarks', label: `Saved (${bookmarksCount})` },
  ];

  return (
    <div className="mb-4 flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
      {/* Modern Pill Tabs */}
      <div
        role="tablist"
        aria-label="Browse Quran sections"
        className="inline-grid grid-cols-3 rounded-2xl border border-slate-200/80 bg-white p-1 shadow-sm dark:border-white/[0.08] dark:bg-[#12181E]"
      >
        {tabs.map((tab) => {
          const isActive = activeTab === tab.id;
          return (
            <button
              key={tab.id}
              id={`tab-${tab.id}`}
              type="button"
              role="tab"
              aria-selected={isActive}
              onClick={() => onTabChange(tab.id)}
              className={`cursor-pointer whitespace-nowrap rounded-xl px-4 py-1.5 text-xs font-semibold transition-all sm:text-sm ${
                isActive
                  ? 'bg-slate-900 text-white shadow-sm dark:bg-[#10B981] dark:text-slate-950'
                  : 'text-slate-500 hover:text-slate-900 dark:text-[#94A3B8] dark:hover:text-[#F8FAFC]'
              }`}
            >
              {tab.label}
            </button>
          );
        })}
      </div>

      {/* Revelation Filter Chips (Surahs tab only) */}
      {activeTab === 'surahs' && (
        <div
          className="flex items-center gap-1.5"
          role="group"
          aria-label="Filter Surahs by revelation place"
        >
          {FILTER_OPTIONS.map((option) => {
            const isActive = revFilter === option;
            return (
              <button
                key={option}
                id={`filter-${option.toLowerCase()}`}
                type="button"
                aria-pressed={isActive}
                onClick={() => onRevFilterChange(option)}
                className={`cursor-pointer rounded-full px-3 py-1 text-xs font-semibold transition-all ${
                  isActive
                    ? 'bg-[#10B981]/15 text-[#047857] ring-1 ring-[#10B981]/30 dark:bg-[#10B981]/20 dark:text-emerald-300'
                    : 'bg-white/70 text-slate-500 hover:bg-white hover:text-slate-800 dark:bg-white/5 dark:text-[#94A3B8] dark:hover:bg-white/10 dark:hover:text-[#F8FAFC]'
                }`}
              >
                {option}
              </button>
            );
          })}
        </div>
      )}
    </div>
  );
}
