import type { Metadata, Viewport } from "next";
import { Geist_Mono, Public_Sans } from "next/font/google";
import "./globals.css";

const sans = Public_Sans({ variable: "--font-sans", subsets: ["latin"], display: "swap" });
const mono = Geist_Mono({ variable: "--font-mono", subsets: ["latin"], display: "swap" });

const TITLE = "Blitzbild: Bilder blitzschnell bewerten. Fertig.";
const DESCRIPTION =
  "Der schnelle Kontaktbogen für den Mac. Aus einem vollen Bildordner per Tastatur die besten Aufnahmen finden: Diagonalen, goldener Schnitt, Best Shot und KI als zweite Meinung. Kostenlos und Open Source.";

export const viewport: Viewport = { themeColor: "#f6f5f1", colorScheme: "light" };

const BASE = process.env.NEXT_PUBLIC_SITE_URL ?? "https://blitzbild.com";

export const metadata: Metadata = {
  metadataBase: new URL(BASE),
  title: TITLE,
  description: DESCRIPTION,
  openGraph: {
    title: TITLE,
    description: DESCRIPTION,
    type: "website",
    locale: "de_DE",
    siteName: "Blitzbild",
    images: [{ url: "/og.jpg", width: 1200, height: 630, alt: "Blitzbild: Bilder blitzschnell bewerten. Fertig. Daneben der Kontaktbogen der App mit Fotos der Blackboat-Crew" }],
  },
  twitter: { card: "summary_large_image", title: TITLE, description: DESCRIPTION, images: ["/og.jpg"] },
  icons: { icon: "/icon.svg", apple: "/apple-icon.png" },
  alternates: { canonical: "/" },
};

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="de">
      <body className={`${sans.variable} ${mono.variable}`}>{children}</body>
    </html>
  );
}
