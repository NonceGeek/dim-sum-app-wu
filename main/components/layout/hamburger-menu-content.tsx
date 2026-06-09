"use client";

import { ThemeToggle } from "@/components/theme-toggle/theme-toggle";
import { LocaleSwitcher } from "@/components/locale-switcher";
import { useTranslations } from "next-intl";

interface HamburgerMenuContentProps {
  onNavClick?: () => void;
}

export function HamburgerMenuContent({ onNavClick }: HamburgerMenuContentProps) {
  const tCommon = useTranslations("Common");

  return (
    <div className="px-3 py-2 space-y-3">
        <div className="flex items-center justify-between gap-4">
          <span className="text-sm font-medium text-foreground">
            {tCommon("language")}
          </span>
          <LocaleSwitcher />
        </div>
        <div className="flex items-center justify-between gap-4">
          <span className="text-sm font-medium text-foreground">
            {tCommon("theme")}
          </span>
          <ThemeToggle />
        </div>
    </div>
  );
}
