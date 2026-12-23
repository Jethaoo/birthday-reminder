import type { ReactNode } from 'react'
import { ageOf, type Person } from './data'
import { countdownLabel, light, radius, reminderLabel, typography, type Palette } from './theme'

export function Avatar({
  person,
  size = 48,
  palette = light,
}: {
  person: Pick<Person, 'initials'>
  size?: number
  palette?: Palette
}) {
  return (
    <span
      className="grid shrink-0 place-items-center rounded-full font-semibold"
      style={{
        width: size,
        height: size,
        background: palette.tint,
        color: palette.textPrimary,
        fontSize: Math.round(size * 0.32),
      }}
      aria-hidden="true"
    >
      {person.initials}
    </span>
  )
}

/** Marks a birthday that is today. Nothing else uses the birthday colour. */
export function TodayTag({ palette = light }: { palette?: Palette }) {
  return (
    <span
      className="rounded-[4px] px-2.5 py-1 text-[13px] font-bold"
      style={{ background: palette.celebration, color: palette.onCelebration }}
    >
      Today
    </span>
  )
}

/** A page from a tear-off calendar, with the next pages showing underneath. */
export function CalendarPage({
  start,
  end,
  children,
  palette = light,
  celebrating = false,
}: {
  start?: ReactNode
  end?: ReactNode
  children: ReactNode
  palette?: Palette
  celebrating?: boolean
}) {
  return (
    <div
      className="mb-1.5"
      style={{
        borderRadius: radius.card,
        boxShadow: `0 5px 0 -1px ${palette.border}, 0 9px 0 -3px ${palette.border}`,
      }}
    >
      <div className="overflow-hidden" style={{ background: palette.surface, borderRadius: radius.card }}>
        {start || end ? (
          <div
            className="flex min-h-[42px] items-center justify-between gap-3 px-[18px] py-2 text-[15px] font-bold"
            style={{
              background: celebrating ? palette.celebration : palette.primary,
              color: celebrating ? palette.onCelebration : palette.onPrimary,
            }}
          >
            <span>{start}</span>
            <span>{end}</span>
          </div>
        ) : null}
        {children}
      </div>
    </div>
  )
}

/** A date in the condensed calendar numerals. */
export function BigDate({ children, size, color }: { children: ReactNode; size: number; color?: string }) {
  return (
    <span className={typography.numeral} style={{ fontSize: size, color }}>
      {children}
    </span>
  )
}

export function Card({
  children,
  palette = light,
  className = '',
}: {
  children: ReactNode
  palette?: Palette
  className?: string
}) {
  return (
    <div
      className={`p-4 ${className}`}
      style={{ background: palette.surface, border: `1px solid ${palette.border}`, borderRadius: radius.card }}
    >
      {children}
    </div>
  )
}

export function Label({ children, palette = light }: { children: ReactNode; palette?: Palette }) {
  return (
    <p className={typography.label} style={{ color: palette.textPrimary }}>
      {children}
    </p>
  )
}

export function PrimaryButton({
  children,
  palette = light,
  full = true,
  onClick,
  type = 'button',
  disabled,
}: {
  children: ReactNode
  palette?: Palette
  full?: boolean
  onClick?: () => void
  type?: 'button' | 'submit'
  disabled?: boolean
}) {
  return (
    <button
      type={type}
      onClick={onClick}
      disabled={disabled}
      className={`${full ? 'w-full' : ''} rounded-[10px] px-5 py-3.5 text-[14px] font-bold transition disabled:opacity-50`}
      style={{ background: palette.primary, color: palette.onPrimary }}
    >
      {children}
    </button>
  )
}

export function SecondaryButton({
  children,
  palette = light,
  full = true,
  onClick,
}: {
  children: ReactNode
  palette?: Palette
  full?: boolean
  onClick?: () => void
}) {
  return (
    <button
      type="button"
      onClick={onClick}
      className={`${full ? 'w-full' : ''} rounded-[10px] px-5 py-3.5 text-[14px] font-bold`}
      style={{ border: `1px solid ${palette.border}`, color: palette.textPrimary, background: 'transparent' }}
    >
      {children}
    </button>
  )
}

export function TextButton({ children, palette = light, onClick }: { children: ReactNode; palette?: Palette; onClick?: () => void }) {
  return (
    <button type="button" onClick={onClick} className="text-[13px] font-bold" style={{ color: palette.primary }}>
      {children}
    </button>
  )
}

export function Field({
  label,
  value,
  hint,
  palette = light,
  type = 'text',
  helper,
  readOnly,
}: {
  label: string
  value?: string
  hint?: string
  palette?: Palette
  type?: string
  helper?: string
  readOnly?: boolean
}) {
  return (
    <label className="block">
      <span className="text-[12px] font-semibold" style={{ color: palette.textSecondary }}>
        {label}
      </span>
      <input
        type={type}
        defaultValue={value}
        placeholder={hint}
        readOnly={readOnly}
        className="mt-2 w-full rounded-[10px] px-4 py-3 text-[14px] outline-none"
        style={{
          background: readOnly ? palette.tint : palette.surface,
          border: `1px solid ${palette.border}`,
          color: palette.textPrimary,
        }}
      />
      {helper ? (
        <span className="mt-1 block text-[11px]" style={{ color: palette.textSecondary }}>
          {helper}
        </span>
      ) : null}
    </label>
  )
}

export function Toggle({ on, palette = light, label }: { on: boolean; palette?: Palette; label?: string }) {
  return (
    <span className="flex items-center gap-2">
      {label ? <span className="text-[13px]">{label}</span> : null}
      <span
        className="flex h-6 w-11 items-center rounded-full p-0.5"
        style={{ background: on ? palette.primary : palette.textSecondary }}
        role="switch"
        aria-checked={on}
      >
        <span
          className="h-5 w-5 rounded-full bg-white shadow transition"
          style={{ transform: on ? 'translateX(20px)' : 'none' }}
        />
      </span>
    </span>
  )
}

export function ScreenFrame({
  title,
  children,
  palette = light,
  dark = false,
  sub,
}: {
  title: string
  children: ReactNode
  palette?: Palette
  dark?: boolean
  sub?: string
}) {
  return (
    <figure className="w-[390px] shrink-0">
      <figcaption className="mb-2">
        <span className="block text-[13px] font-bold" style={{ color: light.textPrimary }}>
          {title}
        </span>
        {sub ? (
          <span className="block text-[11px]" style={{ color: light.textSecondary }}>
            {sub}
          </span>
        ) : null}
      </figcaption>
      <div
        className={dark ? 'dark' : undefined}
        style={{ background: palette.background, border: `1px solid ${light.border}` }}
      >
        <div className="flex h-[780px] flex-col overflow-y-auto px-5 py-5 [&>*]:shrink-0" style={{ color: palette.textPrimary }}>
          {children}
        </div>
      </div>
    </figure>
  )
}

/** Attached to the bottom edge, with Add in the middle of every tab. */
export function BottomNav({ active, palette = light }: { active: string; palette?: Palette }) {
  const tab = (icon: string, item: string) => (
    <span
      className="grid flex-1 place-items-center gap-1 text-[12px]"
      style={{
        color: active === item ? palette.primary : palette.textSecondary,
        fontWeight: active === item ? 700 : 500,
      }}
    >
      <span className="text-[18px] leading-none">{icon}</span>
      {item}
    </span>
  )
  return (
    <nav
      className="sticky -bottom-5 -mx-5 mt-auto -mb-5 flex items-center px-1 py-2.5"
      style={{ background: palette.surface, borderTop: `1px solid ${palette.border}` }}
    >
      {tab('⌂', 'Home')}
      {tab('✦', 'Birthdays')}
      <span
        className="grid h-[50px] w-[50px] place-items-center rounded-[10px] text-[26px]"
        style={{ background: palette.primary, color: palette.onPrimary }}
        aria-label="Add birthday"
      >
        +
      </span>
      {tab('▦', 'Calendar')}
      {tab('⚙', 'Settings')}
    </nav>
  )
}

/** A heading over a ruled list, such as a month or a Settings group. */
export function RuledHeading({ title, trailing, palette = light }: { title: string; trailing?: string; palette?: Palette }) {
  return (
    <div className="flex items-baseline justify-between pb-1.5" style={{ borderBottom: `2px solid ${palette.textPrimary}` }}>
      <h2 className={typography.title}>{title}</h2>
      {trailing ? (
        <span className="text-[14px]" style={{ color: palette.textSecondary }}>
          {trailing}
        </span>
      ) : null}
    </div>
  )
}

export function SectionHeader({
  title,
  trailing,
  palette = light,
}: {
  title: string
  trailing?: ReactNode
  palette?: Palette
}) {
  return (
    <div className="mb-3 flex items-center justify-between">
      <h2 className={typography.title} style={{ color: palette.textPrimary }}>
        {title}
      </h2>
      {trailing}
    </div>
  )
}

/** One person in a list, led by the date of their next birthday. */
export function BirthdayRow({
  person,
  palette = light,
  showMonth = false,
  showDate = true,
}: {
  person: Person
  palette?: Palette
  /** For lists that are not already under a month heading. */
  showMonth?: boolean
  /** False where the date is in the heading; the avatar leads instead. */
  showDate?: boolean
}) {
  const age = ageOf(person)
  const details = [showMonth ? person.monthName : person.relationship, age ? `turns ${age}` : null]
  return (
    <div className="flex items-center gap-3.5 py-3" style={{ borderBottom: `1px solid ${palette.border}` }}>
      {showDate ? (
        <span className="grid w-[50px] place-items-center gap-1">
          <BigDate size={36}>{person.nextDay ?? person.day}</BigDate>
          <span className="text-[12px] font-medium" style={{ color: palette.textSecondary }}>
            {person.weekday}
          </span>
        </span>
      ) : (
        <Avatar person={person} palette={palette} size={44} />
      )}
      <span className="flex-1">
        <b className="block text-[16px]">{person.name}</b>
        <span className="text-[14px]" style={{ color: palette.textSecondary }}>
          {details.filter(Boolean).join(' · ')}
        </span>
      </span>
      {person.days === 0 ? (
        <TodayTag palette={palette} />
      ) : (
        <span className="text-[14px] font-bold" style={{ color: palette.primary }}>
          {countdownLabel(person.days)}
        </span>
      )}
    </div>
  )
}

/** Leads Home: whoever has a birthday today, or whoever is next. */
export function LeadPage({ person, palette = light }: { person: Person; palette?: Palette }) {
  const isToday = person.days === 0
  const age = ageOf(person)
  return (
    <CalendarPage
      start={weekdayNames[person.weekday]}
      end={person.monthName}
      celebrating={isToday}
      palette={palette}
    >
      <div className="flex items-center gap-5 px-[18px] py-5">
        <BigDate size={122}>{person.day}</BigDate>
        <span className="space-y-1.5">
          <span className="block text-[14px]" style={{ color: palette.textSecondary }}>
            {isToday ? 'Birthday today' : 'Next birthday'}
          </span>
          <b className="block text-[20px] leading-tight">{person.name}</b>
          <span className="block text-[14px]">
            {[isToday ? null : countdownLabel(person.days), age ? `${isToday ? 'Turns' : 'turns'} ${age}` : null]
              .filter(Boolean)
              .join(' · ')}
          </span>
          <span className="block text-[14px] font-bold" style={{ color: palette.primary }}>
            View details →
          </span>
        </span>
      </div>
    </CalendarPage>
  )
}

const weekdayNames: Record<string, string> = {
  Mon: 'Monday',
  Tue: 'Tuesday',
  Wed: 'Wednesday',
  Thu: 'Thursday',
  Fri: 'Friday',
  Sat: 'Saturday',
  Sun: 'Sunday',
}

/** The next seven days, with whoever has a birthday sitting on their day. */
export function WeekStrip({ initials, palette = light }: { initials: Record<number, string>; palette?: Palette }) {
  return (
    <div className="flex">
      {['Wed', 'Thu', 'Fri', 'Sat', 'Sun', 'Mon', 'Tue'].map((weekday, offset) => {
        const day = 23 + offset
        const celebrating = offset === 0 && initials[day] !== undefined
        return (
          <span
            key={weekday}
            className="flex min-h-[86px] flex-1 flex-col items-center rounded-[8px] py-2 text-[12px]"
            style={{
              background: celebrating ? palette.celebration : offset === 0 ? palette.tint : 'transparent',
              color: celebrating ? palette.onCelebration : palette.textSecondary,
            }}
          >
            {weekday}
            <b className="font-title text-[20px]" style={{ color: celebrating ? palette.onCelebration : palette.textPrimary }}>
              {day}
            </b>
            {initials[day] ? (
              <span
                className="mt-1 grid h-7 w-7 place-items-center rounded-full text-[10px] font-bold"
                style={{ background: palette.textPrimary, color: palette.background }}
              >
                {initials[day]}
              </span>
            ) : null}
          </span>
        )
      })}
    </div>
  )
}

export function EmptyState({
  emoji = '🎂',
  title,
  message,
  palette = light,
  action,
}: {
  emoji?: string
  title: string
  message?: string
  palette?: Palette
  action?: ReactNode
}) {
  return (
    <div className="flex flex-col items-center px-6 py-10 text-center">
      <span className="text-[40px]">{emoji}</span>
      <p className="mt-4 text-[16px] font-bold" style={{ color: palette.textPrimary }}>
        {title}
      </p>
      {message ? (
        <p className="mt-2 text-[13px]" style={{ color: palette.textSecondary }}>
          {message}
        </p>
      ) : null}
      {action ? <div className="mt-5 w-full">{action}</div> : null}
    </div>
  )
}

export function ErrorState({
  palette = light,
  title = 'Something went wrong',
  message,
}: {
  palette?: Palette
  title?: string
  message: string
}) {
  return (
    <div className="flex flex-col items-center px-6 py-10 text-center">
      <span className="text-[36px]">😕</span>
      <p className="mt-4 text-[16px] font-bold" style={{ color: palette.textPrimary }}>
        {title}
      </p>
      <p className="mt-2 text-[13px]" style={{ color: palette.textSecondary }}>
        {message}
      </p>
      <div className="mt-5 w-full">
        <PrimaryButton palette={palette}>Try again</PrimaryButton>
      </div>
    </div>
  )
}

export function Skeleton({ rows = 4, palette = light }: { rows?: number; palette?: Palette }) {
  return (
    <div className="space-y-3">
      {Array.from({ length: rows }).map((_, index) => (
        <div
          key={index}
          className="h-[72px] animate-pulse rounded-[10px]"
          style={{ background: palette.tint }}
        />
      ))}
    </div>
  )
}

export function Dialog({
  title,
  message,
  confirmLabel = 'Delete',
  cancelLabel = 'Cancel',
  palette = light,
  destructive = true,
}: {
  title: string
  message: string
  confirmLabel?: string
  cancelLabel?: string
  palette?: Palette
  destructive?: boolean
}) {
  return (
    <div
      className="rounded-[10px] p-5"
      style={{ background: palette.surface, border: `1px solid ${palette.border}` }}
    >
      <p className="text-[16px] font-bold" style={{ color: palette.textPrimary }}>
        {title}
      </p>
      <p className="mt-2 text-[13px]" style={{ color: palette.textSecondary }}>
        {message}
      </p>
      <div className="mt-5 flex justify-end gap-4 text-[13px] font-bold">
        <button style={{ color: palette.textSecondary }}>{cancelLabel}</button>
        <button style={{ color: destructive ? palette.error : palette.primary }}>{confirmLabel}</button>
      </div>
    </div>
  )
}

export function NotificationPreview({
  title,
  body,
  palette = light,
}: {
  title: string
  body: string
  palette?: Palette
}) {
  return (
    <div
      className="flex gap-3 rounded-[10px] p-4"
      style={{ background: palette.surface, border: `1px solid ${palette.border}` }}
    >
      <span className="grid h-10 w-10 shrink-0 place-items-center rounded-[10px] text-[18px]" style={{ background: palette.tint }}>
        🎂
      </span>
      <span>
        <b className="block text-[13px]" style={{ color: palette.textPrimary }}>
          {title}
        </b>
        <span className="text-[12px] whitespace-pre-line" style={{ color: palette.textSecondary }}>
          {body}
        </span>
      </span>
    </div>
  )
}

export function ReminderRow({ reminder, palette = light }: { reminder: Person['reminders'][number]; palette?: Palette }) {
  return (
    <div className="flex items-center gap-3 py-3" style={{ borderBottom: `1px solid ${palette.border}` }}>
      <span style={{ color: palette.primary }}>♪</span>
      <span className="flex-1">
        <b className="block text-[15px]">{reminderLabel(reminder.daysBefore)}</b>
        <span className="text-[14px]" style={{ color: palette.textSecondary }}>
          {reminder.time}
        </span>
      </span>
      <Toggle on={reminder.enabled} palette={palette} />
      <span style={{ color: palette.textSecondary }}>✕</span>
    </div>
  )
}

export function Chip({ children, palette = light, active = false }: { children: ReactNode; palette?: Palette; active?: boolean }) {
  return (
    <span
      className="rounded-[8px] px-4 py-2 text-[14px] font-medium whitespace-nowrap"
      style={{
        background: active ? palette.textPrimary : palette.surface,
        color: active ? palette.background : palette.textPrimary,
        border: `1px solid ${active ? palette.textPrimary : palette.border}`,
      }}
    >
      {children}
    </span>
  )
}
