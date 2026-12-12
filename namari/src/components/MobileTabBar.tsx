import {BookOpen, Compass, Heart, Home, Volume2} from 'lucide-react';
import type {AppSection} from '../types/archive';

interface MobileTabBarProps {
  activeSection: AppSection;
  onSelectSection: (section: AppSection) => void;
  favoritesCount: number;
}

const MOBILE_TABS: {id: AppSection; label: string; icon: typeof Home}[] = [
  {id: 'home', label: 'الرئيسية', icon: Home},
  {id: 'library', label: 'المكتبة', icon: BookOpen},
  {id: 'zamil', label: 'الزوامل', icon: Compass},
  {id: 'audio', label: 'الوسائط', icon: Volume2},
  {id: 'favorites', label: 'المفضلة', icon: Heart},
];

export function MobileTabBar({
  activeSection,
  onSelectSection,
  favoritesCount,
}: MobileTabBarProps) {
  return (
    <nav
      aria-label="التنقل السفلي"
      className="fixed inset-x-0 bottom-0 z-40 border-t border-[var(--border-hairline)] bg-[var(--bg-canvas)]/95 backdrop-blur-md lg:hidden"
    >
      <div className="mx-auto grid max-w-md grid-cols-5">
        {MOBILE_TABS.map((tab) => {
          const Icon = tab.icon;
          const isActive =
            activeSection === tab.id ||
            (tab.id === 'audio' && (activeSection === 'video' || activeSection === 'photos'));
          return (
            <button
              key={tab.id}
              type="button"
              onClick={() => onSelectSection(tab.id)}
              className={`relative flex min-h-[54px] flex-col items-center justify-center gap-1 px-1 py-1.5 text-[11px] transition-colors ${
                isActive ? 'text-[var(--accent-gold)]' : 'text-[var(--text-muted)]'
              }`}
            >
              <div className="relative">
                <Icon className="h-4 w-4" />
                {tab.id === 'favorites' && favoritesCount > 0 && (
                  <span className="absolute -left-2.5 -top-1 text-[10px] font-bold tabular-nums text-[var(--accent-gold)]">
                    {favoritesCount}
                  </span>
                )}
              </div>
              <span className="whitespace-nowrap">{tab.label}</span>
              {isActive && (
                <span className="absolute inset-x-4 top-0 h-[2px] bg-[var(--accent-gold)]" />
              )}
            </button>
          );
        })}
      </div>
    </nav>
  );
}
