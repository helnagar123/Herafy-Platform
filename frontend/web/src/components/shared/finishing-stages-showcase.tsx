"use client";

import * as React from "react";
import Image from "next/image";

interface FinishingStage {
  id: number;
  image: string;
  alt: string;
}

const FINISHING_STAGES: FinishingStage[] = [
  {
    id: 1,
    image: "/images/stages/stage-1-brickwork.jpg",
    alt: "مرحلة البناء بالطوب الأحمر",
  },
  {
    id: 2,
    image: "/images/stages/stage-2-foundation.jpg",
    alt: "مرحلة التأسيس وأعمال السباكة والكهرباء",
  },
  {
    id: 3,
    image: "/images/stages/stage-3-plaster-flooring.jpg",
    alt: "مرحلة المحارة وتركيب الأرضيات",
  },
  {
    id: 4,
    image: "/images/stages/stage-4-painting-finishing.jpg",
    alt: "مرحلة الدهانات والتشطيب النهائي",
  },
];

// Smooth, unhurried angular velocity (~28 deg/s => ~6.4s per 180deg stage change)
const DEG_PER_SECOND = 28;

/**
 * Pure visual 360-degree continuously rotating showcase card for the RTL right section.
 * - Zero overlaid text or chrome.
 * - Immediately pauses rotation on cursor hover and resumes smoothly on leave.
 * - Swaps front/back faces strictly while facing away (hidden) so each full 360deg
 *   rotation cleanly reveals the next finishing stage without flicker or jump.
 */
export function FinishingStagesShowcase() {
  const rotorRef = React.useRef<HTMLDivElement | null>(null);
  const pausedRef = React.useRef(false);
  const angleRef = React.useRef(0);
  const frontStageRef = React.useRef(0);
  const backStageRef = React.useRef(1);

  const [faces, setFaces] = React.useState({ front: 0, back: 1 });
  const [reducedMotion, setReducedMotion] = React.useState(false);

  React.useEffect(() => {
    if (typeof window === "undefined") return;
    const mq = window.matchMedia("(prefers-reduced-motion: reduce)");
    const sync = () => setReducedMotion(mq.matches);
    sync();
    mq.addEventListener("change", sync);
    return () => mq.removeEventListener("change", sync);
  }, []);

  React.useEffect(() => {
    if (reducedMotion) {
      const interval = window.setInterval(() => {
        if (pausedRef.current) return;
        setFaces((prev) => {
          const next = (prev.front + 1) % FINISHING_STAGES.length;
          return { front: next, back: (next + 1) % FINISHING_STAGES.length };
        });
      }, 4000);
      return () => window.clearInterval(interval);
    }

    let rafId = 0;
    let lastTime = performance.now();
    const len = FINISHING_STAGES.length;

    const tick = (now: number) => {
      const dt = Math.max(0, Math.min((now - lastTime) / 1000, 0.05));
      lastTime = now;

      if (!pausedRef.current && dt > 0) {
        angleRef.current += DEG_PER_SECOND * dt;
        const angle = angleRef.current;

        if (rotorRef.current) {
          rotorRef.current.style.transform = `rotateY(${angle.toFixed(2)}deg)`;
        }

        // Each 180deg half-rotation reveals the next finishing stage:
        // Front face swaps strictly at 180 mod 360 (when hidden behind Back): 0 -> 2 -> 0 -> 2
        const frontTurn = Math.floor((angle + 180) / 360);
        const nextFront = (((frontTurn * 2) % len) + len) % len;
        // Back face swaps strictly at 0 mod 360 (when hidden behind Front): 1 -> 3 -> 1 -> 3
        const backTurn = Math.floor(angle / 360);
        const nextBack = ((((backTurn * 2 + 1) % len) + len) % len);

        if (
          nextFront !== frontStageRef.current ||
          nextBack !== backStageRef.current
        ) {
          frontStageRef.current = nextFront;
          backStageRef.current = nextBack;
          setFaces({ front: nextFront, back: nextBack });
        }
      }

      rafId = window.requestAnimationFrame(tick);
    };

    rafId = window.requestAnimationFrame(tick);
    return () => window.cancelAnimationFrame(rafId);
  }, [reducedMotion]);

  const frontStage = FINISHING_STAGES[faces.front];
  const backStage = FINISHING_STAGES[faces.back];

  return (
    <div
      className="relative h-full w-full [perspective:1400px]"
      onPointerEnter={() => {
        pausedRef.current = true;
      }}
      onPointerLeave={() => {
        pausedRef.current = false;
      }}
      onMouseEnter={() => {
        pausedRef.current = true;
      }}
      onMouseLeave={() => {
        pausedRef.current = false;
      }}
    >
      {/* Hidden preloaded stage assets for instant zero-flash swaps */}
      <div className="sr-only" aria-hidden="true">
        {FINISHING_STAGES.map((stage) => (
          <Image
            key={stage.id}
            src={stage.image}
            alt=""
            width={16}
            height={16}
            priority
          />
        ))}
      </div>

      <div
        ref={rotorRef}
        className="relative h-full w-full will-change-transform"
        style={{ transformStyle: "preserve-3d" }}
      >
        {/* Front Face */}
        <div
          className="absolute inset-0 overflow-hidden rounded-2xl border border-border bg-surface shadow-[0_12px_32px_rgba(41,37,33,0.1)]"
          style={{ backfaceVisibility: "hidden" }}
        >
          <Image
            src={frontStage.image}
            alt={frontStage.alt}
            fill
            sizes="(min-width: 1024px) 380px, 100vw"
            priority
            className="object-cover"
          />
        </div>

        {/* Back Face (rotated 180deg so both sides display cleanly during 360 rotation) */}
        <div
          className="absolute inset-0 overflow-hidden rounded-2xl border border-border bg-surface shadow-[0_12px_32px_rgba(41,37,33,0.1)]"
          style={{
            backfaceVisibility: "hidden",
            transform: "rotateY(180deg)",
          }}
        >
          <Image
            src={backStage.image}
            alt={backStage.alt}
            fill
            sizes="(min-width: 1024px) 380px, 100vw"
            priority
            className="object-cover"
          />
        </div>
      </div>
    </div>
  );
}
