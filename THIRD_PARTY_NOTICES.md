# Drittanbieter-Hinweise

## App

Die App nutzt nur Apple-Frameworks (SwiftUI, AppKit, Vision, ImageIO, CryptoKit, Security) und keine Pakete von Drittanbietern.

Optional spricht sie die Schnittstellen von LM Studio (lokal), OpenAI und Anthropic an. Dafür gelten die Bedingungen des jeweiligen Anbieters. Modelle und LM Studio sind nicht Teil von Blitzbild.

## Landingpage (`site/`)

- Next.js und React, MIT-Lizenz. Die vollständige Liste der npm-Pakete steht in `site/package-lock.json`.
- Schriften Public Sans und Geist Mono, beide unter der SIL Open Font License 1.1, eingebunden über `next/font`.
