import darkLogo from "../../veyl-branding/veyl-lockup-white.svg";
import lightLogo from "../../veyl-branding/veyl-lockup-dark.svg";
import type { BrandProps } from "./types.ts";

// about: pages cannot resolve Vite's root-relative asset paths against their URL.
const darkLogoUrl = new URL(darkLogo, import.meta.url).href;
const lightLogoUrl = new URL(lightLogo, import.meta.url).href;

export function FloorpBrand({ onDark = false }: BrandProps) {
  return (
    <img
      src={onDark ? darkLogoUrl : lightLogoUrl}
      alt="Veyl"
      width="160"
      height="40"
      style={{ objectFit: "contain", objectPosition: "left center" }}
    />
  );
}
