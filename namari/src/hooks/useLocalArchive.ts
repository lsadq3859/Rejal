import {useEffect, useState} from 'react';
import type {PoemRecord} from '../types/archive';

const KEYS = {
  favorites: 'namari_favorites_v1',
  lastRead: 'namari_last_read_v1',
  fontSize: 'namari_font_size_v1',
  theme: 'namari_theme_v1',
  userPoems: 'namari_user_poems_v1',
};

function readStorage<T>(key: string, fallback: T): T {
  try {
    const raw = localStorage.getItem(key);
    if (!raw) return fallback;
    return JSON.parse(raw) as T;
  } catch {
    return fallback;
  }
}

export function useLocalArchiveState() {
  const [favorites, setFavorites] = useState<string[]>(() => readStorage<string[]>(KEYS.favorites, []));
  const [lastReadId, setLastReadId] = useState<string | null>(() => readStorage<string | null>(KEYS.lastRead, null));
  const [fontSize, setFontSize] = useState<number>(() => readStorage<number>(KEYS.fontSize, 20));
  const [theme, setTheme] = useState<'obsidian' | 'parchment'>(() =>
    readStorage<'obsidian' | 'parchment'>(KEYS.theme, 'obsidian'),
  );
  const [userPoems, setUserPoems] = useState<PoemRecord[]>(() =>
    readStorage<PoemRecord[]>(KEYS.userPoems, []),
  );

  useEffect(() => {
    try {
      localStorage.setItem(KEYS.favorites, JSON.stringify(favorites));
    } catch {
      // ignore quota errors
    }
  }, [favorites]);

  useEffect(() => {
    try {
      localStorage.setItem(KEYS.lastRead, JSON.stringify(lastReadId));
    } catch {
      // ignore
    }
  }, [lastReadId]);

  useEffect(() => {
    try {
      localStorage.setItem(KEYS.fontSize, JSON.stringify(fontSize));
    } catch {
      // ignore
    }
  }, [fontSize]);

  useEffect(() => {
    try {
      localStorage.setItem(KEYS.theme, JSON.stringify(theme));
    } catch {
      // ignore
    }
    if (theme === 'parchment') {
      document.documentElement.setAttribute('data-theme', 'parchment');
    } else {
      document.documentElement.removeAttribute('data-theme');
    }
  }, [theme]);

  useEffect(() => {
    try {
      localStorage.setItem(KEYS.userPoems, JSON.stringify(userPoems));
    } catch {
      // ignore
    }
  }, [userPoems]);

  const toggleFavorite = (id: string) => {
    setFavorites((prev) => (prev.includes(id) ? prev.filter((item) => item !== id) : [...prev, id]));
  };

  const addUserPoem = (poem: PoemRecord) => {
    setUserPoems((prev) => [poem, ...prev]);
  };

  const removeUserPoem = (id: string) => {
    setUserPoems((prev) => prev.filter((p) => p.id !== id));
    setFavorites((prev) => prev.filter((f) => f !== id));
    if (lastReadId === id) setLastReadId(null);
  };

  return {
    favorites,
    toggleFavorite,
    lastReadId,
    setLastReadId,
    fontSize,
    setFontSize,
    theme,
    setTheme,
    userPoems,
    addUserPoem,
    removeUserPoem,
  };
}
