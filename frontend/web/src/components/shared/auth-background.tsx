"use client";

import * as React from "react";

/**
 * Subtle pointer-responsive architectural parallax background (Animation #13).
 * Uses direct DOM CSS variables in requestAnimationFrame for zero React re-renders,
 * and disables pointer parallax on touch devices and prefers-reduced-motion.
 */
export function AuthBackground() {
  const containerRef = React.useRef<HTMLDivElement | null>(null);

  React.useEffect(() => {
    const el = containerRef.current;
    if (!el || typeof window === "undefined") return;

    const reducedMotion = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
    const coarsePointer = window.matchMedia("(pointer: coarse)").matches;
    if (reducedMotion || coarsePointer) return;

    let rafId = 0;
    let targetX = 0;
    let targetY = 0;

    const handlePointerMove = (e: PointerEvent) => {
      if (e.pointerType === "touch") return;
      targetX = (e.clientX / window.innerWidth - 0.5) * 2;
      targetY = (e.clientY / window.innerHeight - 0.5) * 2;

      if (!rafId) {
        rafId = window.requestAnimationFrame(() => {
          el.style.setProperty("--px", targetX.toFixed(3));
          el.style.setProperty("--py", targetY.toFixed(3));
          rafId = 0;
        });
      }
    };

    window.addEventListener("pointermove", handlePointerMove, { passive: true });
    return () => {
      window.removeEventListener("pointermove", handlePointerMove);
      if (rafId) window.cancelAnimationFrame(rafId);
    };
  }, []);

  return (
    <div
      ref={containerRef}
      aria-hidden="true"
      className="pointer-events-none fixed inset-0 -z-10 overflow-hidden"
      style={{ "--px": "0", "--py": "0" } as React.CSSProperties}
    >
      {/* Soft borderless ambient atmospheric glow (no geometric silver shapes or hard edges) */}
      <div
        className="absolute -top-32 -start-32 h-[420px] w-[420px] rounded-full transition-transform duration-300 ease-out"
        style={{
          background:
            "radial-gradient(circle, rgba(182, 93, 58, 0.14) 0%, transparent 68%)",
          transform:
            "translate3d(calc(var(--px, 0) * -10px), calc(var(--py, 0) * -10px), 0)",
        }}
      />

      <div
        className="absolute -bottom-32 -end-32 h-[440px] w-[440px] rounded-full transition-transform duration-300 ease-out"
        style={{
          background:
            "radial-gradient(circle, rgba(255, 240, 224, 0.04) 0%, transparent 70%)",
          transform:
            "translate3d(calc(var(--px, 0) * 14px), calc(var(--py, 0) * 14px), 0)",
        }}
      />
    </div>
  );
}
