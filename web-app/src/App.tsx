import {
  useCallback,
  useEffect,
  useMemo,
  useRef,
  useState,
  type FormEvent,
  type MouseEvent,
} from 'react';
import { BentoHero } from './components/BentoHero';
import { BookmarkIcon } from './components/Icons';
import { JuzCard } from './components/JuzCard';
import { NavigationBar } from './components/NavigationBar';
import { ReaderModal } from './components/ReaderModal';
import { SurahCard } from './components/SurahCard';
import { Toast } from './components/Toast';
import { TopBar } from './components/TopBar';
import {
  JUZ_LIST,
  RECENT_PAGES,
  SURAHS,
  getJuzForPage,
  normalizeSearchText,
  type ActiveReading,
  type JuzItem,
  type RecentPage,
  type RevelationFilter,
  type Surah,
  type TabId,
} from './data/quranData';

const THEME_STORAGE_KEY = 'quran-web-theme';
const BOOKMARKS_STORAGE_KEY = 'quran-web-bookmarks';
const DEFAULT_BOOKMARKS = [2, 4];

function readInitialDarkMode(): boolean {
  try {
    return window.localStorage.getItem(THEME_STORAGE_KEY) === 'dark';
  } catch {
    return false;
  }
}

function readInitialBookmarks(): number[] {
  try {
    const raw = window.localStorage.getItem(BOOKMARKS_STORAGE_KEY);
    if (!raw) return DEFAULT_BOOKMARKS;
    const parsed: unknown = JSON.parse(raw);
    if (!Array.isArray(parsed)) return DEFAULT_BOOKMARKS;
    const valid = parsed.filter(
      (n): n is number =>
        typeof n === 'number' && Number.isInteger(n) && n >= 1 && n <= SURAHS.length,
    );
    return Array.from(new Set(valid));
  } catch {
    return DEFAULT_BOOKMARKS;
  }
}

export function App() {
  const [darkMode, setDarkMode] = useState<boolean>(readInitialDarkMode);
  const [activeTab, setActiveTab] = useState<TabId>('surahs');
  const [revFilter, setRevFilter] = useState<RevelationFilter>('All');
  const [searchOpen, setSearchOpen] = useState(false);
  const [searchQuery, setSearchQuery] = useState('');
  const [jumpOpen, setJumpOpen] = useState(false);
  const [jumpPage, setJumpPage] = useState('');
  const [activeReading, setActiveReading] = useState<ActiveReading>({
    page: RECENT_PAGES[0].page,
    surahNumber: RECENT_PAGES[0].surahNumber,
    surahName: RECENT_PAGES[0].surahName,
    heroTitle: RECENT_PAGES[0].heroTitle,
    detail: RECENT_PAGES[0].detail,
    progress: RECENT_PAGES[0].progress,
  });
  const [isPlaying, setIsPlaying] = useState(false);
  const [readerSurah, setReaderSurah] = useState<Surah | null>(null);
  const [bookmarks, setBookmarks] = useState<number[]>(readInitialBookmarks);
  const [toast, setToast] = useState<string | null>(null);

  const toastTimerRef = useRef<number | null>(null);

  useEffect(() => {
    document.documentElement.classList.toggle('dark', darkMode);
    try {
      window.localStorage.setItem(THEME_STORAGE_KEY, darkMode ? 'dark' : 'light');
    } catch {
      // Ignore storage access errors (e.g., restricted browsing mode)
    }
  }, [darkMode]);

  useEffect(() => {
    try {
      window.localStorage.setItem(BOOKMARKS_STORAGE_KEY, JSON.stringify(bookmarks));
    } catch {
      // Ignore storage access errors
    }
  }, [bookmarks]);

  useEffect(() => {
    return () => {
      if (toastTimerRef.current !== null) {
        window.clearTimeout(toastTimerRef.current);
      }
    };
  }, []);

  const showToast = useCallback((msg: string) => {
    if (toastTimerRef.current !== null) {
      window.clearTimeout(toastTimerRef.current);
    }
    setToast(msg);
    toastTimerRef.current = window.setTimeout(() => {
      setToast(null);
      toastTimerRef.current = null;
    }, 2200);
  }, []);

  const filteredSurahs = useMemo(() => {
    const rawQuery = searchQuery.trim();
    const normQuery = normalizeSearchText(rawQuery);
    const digitsOnly = /^\d+$/.test(rawQuery);
    const queryNum = digitsOnly ? parseInt(rawQuery, 10) : NaN;

    return SURAHS.filter((s) => {
      if (revFilter !== 'All' && s.revelation !== revFilter) return false;
      if (!rawQuery) return true;

      const paddedNum = String(s.number).padStart(2, '0');
      return (
        normalizeSearchText(s.name).includes(normQuery) ||
        s.arabic.includes(rawQuery) ||
        String(s.number) === rawQuery ||
        paddedNum === rawQuery ||
        String(s.page) === rawQuery ||
        (digitsOnly && !Number.isNaN(queryNum) && s.number === queryNum)
      );
    });
  }, [searchQuery, revFilter]);

  const savedSurahs = useMemo(
    () => SURAHS.filter((s) => bookmarks.includes(s.number)),
    [bookmarks],
  );

  const toggleBookmark = useCallback(
    (surahNum: number, e?: MouseEvent<HTMLButtonElement>) => {
      if (e) e.stopPropagation();
      setBookmarks((prev) => {
        const exists = prev.includes(surahNum);
        showToast(exists ? 'Removed from bookmarks' : 'Saved to bookmarks');
        return exists ? prev.filter((n) => n !== surahNum) : [...prev, surahNum];
      });
    },
    [showToast],
  );

  const openSurahReader = useCallback((surah: Surah) => {
    setActiveReading({
      page: surah.page,
      surahNumber: surah.number,
      surahName: surah.name,
      heroTitle: `Surah ${surah.name}`,
      detail: `Ayah 1–${Math.min(5, surah.ayahs)} • Juz' ${getJuzForPage(surah.page)}`,
      progress: Math.min(95, surah.number * 8 + 10),
    });
    setReaderSurah(surah);
  }, []);

  const handleSelectRecent = useCallback((recent: RecentPage) => {
    setActiveReading({
      page: recent.page,
      surahNumber: recent.surahNumber,
      surahName: recent.surahName,
      heroTitle: recent.heroTitle,
      detail: recent.detail,
      progress: recent.progress,
    });
  }, []);

  const handleSelectJuz = useCallback(
    (juz: JuzItem) => {
      const matched =
        SURAHS.find((s) => s.number === juz.surahNumber) ?? SURAHS[0];
      setActiveReading({
        page: juz.page,
        surahNumber: matched.number,
        surahName: matched.name,
        heroTitle: `Juz' ${juz.number} — ${juz.name}`,
        detail: `${juz.range} • Page ${juz.page}`,
        progress: Math.min(100, juz.number * 15),
      });
      showToast(`Loaded Juz' ${juz.number} (Page ${juz.page})`);
    },
    [showToast],
  );

  const handleResume = useCallback(() => {
    const matched =
      SURAHS.find((s) => s.number === activeReading.surahNumber) ?? SURAHS[1];
    setReaderSurah(matched);
  }, [activeReading.surahNumber]);

  const handleToggleAudio = useCallback(() => {
    setIsPlaying((prev) => {
      const next = !prev;
      showToast(
        next
          ? `Playing ${activeReading.surahName} • Mishary Alafasy`
          : 'Audio paused',
      );
      return next;
    });
  }, [activeReading.surahName, showToast]);

  const handleJumpSubmit = useCallback(
    (e: FormEvent<HTMLFormElement>) => {
      e.preventDefault();
      const num = parseInt(jumpPage, 10);
      if (Number.isNaN(num) || num < 1 || num > 604) {
        showToast('Enter a valid page between 1 and 604');
        return;
      }
      const matched =
        [...SURAHS].reverse().find((s) => s.page <= num) ?? SURAHS[0];
      const juz = getJuzForPage(num);
      setActiveReading({
        page: num,
        surahNumber: matched.number,
        surahName: matched.name,
        heroTitle: num <= 220 ? `Surah ${matched.name}` : `Page ${num}`,
        detail: `Page ${num} • Juz' ${juz}`,
        progress: Math.max(1, Math.min(100, Math.round((num / 604) * 100))),
      });
      setJumpOpen(false);
      setJumpPage('');
      showToast(`Jumped to Page ${num}`);
    },
    [jumpPage, showToast],
  );

  const handleModalListen = useCallback(
    (surah: Surah) => {
      setIsPlaying(true);
      setReaderSurah(null);
      showToast(`Reciting Surah ${surah.name}`);
    },
    [showToast],
  );

  const handleClosePanels = useCallback(() => {
    setSearchOpen(false);
    setJumpOpen(false);
  }, []);

  return (
    <div className="min-h-screen bg-[#F5F7F8] text-slate-900 transition-colors duration-300 dark:bg-[#090D10] dark:text-[#F8FAFC]">
      {/* Ambient Emerald-Teal Top Glow */}
      <div
        className="ambient-top-glow pointer-events-none fixed inset-x-0 top-0 h-72"
        aria-hidden="true"
      />

      <TopBar
        darkMode={darkMode}
        onToggleDarkMode={() => setDarkMode((d) => !d)}
        searchOpen={searchOpen}
        onToggleSearch={() => {
          setSearchOpen((prev) => {
            if (prev) setSearchQuery('');
            return !prev;
          });
          setJumpOpen(false);
        }}
        searchQuery={searchQuery}
        onSearchChange={(value) => {
          setSearchQuery(value);
          if (activeTab !== 'surahs') setActiveTab('surahs');
        }}
        jumpOpen={jumpOpen}
        onToggleJump={() => {
          setJumpOpen((prev) => !prev);
          setSearchOpen(false);
        }}
        jumpPage={jumpPage}
        onJumpPageChange={setJumpPage}
        onJumpSubmit={handleJumpSubmit}
        onClosePanels={handleClosePanels}
      />

      <main className="relative z-10 mx-auto max-w-3xl px-4 pb-20 pt-5 sm:px-6">
        <BentoHero
          activeReading={activeReading}
          recentPages={RECENT_PAGES}
          isPlaying={isPlaying}
          onSelectRecent={handleSelectRecent}
          onResume={handleResume}
          onToggleAudio={handleToggleAudio}
        />

        <NavigationBar
          activeTab={activeTab}
          onTabChange={setActiveTab}
          bookmarksCount={bookmarks.length}
          revFilter={revFilter}
          onRevFilterChange={setRevFilter}
        />

        {/* Surahs Tab */}
        {activeTab === 'surahs' && (
          <section aria-label="Surah list">
            {filteredSurahs.length === 0 ? (
              <div className="rounded-3xl border border-slate-200/80 bg-white px-6 py-12 text-center shadow-sm dark:border-white/[0.08] dark:bg-[#12181E]">
                <p className="font-display text-base font-semibold text-slate-900 dark:text-[#F8FAFC]">
                  No Surahs found
                </p>
                <p className="mt-1 text-xs text-slate-500 dark:text-[#94A3B8]">
                  Try clearing your search or switching the filter.
                </p>
                <button
                  id="btn-reset-filters"
                  type="button"
                  onClick={() => {
                    setSearchQuery('');
                    setRevFilter('All');
                  }}
                  className="mt-4 cursor-pointer rounded-full bg-[#047857] px-4 py-1.5 text-xs font-semibold text-white transition hover:bg-[#059669]"
                >
                  Reset Filters
                </button>
              </div>
            ) : (
              <div className="grid grid-cols-1 gap-2.5 md:grid-cols-2">
                {filteredSurahs.map((surah) => (
                  <SurahCard
                    key={surah.number}
                    surah={surah}
                    isCurrent={activeReading.surahNumber === surah.number}
                    isBookmarked={bookmarks.includes(surah.number)}
                    onOpen={openSurahReader}
                    onToggleBookmark={toggleBookmark}
                  />
                ))}
              </div>
            )}
          </section>
        )}

        {/* Juz' Tab */}
        {activeTab === 'juz' && (
          <section
            aria-label="Juz list"
            className="grid grid-cols-1 gap-2.5 md:grid-cols-2"
          >
            {JUZ_LIST.map((juz) => (
              <JuzCard
                key={juz.number}
                juz={juz}
                isCurrent={activeReading.heroTitle.startsWith(`Juz' ${juz.number} `)}
                onSelect={handleSelectJuz}
              />
            ))}
          </section>
        )}

        {/* Saved Bookmarks Tab */}
        {activeTab === 'bookmarks' && (
          <section aria-label="Saved bookmarks">
            {savedSurahs.length === 0 ? (
              <div className="rounded-3xl border border-slate-200/80 bg-white px-6 py-12 text-center shadow-sm dark:border-white/[0.08] dark:bg-[#12181E]">
                <BookmarkIcon className="mx-auto mb-2 h-6 w-6 text-slate-400" />
                <p className="font-display text-base font-semibold text-slate-900 dark:text-[#F8FAFC]">
                  No saved Surahs yet
                </p>
                <p className="mt-1 text-xs text-slate-500 dark:text-[#94A3B8]">
                  Tap the bookmark icon on any Surah card to save it here.
                </p>
              </div>
            ) : (
              <div className="grid grid-cols-1 gap-2.5 md:grid-cols-2">
                {savedSurahs.map((surah) => (
                  <SurahCard
                    key={surah.number}
                    surah={surah}
                    isCurrent={activeReading.surahNumber === surah.number}
                    isBookmarked
                    onOpen={openSurahReader}
                    onToggleBookmark={toggleBookmark}
                  />
                ))}
              </div>
            )}
          </section>
        )}
      </main>

      {readerSurah && (
        <ReaderModal
          surah={readerSurah}
          isBookmarked={bookmarks.includes(readerSurah.number)}
          onClose={() => setReaderSurah(null)}
          onToggleBookmark={(num) => toggleBookmark(num)}
          onListen={handleModalListen}
        />
      )}

      {toast && <Toast message={toast} />}
    </div>
  );
}

export default App;
