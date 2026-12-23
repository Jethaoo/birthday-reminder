import type { ReactNode } from 'react'

import {
  Avatar,
  BigDate,
  BottomNav,
  CalendarPage,
  Card,
  Chip,
  Label,
  PrimaryButton,
  RuledHeading,
  ScreenFrame,
  SecondaryButton,
  SectionHeader,
  TextButton,
  Toggle,
} from '../components'
import { light, palettes, reminderLabel, typography } from '../theme'

const p = light

function SettingsRow({ title, sub, trailing }: { title: string; sub?: string; trailing: ReactNode }) {
  return (
    <div className="flex items-center justify-between py-3.5" style={{ borderBottom: `1px solid ${p.border}` }}>
      <span>
        <b className="block text-[15px]">{title}</b>
        {sub ? (
          <span className="text-[14px]" style={{ color: p.textSecondary }}>
            {sub}
          </span>
        ) : null}
      </span>
      {trailing}
    </div>
  )
}

export function SettingsScreen() {
  return (
    <ScreenFrame title="Settings" sub="Account, notifications, app">
      <h1 className={`mb-4 ${typography.display}`}>Settings</h1>
      <CalendarPage>
        <div className="flex items-center gap-3.5 p-4">
          <Avatar person={{ initials: 'JD' }} size={52} />
          <span className="flex-1">
            <b className="block text-[18px]">Jordan Davis</b>
            <span className="text-[14px]" style={{ color: p.textSecondary }}>
              jordan@example.com
            </span>
          </span>
          <span>›</span>
        </div>
      </CalendarPage>
      <section className="mt-6">
        <RuledHeading title="Notifications" />
        <SettingsRow title="Birthday reminders" sub="Advance reminders you configured" trailing={<Toggle on />} />
        <SettingsRow title="Today's birthdays" trailing={<Toggle on />} />
        <SettingsRow title="Tomorrow reminders" trailing={<Toggle on />} />
        <SettingsRow title="Notification sound" trailing={<Toggle on />} />
        <SettingsRow
          title="Reminder & notification settings"
          sub={`Default: ${reminderLabel(7)} at 9:00 AM`}
          trailing={<span>›</span>}
        />
      </section>
      <section className="mt-6 mb-6">
        <RuledHeading title="App" />
        <SettingsRow title="Theme" sub="System · Teal and pink" trailing={<span>›</span>} />
        <SettingsRow title="Home screen widgets" sub="See your countdowns without opening the app" trailing={<span>›</span>} />
        <SettingsRow title="About Birthday Reminder" trailing={<span>›</span>} />
      </section>
      <SecondaryButton>Log out</SecondaryButton>
      <BottomNav active="Settings" />
    </ScreenFrame>
  )
}

export function AccountScreen() {
  return (
    <ScreenFrame title="Account" sub="Name, timezone, password, deletion">
      <h1 className={typography.display}>Account</h1>
      <div className="mt-5 space-y-4 text-[14px]">
        {[
          ['Name', 'Jordan Davis'],
          ['Email', 'jordan@example.com'],
          ['Timezone', 'Asia/Kuala_Lumpur'],
        ].map(([label, value]) => (
          <div key={label}>
            <span className="text-[12px] font-semibold" style={{ color: p.textSecondary }}>
              {label}
            </span>
            <div
              className="mt-2 rounded-[10px] px-4 py-3"
              style={{
                background: label === 'Name' ? p.surface : p.tint,
                border: `1px solid ${p.border}`,
              }}
            >
              {value}
            </div>
          </div>
        ))}
        <PrimaryButton>Save changes</PrimaryButton>
        <div style={{ border: `1px solid ${p.border}`, borderRadius: '14px' }}>
          <p className="py-3.5 text-center text-[13px] font-bold">Change password</p>
        </div>
      </div>
      <div className="mt-8">
        <p className="text-[16px] font-bold" style={{ color: p.error }}>
          Danger zone
        </p>
        <p className="mt-1.5 text-[12px]" style={{ color: p.textSecondary }}>
          Deleting your account removes your birthdays, reminders, device registrations and photos.
        </p>
        <div className="mt-3" style={{ border: `1px solid ${p.error}`, borderRadius: '14px' }}>
          <p className="py-3.5 text-center text-[13px] font-bold" style={{ color: p.error }}>
            Delete account
          </p>
        </div>
      </div>
    </ScreenFrame>
  )
}

export function NotificationSettingsScreen() {
  return (
    <ScreenFrame title="Notification settings" sub="Default reminder, delivery, test push">
      <h1 className={typography.display}>Notifications</h1>
      <div className="mt-5 space-y-4">
        <div>
          <span className="text-[12px] font-semibold" style={{ color: p.textSecondary }}>
            Default reminder
          </span>
          <div
            className="mt-2 rounded-[10px] px-4 py-3 text-[14px]"
            style={{ background: p.surface, border: `1px solid ${p.border}` }}
          >
            {reminderLabel(7)} ▾
          </div>
        </div>
        <div>
          <span className="text-[12px] font-semibold" style={{ color: p.textSecondary }}>
            Time
          </span>
          <div
            className="mt-2 flex justify-between rounded-[10px] px-4 py-3 text-[14px]"
            style={{ background: p.surface, border: `1px solid ${p.border}` }}
          >
            9:00 AM <span style={{ color: p.textSecondary }}>🕘</span>
          </div>
        </div>
        <div className="flex flex-wrap gap-2">
          {[0, 1, 3, 7, 14, 30].map((days) => (
            <Chip key={days} active={days === 7}>
              {reminderLabel(days)}
            </Chip>
          ))}
        </div>
        <Card className="!p-0">
          <div className="divide-y" style={{ borderColor: p.border }}>
            {[
              ['Birthday reminders', true],
              ['Notification sound', true],
            ].map(([label, on]) => (
              <div key={label as string} className="flex items-center justify-between px-4 py-3.5">
                <span className="text-[14px]">{label as string}</span>
                <Toggle on={on as boolean} />
              </div>
            ))}
          </div>
        </Card>
        <div style={{ border: `1px solid ${p.border}`, borderRadius: '14px' }}>
          <p className="py-3.5 text-center text-[13px] font-bold">Send a test notification</p>
        </div>
        <p className="text-[11px]" style={{ color: p.textSecondary }}>
          Test notifications are only available outside production.
        </p>
      </div>
    </ScreenFrame>
  )
}

export function AppearanceScreen() {
  return (
    <ScreenFrame title="Appearance" sub="Mode, then one of five palettes">
      <h1 className={typography.title}>Appearance</h1>
      <h2 className={`mt-7 mb-3 ${typography.title}`}>Mode</h2>
      <div
        className="grid grid-cols-3 overflow-hidden rounded-[10px] text-center text-[14px] font-bold"
        style={{ background: p.surface, border: `1px solid ${p.border}` }}
      >
        {['System', 'Light', 'Dark'].map((mode, index) => (
          <span
            key={mode}
            className="py-3"
            style={index === 0 ? { background: p.primary, color: p.onPrimary } : { borderLeft: `1px solid ${p.border}` }}
          >
            {mode}
          </span>
        ))}
      </div>
      <h2 className={`mt-7 mb-1 ${typography.title}`}>Colours</h2>
      {Object.values(palettes).map((choice) => (
        <div
          key={choice.label}
          className="flex items-center gap-4 py-2.5"
          style={{ borderBottom: `1px solid ${p.border}` }}
        >
          <span
            className="w-[58px] overflow-hidden rounded-[6px]"
            style={{ background: choice.light.surface, border: `1px solid ${p.border}` }}
          >
            <span className="block h-3" style={{ background: choice.light.primary }} />
            <span className="flex items-center justify-center gap-1.5 py-2">
              <BigDate size={20} color={choice.light.textPrimary}>
                23
              </BigDate>
              <span className="h-3.5 w-3.5 rounded-[4px]" style={{ background: choice.light.celebration }} />
            </span>
          </span>
          <b className="flex-1 text-[15px]">{choice.label}</b>
          <span style={{ color: p.primary }}>{choice === palettes.tealPink ? '◉' : '○'}</span>
        </div>
      ))}
      <p className="mt-4 text-[14px]" style={{ color: p.textSecondary }}>
        Your home screen widgets change too. The app icon stays the same.
      </p>
    </ScreenFrame>
  )
}

function WidgetPage({ strip, count, name, detail }: { strip: string; count?: number; name: string; detail: string }) {
  return (
    <span className="flex h-[136px] w-[136px] shrink-0 flex-col">
      <span
        className="px-3.5 py-1.5 text-[13px] font-bold"
        style={
          count === undefined
            ? { background: p.celebration, color: p.onCelebration }
            : { background: p.primary, color: p.onPrimary }
        }
      >
        {strip}
      </span>
      <span className="flex flex-1 flex-col justify-between px-3.5 py-2">
        {count === undefined ? (
          <span className="text-[30px] leading-tight">🎂</span>
        ) : (
          <span className="text-[14px]">
            <b className="text-[42px] leading-none">{count}</b> days
          </span>
        )}
        <span className="text-[12px]" style={{ color: p.textSecondary }}>
          <b className="block text-[15px]" style={{ color: p.textPrimary }}>
            {name}
          </b>
          {detail}
        </span>
      </span>
    </span>
  )
}

/** The widgets use the phone's own font; Android cannot load the bundled one. */
export function HomeWidgetsScreen() {
  const frame = { background: p.surface, border: `1px solid ${p.border}`, fontFamily: 'Roboto, Arial, sans-serif' }
  const beside = 'flex flex-1 flex-col justify-around px-3.5 py-2 text-[13px]'
  const add = (title: string, sub: string) => (
    <div className="mt-2 mb-6 flex items-center justify-between">
      <span>
        <b className="block text-[15px]">{title}</b>
        <span className="text-[13px]" style={{ color: p.textSecondary }}>
          {sub}
        </span>
      </span>
      <PrimaryButton full={false}>+ Add</PrimaryButton>
    </div>
  )
  return (
    <ScreenFrame title="Home screen widgets" sub="Preview each widget and add it">
      <h1 className={`mb-6 ${typography.title}`}>Home screen widgets</h1>
      <div className="mx-auto w-[138px] overflow-hidden rounded-[20px]" style={frame}>
        <WidgetPage strip="Mon 5 Oct" count={12} name="Alex Lim" detail="Turns 31" />
      </div>
      {add('Next birthday', 'Small square, one person')}
      <div className="mx-auto flex w-[300px] overflow-hidden rounded-[20px]" style={frame}>
        <WidgetPage strip="Mon 5 Oct" count={12} name="Alex Lim" detail="Turns 31" />
        <span className={beside} style={{ borderLeft: `1px solid ${p.border}` }}>
          <span>
            <b className="block">Jason Lee</b>
            <b style={{ color: p.primary }}>19 days</b> · 12 Oct
          </span>
          <span className="pt-2" style={{ borderTop: `1px solid ${p.border}` }}>
            <b className="block">Maya Patel</b>
            <b style={{ color: p.primary }}>25 days</b> · 18 Oct
          </span>
        </span>
      </div>
      {add('Next 3 birthdays', 'Wide, the three nearest')}
      <div className="mx-auto flex w-[300px] overflow-hidden rounded-[20px]" style={frame}>
        <WidgetPage strip="Today" name="Sarah Tan" detail="Turns 26" />
        <span className={beside} style={{ borderLeft: `1px solid ${p.border}` }}>
          <span className="text-[12px]" style={{ color: p.textSecondary }}>
            Next up
          </span>
          <span>
            <b className="block">Alex Lim</b>5 Oct · turns 31
            <b className="block" style={{ color: p.primary }}>
              In 12 days
            </b>
          </span>
        </span>
      </div>
      {add('Today & next', 'Wide, today and who follows')}
    </ScreenFrame>
  )
}

export function AboutScreen() {
  return (
    <ScreenFrame title="About" sub="Version, privacy, terms">
      <span className="text-[40px]">🎂</span>
      <h1 className={`mt-3 ${typography.display} text-[26px]`}>Birthday Reminder</h1>
      <p className="mt-1 text-[12px]" style={{ color: p.textSecondary }}>
        Version 1.0.0
      </p>
      <p className="mt-5 text-[14px]" style={{ color: p.textSecondary }}>
        Save the birthdays that matter, get a reminder before the day and keep gift ideas in one place. Your birthdays are
        stored in your account so they follow you to every device you sign in on.
      </p>
      <div className="mt-6">
        <Card className="!p-0">
          <div className="divide-y" style={{ borderColor: p.border }}>
            {[
              ['Privacy policy', 'How your data is handled'],
              ['Terms of service', 'Rules for using the app'],
            ].map(([title, sub]) => (
              <div key={title} className="px-4 py-3.5">
                <b className="block text-[15px]">{title}</b>
                <span className="text-[12px]" style={{ color: p.textSecondary }}>
                  {sub}
                </span>
              </div>
            ))}
          </div>
        </Card>
      </div>
      <p className="mt-4 text-[12px]" style={{ color: p.textSecondary }}>
        Reminders are delivered by push notification. Times are interpreted in your timezone, and 29 February birthdays
        are celebrated on 28 February in non-leap years.
      </p>
      <div className="mt-6">
        <SectionHeader title="Design tokens" />
        <div className="space-y-2 text-[12px]">
          {Object.entries(light)
            .map(([key, value]) => (
              <div key={key} className="flex items-center justify-between">
                <span className="font-mono">{key}</span>
                <span className="flex items-center gap-2">
                  <span className="h-4 w-4 rounded" style={{ background: value as string, border: `1px solid ${p.border}` }} />
                  <span className="font-mono">{value as string}</span>
                </span>
              </div>
            ))}
        </div>
      </div>
      <div className="mt-4">
        <TextButton>Back</TextButton>
      </div>
    </ScreenFrame>
  )
}
