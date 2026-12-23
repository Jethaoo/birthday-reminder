import type { ReactNode } from 'react'
import {
  Avatar,
  BirthdayRow,
  CalendarPage,
  Card,
  Chip,
  Dialog,
  Label,
  NotificationPreview,
  PrimaryButton,
  ScreenFrame,
  SecondaryButton,
  SectionHeader,
  Skeleton,
  TextButton,
  TodayTag,
  Toggle,
} from './components'
import { people } from './data'
import {
  AddBirthdayScreen,
  BirthdaysNoResultsScreen,
  BirthdaysScreen,
  BirthdayDetailsScreen,
  CalendarScreen,
  ContactImportScreen,
  CountdownReferenceScreen,
  DatePickerSheet,
  EditBirthdayScreen,
  HomeEmptyScreen,
  HomeScreen,
  ReminderEditorScreen,
} from './screens/main'
import {
  ForgotPasswordScreen,
  LoginScreen,
  RegisterScreen,
  ResetPasswordScreen,
  WelcomeScreen,
} from './screens/auth'
import {
  AboutScreen,
  AccountScreen,
  AppearanceScreen,
  HomeWidgetsScreen,
  NotificationSettingsScreen,
  SettingsScreen,
} from './screens/settings'
import {
  DialogsScreen,
  EmptyStatesScreen,
  ErrorStatesScreen,
  LoadingStatesScreen,
  NotificationsScreen,
  SuccessScreen,
} from './screens/states'
import { CropPhotoScreen, PhotoSourceSheet, PhotoViewerScreen } from './screens/photos'
import { light, palettes, radius, typography, type Palette } from './theme'

function Section({
  id,
  title,
  description,
  children,
}: {
  id: string
  title: string
  description: string
  children: ReactNode
}) {
  return (
    <section id={id} className="border-t border-[#C7DCDD] px-8 py-10 first:border-t-0">
      <header className="mb-6 max-w-3xl">
        <h2 className="font-title text-[26px] font-bold tracking-[-0.8px] text-[#0D2C30]">{title}</h2>
        <p className="mt-2 text-[14px] text-[#44636A]">{description}</p>
      </header>
      <div className="flex flex-wrap gap-8">{children}</div>
    </section>
  )
}

function PaletteColumn({ label, palette }: { label: string; palette: Palette }) {
  return (
    <div className="flex-1 rounded-[10px] p-3" style={{ background: palette.background, color: palette.textPrimary }}>
      <b className="text-[12px]">{label}</b>
      <div className="mt-2 space-y-1.5">
        {Object.entries(palette).map(([key, value]) => (
          <div key={key} className="flex items-center gap-2 text-[11px]">
            <span className="h-4 w-4 rounded" style={{ background: value, border: `1px solid ${palette.border}` }} />
            <span className="flex-1">{key}</span>
            <span className="font-mono">{value}</span>
          </div>
        ))}
      </div>
    </div>
  )
}

function TokenGrid() {
  return (
    <div className="flex flex-wrap gap-8">
      {Object.values(palettes).map((choice) => (
        <div key={choice.label} className="w-[420px]">
          <Label>
            {choice.label}
            {choice === palettes.tealPink ? ' (default)' : ''}
          </Label>
          <div className="mt-3 flex gap-2">
            <PaletteColumn label="Light" palette={choice.light} />
            <PaletteColumn label="Dark" palette={choice.dark} />
          </div>
        </div>
      ))}
      <div className="w-[420px]">
        <Label>Radii</Label>
        <div className="mt-3 space-y-1 font-mono text-[12px]">
          {Object.entries(radius).map(([key, value]) => (
            <div key={key}>
              {key}: {value}
            </div>
          ))}
        </div>
      </div>
    </div>
  )
}

function ComponentSheet() {
  return (
    <ScreenFrame title="Components" sub="Buttons, fields, chips, cards, feedback">
      <h1 className={typography.display}>Components</h1>
      <div className="mt-5 space-y-4">
        <PrimaryButton>Primary button</PrimaryButton>
        <SecondaryButton>Secondary button</SecondaryButton>
        <div className="flex flex-wrap items-center gap-3">
          <TextButton>Text button</TextButton>
          <Chip active>Selected chip</Chip>
          <Chip>Default chip</Chip>
        </div>
        <label className="block">
          <span className="text-[12px] font-semibold text-[#44636A]">Text field</span>
          <input
            className="mt-2 w-full rounded-[10px] px-4 py-3 text-[14px] outline-none"
            style={{ background: light.surface, border: `1px solid ${light.border}` }}
            placeholder="e.g. Sarah Tan"
          />
        </label>
        <Card>
          <div className="flex items-center justify-between">
            <span className="text-[14px]">Toggle</span>
            <Toggle on />
          </div>
        </Card>
        <Card>
          <Label>Card + label</Label>
          <p className="mt-2 text-[14px]">Body copy inside a card surface.</p>
        </Card>
        <div className="flex items-center gap-3">
          <TodayTag />
          <Avatar person={{ initials: 'ST' }} />
        </div>
        <CalendarPage start="Calendar page" end="September">
          <p className="p-4 text-[14px]">Leads Home, details, the form and the calendar.</p>
        </CalendarPage>
        <BirthdayRow person={people[1]} />
        <SectionHeader title="Section header" trailing={<TextButton>View all</TextButton>} />
        <Skeleton rows={2} />
        <Dialog title="Dialog" message="Used for confirmations and duplicate birthdays." />
        <NotificationPreview title="🎂 Birthday Reminder" body={"Sarah Tan's birthday is in 7 days.\n30 September"} />
      </div>
    </ScreenFrame>
  )
}

function FlowsSheet() {
  const flows: { title: string; steps: string[] }[] = [
    {
      title: '1. First-time user',
      steps: ['Welcome', 'Create account', 'Home', 'Add birthday', 'Save', 'Birthday on Home'],
    },
    {
      title: '2. Add birthday',
      steps: ['Home', 'Add button', 'Add birthday', 'Details', 'Save', 'Birthday details'],
    },
    {
      title: '3. Reminders',
      steps: ['Birthday details', 'Reminders', 'Add reminder', 'Pick day and time', 'Saved'],
    },
    {
      title: '4. Notification',
      steps: ['Cron engine', 'FCM push', 'Android notification', 'Tap', 'Birthday details'],
    },
    { title: '5. Calendar', steps: ['Calendar', 'Select date', 'Birthday list', 'Birthday details'] },
    {
      title: '6. Contact import',
      steps: ['Add birthday', 'Import from contacts', 'Select contacts', 'Import', 'Birthday list'],
    },
    {
      title: '7. Photo',
      steps: ['Add photo', 'Camera or library', 'Crop photo', 'Use photo', 'Upload', 'Avatar'],
    },
    {
      title: '8. View a photo',
      steps: ['Birthday details', 'Tap avatar', 'Full screen', 'Pinch to zoom', 'Close'],
    },
  ]

  return (
    <div className="flex flex-wrap gap-8">
      {flows.map((flow) => (
        <div key={flow.title} className="w-[260px]">
          <h3 className="text-[15px] font-bold text-[#0D2C30]">{flow.title}</h3>
          <ol className="mt-3 space-y-2">
            {flow.steps.map((step, index) => (
              <li key={step} className="flex items-center gap-3 text-[13px] text-[#0D2C30]">
                <span
                  className="grid h-6 w-6 place-items-center rounded-full text-[11px] font-bold"
                  style={{ background: light.tint }}
                >
                  {index + 1}
                </span>
                {step}
              </li>
            ))}
          </ol>
        </div>
      ))}
    </div>
  )
}

const navItems: [string, string][] = [
  ['design-system', 'Design system'],
  ['auth', 'Authentication'],
  ['main', 'Main app'],
  ['birthdays', 'Birthday management'],
  ['photos', 'Photos'],
  ['settings', 'Settings'],
  ['states', 'States'],
  ['dark', 'Dark theme'],
  ['flows', 'Flows'],
]

export default function DesignSurface() {
  return (
    <main className="min-h-screen bg-[#EBF5F5]">
      <header className="px-8 pt-10">
        <p className="text-[12px] font-bold tracking-[0.12em] text-[#44636A] uppercase">
          Birthday Reminder · V1 design surface
        </p>
        <h1 className="mt-3 font-title text-[38px] font-bold tracking-[-1.4px] text-[#0D2C30]">
          Every screen, state and token
        </h1>
        <p className="mt-3 max-w-3xl text-[15px] text-[#44636A]">
          The canonical visual language for the Flutter Android app: four tabs, the birthday lifecycle, reminders,
          contact import, settings and every state. AI birthday wishes are excluded from V1.
        </p>
        <nav className="mt-6 flex flex-wrap gap-3 text-[13px] font-bold text-[#0D2C30]">
          {navItems.map(([id, label]) => (
            <a key={id} href={`#${id}`} className="rounded-full border border-[#C7DCDD] bg-white px-3.5 py-2">
              {label}
            </a>
          ))}
        </nav>
      </header>

      <Section
        id="design-system"
        title="Design system"
        description="The five palettes in light and dark, the radii and the reusable component set."
      >
        <TokenGrid />
        <ComponentSheet />
      </Section>

      <Section
        id="auth"
        title="Authentication"
        description="Welcome, sign in, create account and password reset. Validation is inline, and reset responses never reveal whether an account exists."
      >
        <WelcomeScreen />
        <LoginScreen />
        <RegisterScreen />
        <ForgotPasswordScreen />
        <ResetPasswordScreen />
      </Section>

      <Section
        id="main"
        title="Main app"
        description="Home, Birthdays and Calendar, plus the countdown reference used across the app."
      >
        <HomeScreen />
        <HomeEmptyScreen />
        <BirthdaysScreen />
        <BirthdaysNoResultsScreen />
        <CalendarScreen />
        <CountdownReferenceScreen />
      </Section>

      <Section
        id="birthdays"
        title="Birthday management"
        description="Details, add, edit, reminder editing and contact import."
      >
        <BirthdayDetailsScreen />
        <AddBirthdayScreen />
        <DatePickerSheet />
        <EditBirthdayScreen />
        <ReminderEditorScreen />
        <ContactImportScreen />
      </Section>

      <Section
        id="photos"
        title="Photos"
        description="A private photo is picked, cropped to a square and only then uploaded. An avatar that already has one opens full screen instead."
      >
        <PhotoSourceSheet />
        <CropPhotoScreen />
        <PhotoViewerScreen />
      </Section>

      <Section
        id="settings"
        title="Settings"
        description="Account, notifications, appearance, home screen widgets and about."
      >
        <SettingsScreen />
        <AccountScreen />
        <NotificationSettingsScreen />
        <AppearanceScreen />
        <HomeWidgetsScreen />
        <AboutScreen />
      </Section>

      <Section
        id="states"
        title="States"
        description="Empty, loading, error, offline, dialogs, notifications and feedback."
      >
        <EmptyStatesScreen />
        <LoadingStatesScreen />
        <ErrorStatesScreen />
        <DialogsScreen />
        <NotificationsScreen />
        <SuccessScreen />
      </Section>

      <Section
        id="dark"
        title="Dark theme"
        description="The same screens rendered with the dark token set at the same density."
      >
        <HomeScreen dark />
        <BirthdayDetailsScreen dark />
      </Section>

      <Section id="flows" title="Flows" description="The six journeys the app must support in V1.">
        <FlowsSheet />
      </Section>

      <footer className="px-8 py-10 text-[12px] text-[#44636A]">
        Reference implementation of the visual language. The shipping app is the Flutter project in{' '}
        <span className="font-mono">app/</span>.
      </footer>
    </main>
  )
}
