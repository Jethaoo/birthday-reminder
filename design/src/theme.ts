/** Design tokens shared by every screen in the design surface. */

export type Palette = {
  background: string
  /** Cards, sheets and fields. */
  surface: string
  /** Quiet emphasis: avatars, days with a birthday, notices. */
  tint: string
  textPrimary: string
  textSecondary: string
  border: string
  /** Buttons, links and the header of a calendar page. */
  primary: string
  onPrimary: string
  /** Only for a birthday that is today. */
  celebration: string
  onCelebration: string
  error: string
}

/** The palettes offered in Appearance. Mirrors `app/lib/app/palettes.dart`. */
export const palettes = {
  forestCoral: {
    label: 'Forest and coral',
    light: {
      background: '#EFF4EF',
      surface: '#FFFFFF',
      tint: '#DCE9DD',
      textPrimary: '#17291F',
      textSecondary: '#4C6154',
      border: '#CDDACF',
      primary: '#245C40',
      onPrimary: '#FFFFFF',
      celebration: '#FF8F76',
      onCelebration: '#17291F',
      error: '#A8281E',
    },
    dark: {
      background: '#0C1511',
      surface: '#16231C',
      tint: '#23392D',
      textPrimary: '#EDF5EF',
      textSecondary: '#A5B9AC',
      border: '#2C4336',
      primary: '#8FD0A8',
      onPrimary: '#0C1511',
      celebration: '#FF9C86',
      onCelebration: '#2A120C',
      error: '#FFA198',
    },
  },
  redBlack: {
    label: 'Red and black',
    light: {
      background: '#F3F3F5',
      surface: '#FFFFFF',
      tint: '#F9DFDD',
      textPrimary: '#1B1B1F',
      textSecondary: '#5A5A62',
      border: '#DADAE0',
      primary: '#BE1622',
      onPrimary: '#FFFFFF',
      celebration: '#FFD040',
      onCelebration: '#1B1B1F',
      error: '#8F1018',
    },
    dark: {
      background: '#121214',
      surface: '#1E1E22',
      tint: '#432024',
      textPrimary: '#F6F6F8',
      textSecondary: '#B2B2BC',
      border: '#37373E',
      primary: '#FF8A85',
      onPrimary: '#2B0507',
      celebration: '#FFD040',
      onCelebration: '#1B1B1F',
      error: '#FFB3AC',
    },
  },
  plumApricot: {
    label: 'Plum and apricot',
    light: {
      background: '#F7F1F6',
      surface: '#FFFFFF',
      tint: '#F0DCEB',
      textPrimary: '#2E1229',
      textSecondary: '#6A4F64',
      border: '#E3D3DF',
      primary: '#7A2464',
      onPrimary: '#FFFFFF',
      celebration: '#FFB45E',
      onCelebration: '#2E1229',
      error: '#A8281E',
    },
    dark: {
      background: '#180C16',
      surface: '#281726',
      tint: '#45243F',
      textPrimary: '#FCF0F9',
      textSecondary: '#CBAFC4',
      border: '#432C3F',
      primary: '#F2A0DA',
      onPrimary: '#2E0C26',
      celebration: '#FFB45E',
      onCelebration: '#2E1229',
      error: '#FFA198',
    },
  },
  tealPink: {
    label: 'Teal and pink',
    light: {
      background: '#EBF5F5',
      surface: '#FFFFFF',
      tint: '#D0E9E9',
      textPrimary: '#0D2C30',
      textSecondary: '#44636A',
      border: '#C7DCDD',
      primary: '#0A6870',
      onPrimary: '#FFFFFF',
      celebration: '#FF9DBB',
      onCelebration: '#3A0A1C',
      error: '#A8281E',
    },
    dark: {
      background: '#08191C',
      surface: '#10282C',
      tint: '#1A3F45',
      textPrimary: '#E9F8F8',
      textSecondary: '#9FBFC3',
      border: '#24474C',
      primary: '#6FD3D8',
      onPrimary: '#06201F',
      celebration: '#FF9DBB',
      onCelebration: '#3A0A1C',
      error: '#FFA198',
    },
  },
  inkLime: {
    label: 'Ink and lime',
    light: {
      background: '#F2F3EF',
      surface: '#FFFFFF',
      tint: '#E1E4DA',
      textPrimary: '#181A15',
      textSecondary: '#56594F',
      border: '#D7DACF',
      primary: '#24271F',
      onPrimary: '#FFFFFF',
      celebration: '#C4EE4B',
      onCelebration: '#181A15',
      error: '#A8281E',
    },
    dark: {
      background: '#10110E',
      surface: '#1C1E19',
      tint: '#33372B',
      textPrimary: '#F4F6EF',
      textSecondary: '#B2B6A8',
      border: '#363A30',
      primary: '#E4E8DA',
      onPrimary: '#181A15',
      celebration: '#C4EE4B',
      onCelebration: '#181A15',
      error: '#FFA198',
    },
  },
} satisfies Record<string, { label: string; light: Palette; dark: Palette }>

/** The default palette, used by every screen on this surface. */
export const light: Palette = palettes.tealPink.light
export const dark: Palette = palettes.tealPink.dark

export const radius = {
  card: '10px',
  sheet: '20px',
  field: '10px',
  chip: '8px',
}

export const typography = {
  /** The large condensed dates. */
  numeral: 'font-numeral',
  display: 'font-title text-[30px] font-bold tracking-[-0.3px]',
  headline: 'font-title text-[22px] font-bold tracking-[-0.2px]',
  title: 'text-[18px] font-bold tracking-[-0.2px]',
  body: 'text-[14px]',
  caption: 'text-[12px]',
  label: 'text-[15px] font-bold',
}

export const relationshipFilters = ['All', 'Today', 'This week', 'This month', 'Family', 'Friend', 'Colleague', 'Other']

export const reminderPeriods = [0, 1, 3, 7, 14, 30]

export const reminderLabel = (days: number) =>
  days === 0 ? 'On birthday' : days === 1 ? '1 day before' : `${days} days before`

export const countdownLabel = (days: number) =>
  days === 0 ? 'Today' : days === 1 ? 'Tomorrow' : `${days} days`
