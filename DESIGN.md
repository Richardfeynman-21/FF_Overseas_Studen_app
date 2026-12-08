# Stitch Design System — FF Overseas Client App (Phygital Trust UI)

## 1. Visual Identity & Aesthetic
- **System Name**: Stitch Phygital Trust UI
- **Platform**: Mobile (Flutter, Material 3)
- **Theme Mode**: Light-first (with Dark mode support)
- **Aesthetic**: Clean, high-trust educational consultancy student portal. Crisp off-white canvas (`#F8FAFC`), pure white elevated cards (`#FFFFFF`) with `1.0px` tactile micro-borders (`#E2E8F0`), deep authority blue primary (`#0F172A`), vibrant amber accents (`#F59E0B`), and trust teal verification/success states (`#0D9488`).

## 2. Color Palette
### Primary & Brand
- **Primary (Deep Authority Blue / Slate 900)**: `#0F172A`
- **Primary Dark (Slate 950)**: `#020617`
- **Primary Light (Slate 800)**: `#1E293B`
- **Primary Muted (Slate 700)**: `#334155`
- **Primary Subtle (Slate 100)**: `#F1F5F9`

### Secondary & Accent
- **Secondary (Vibrant Amber / Amber 500)**: `#F59E0B`
- **Secondary Dark (Amber 600)**: `#D97706`
- **Secondary Light (Amber 400)**: `#FBBF24`
- **Secondary Subtle (Amber 100)**: `#FEF3C7`
- **Secondary Surface (Amber 50)**: `#FFFBEB`

### Trust & Semantic
- **Trust Teal (Signature Success / Verified)**: `#0D9488` (`#CCFBF1` subtle bg, `#F0FDFA` surface)
- **Info / Submitted (Sky 600)**: `#0284C7` (`#E0F2FE` subtle bg)
- **Under Review (Violet 600)**: `#7C3AED` (`#EDE9FE` subtle bg)
- **Error / Rejected (Red 500)**: `#EF4444` (`#FEE2E2` subtle bg)

### Surfaces, Canvas & Borders
- **Canvas / Background Light**: `#F8FAFC`
- **Surface / Card Light**: `#FFFFFF`
- **Surface Secondary Light**: `#F1F5F9`
- **Border / Divider Light**: `#E2E8F0` (1.0px micro-border)
- **Text Primary Light**: `#0F172A`
- **Text Secondary Light**: `#475569`
- **Text Muted Light**: `#94A3B8`

## 3. Typography
- **Font Family**: `Inter` (fallback: `Roboto`, `-apple-system`, `sans-serif`)
- **Display Large**: `36px` / `700` / `-0.5px` tracking / `1.2` line-height
- **Display Medium**: `30px` / `700` / `-0.25px` tracking / `1.25` line-height
- **Headline Large**: `22px` / `700` / `1.3` line-height
- **Headline Medium**: `20px` / `600` / `1.35` line-height
- **Title Large**: `18px` / `600` / `1.4` line-height
- **Title Medium**: `16px` / `600` / `1.45` line-height
- **Title Small**: `14px` / `600` / `1.45` line-height
- **Body Large**: `16px` / `400` / `1.5` line-height
- **Body Medium**: `14px` / `400` / `1.5` line-height
- **Label / Caption**: `12px` / `500`–`600`

## 4. Components & Layout Patterns
- **StitchCard**: Pure white (`#FFFFFF`) rounded card (`16px` radius) with `1.0px` `#E2E8F0` border, subtle shadow, generous `16px`–`20px` padding.
- **StitchActionChip**: Compact pill/rounded chip (`12px` radius) for quick actions, filters, and status tags.
- **StatusBadge**: Semantic pill badge using Trust Teal (Verified/Accepted), Vibrant Amber (Pending/Action Required), Sky (Submitted), Violet (Under Review), or Red (Rejected).
- **Navigation**: 5-branch bottom navigation bar (`Dashboard`, `Universities`, `Applications`, `Chat`, `Profile`) with clean icons and active `#0F172A` / `#0D9488` indicators.
