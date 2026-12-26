import type { JuzItem } from '../data/quranData';

interface JuzCardProps {
  juz: JuzItem;
  isCurrent: boolean;
  onSelect: (juz: JuzItem) => void;
}

export function JuzCard({ juz, isCurrent, onSelect }: JuzCardProps) {
  return (
    <button
      id={`juz-card-${juz.number}`}
      type="button"
      onClick={() => onSelect(juz)}
      className={`group flex min-w-0 cursor-pointer items-center justify-between gap-3 rounded-2xl border p-4 text-left shadow-sm transition-all duration-200 hover:-translate-y-0.5 active:scale-[0.99] ${
        isCurrent
          ? 'border-[#10B981]/40 bg-emerald-50/60 dark:border-[#10B981]/30 dark:bg-[#10B981]/[0.07]'
          : 'border-slate-200/80 bg-white hover:border-[#10B981]/30 hover:shadow-md dark:border-white/[0.08] dark:bg-[#12181E] dark:hover:border-[#10B981]/30'
      }`}
    >
      <div className="flex min-w-0 items-center gap-3.5">
        <div
          className={`flex h-11 w-11 shrink-0 items-center justify-center rounded-2xl font-display text-sm font-bold transition-colors ${
            isCurrent
              ? 'bg-[#10B981] text-white shadow-sm shadow-emerald-500/30'
              : 'bg-slate-100 text-slate-700 group-hover:bg-[#10B981]/15 group-hover:text-[#047857] dark:bg-white/[0.06] dark:text-[#F8FAFC] dark:group-hover:bg-[#10B981]/20 dark:group-hover:text-emerald-300'
          }`}
        >
          {String(juz.number).padStart(2, '0')}
        </div>
        <div className="min-w-0">
          <h3 className="truncate font-display text-[15px] font-bold tracking-tight text-slate-900 group-hover:text-[#047857] dark:text-[#F8FAFC] dark:group-hover:text-[#10B981]">
            Juz&apos; {juz.number} — {juz.name}
          </h3>
          <p className="mt-0.5 truncate text-xs font-medium text-slate-500 dark:text-[#94A3B8]">
            {juz.range}
          </p>
        </div>
      </div>

      <div className="shrink-0 text-right">
        <div
          dir="rtl"
          lang="ar"
          className="font-arabic text-xl font-semibold text-slate-900 dark:text-[#F8FAFC]"
        >
          {juz.arabic}
        </div>
        <span className="text-[11px] font-medium text-slate-400 dark:text-[#94A3B8]">
          Page {juz.page}
        </span>
      </div>
    </button>
  );
}
