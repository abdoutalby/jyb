import { useEffect, useState } from "react";

const KEY = "jyb.activeRestaurantId";

export function getActiveRestaurantId(): string | null {
  if (typeof window === "undefined") return null;
  return localStorage.getItem(KEY);
}
export function setActiveRestaurantId(id: string | null) {
  if (id) localStorage.setItem(KEY, id);
  else localStorage.removeItem(KEY);
  window.dispatchEvent(new CustomEvent("jyb-active-restaurant-change"));
}

export function useActiveRestaurantId() {
  const [id, setId] = useState<string | null>(() => getActiveRestaurantId());
  useEffect(() => {
    const handler = () => setId(getActiveRestaurantId());
    window.addEventListener("jyb-active-restaurant-change", handler);
    window.addEventListener("storage", handler);
    return () => {
      window.removeEventListener("jyb-active-restaurant-change", handler);
      window.removeEventListener("storage", handler);
    };
  }, []);
  return [id, setActiveRestaurantId] as const;
}
