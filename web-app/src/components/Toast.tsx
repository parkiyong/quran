interface ToastProps {
  message: string;
}

export function Toast({ message }: ToastProps) {
  return (
    <div
      role="status"
      aria-live="polite"
      className="pointer-events-none fixed bottom-5 left-1/2 z-50 -translate-x-1/2"
    >
      <div className="flex items-center gap-2 whitespace-nowrap rounded-full bg-slate-900 px-4 py-2 text-xs font-semibold text-white shadow-xl dark:bg-[#F8FAFC] dark:text-slate-900">
        <span className="h-2 w-2 rounded-full bg-[#10B981] dark:bg-[#047857]" />
        <span>{message}</span>
      </div>
    </div>
  );
}
