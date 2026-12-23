import {
  Avatar,
  BigDate,
  BirthdayRow,
  BottomNav,
  CalendarPage,
  Card,
  Chip,
  Label,
  LeadPage,
  PrimaryButton,
  ReminderRow,
  RuledHeading,
  ScreenFrame,
  SecondaryButton,
  SectionHeader,
  TextButton,
  Toggle,
  WeekStrip,
} from '../components'
import { ageOf, contacts, people, todayPeople, upcomingPeople, type Person } from '../data'
import {
  countdownLabel,
  dark as darkPalette,
  light,
  relationshipFilters,
  reminderLabel,
  typography,
} from '../theme'

const p = light

export function HomeScreen({ dark = false }: { dark?: boolean }) {
  const palette = dark ? darkPalette : light
  // Dark shows the other lead: nobody today, so the next birthday takes the page.
  const lead = dark ? upcomingPeople[0] : todayPeople[0]
  const next = upcomingPeople.filter((person) => person !== lead).slice(0, 3)
  return (
    <ScreenFrame
      title="Home"
      sub={dark ? 'Dark, nobody has a birthday today' : 'A birthday today, the week, coming up'}
      palette={palette}
      dark={dark}
    >
      <header className="flex items-center justify-between">
        <h1 className={typography.display}>Good morning</h1>
        <Avatar person={{ initials: 'JD' }} palette={palette} />
      </header>
      <div className="mt-4">
        <LeadPage person={lead} palette={palette} />
      </div>
      <div className="mt-4">
        <WeekStrip initials={dark ? {} : { 23: 'ST' }} palette={palette} />
      </div>
      <section className="mt-5">
        <SectionHeader
          title="Coming up"
          palette={palette}
          trailing={<TextButton palette={palette}>View all</TextButton>}
        />
        {next.map((person) => (
          <BirthdayRow key={person.id} person={person} palette={palette} showMonth />
        ))}
      </section>
      <BottomNav active="Home" palette={palette} />
    </ScreenFrame>
  )
}

export function HomeEmptyScreen() {
  return (
    <ScreenFrame title="Home — empty" sub="No birthdays yet">
      <h1 className={typography.display}>Good morning</h1>
      <div className="mt-6 flex flex-col items-center px-2 py-8 text-center">
        <span className="text-[40px]">🎂</span>
        <p className="mt-4 text-[16px] font-bold">No birthdays yet</p>
        <p className="mt-2 text-[13px]" style={{ color: p.textSecondary }}>
          Add your first birthday and never forget an important date.
        </p>
        <div className="mt-5 w-full">
          <PrimaryButton>Add birthday</PrimaryButton>
        </div>
      </div>
      <BottomNav active="Home" />
    </ScreenFrame>
  )
}

function MonthGroup({ title, members }: { title: string; members: Person[] }) {
  return (
    <section className="mt-6">
      <RuledHeading title={title} trailing={members.length === 1 ? '1 birthday' : `${members.length} birthdays`} />
      {members.map((person) => (
        <BirthdayRow key={person.id} person={person} />
      ))}
    </section>
  )
}

export function BirthdaysScreen() {
  return (
    <ScreenFrame title="Birthdays" sub="Search, filters, sort, grouped by month">
      <div className="flex items-center justify-between">
        <h1 className={typography.display}>Birthdays</h1>
        <span className="text-[14px] font-bold">≡ Upcoming</span>
      </div>
      <label
        className="mt-4 flex items-center gap-3 rounded-[10px] px-4 py-3 text-[14px]"
        style={{ background: p.surface, border: `1px solid ${p.border}` }}
      >
        <span>⌕</span>
        <input className="w-full bg-transparent outline-none" placeholder="Search birthdays..." />
      </label>
      <div className="no-scrollbar mt-4 flex gap-2 overflow-x-auto pb-1">
        {relationshipFilters.map((filter, index) => (
          <Chip key={filter} active={index === 0}>
            {filter}
          </Chip>
        ))}
      </div>
      <MonthGroup title="September" members={people.filter((person) => person.month === 9)} />
      <MonthGroup title="October" members={people.filter((person) => person.month === 10)} />
      <MonthGroup title="February 2027" members={people.filter((person) => person.month === 2)} />
      <BottomNav active="Birthdays" />
    </ScreenFrame>
  )
}

export function BirthdaysNoResultsScreen() {
  return (
    <ScreenFrame title="Birthdays — no results" sub="Search and filter empty state">
      <h1 className={typography.display}>Birthdays</h1>
      <label
        className="mt-4 flex items-center gap-2 rounded-[10px] px-4 py-3 text-[14px]"
        style={{ background: p.surface, border: `1px solid ${p.border}` }}
      >
        <span>⌕</span>
        <input className="w-full bg-transparent outline-none" value="zzz" readOnly style={{ color: p.textPrimary }} />
      </label>
      <div className="flex flex-col items-center px-6 py-16 text-center">
        <span className="text-[40px]">🎂</span>
        <p className="mt-4 text-[16px] font-bold">No birthdays found</p>
        <p className="mt-2 text-[13px]" style={{ color: p.textSecondary }}>
          Try another search or filter.
        </p>
      </div>
      <BottomNav active="Birthdays" />
    </ScreenFrame>
  )
}

export function BirthdayDetailsScreen({ dark = false }: { dark?: boolean }) {
  const palette = dark ? darkPalette : light
  const person = dark ? people[1] : people[0]
  const isToday = person.days === 0
  return (
    <ScreenFrame
      title="Birthday details"
      sub={dark ? 'Dark, counting down' : 'Countdown, reminders, gifts, notes, contact'}
      palette={palette}
      dark={dark}
    >
      <div className="flex items-center gap-5 text-[20px]">
        <span className="flex-1">←</span>
        <span>✎</span>
        <span style={{ color: palette.error }}>⌫</span>
      </div>
      <div className="mt-3 mb-4 flex items-center gap-3.5">
        <Avatar person={person} palette={palette} size={64} />
        <span>
          <h1 className={typography.display}>{person.name}</h1>
          <span className="text-[14px]" style={{ color: palette.textSecondary }}>
            {person.relationship}
          </span>
        </span>
      </div>
      <CalendarPage
        start={isToday ? 'Wednesday' : 'Monday'}
        end={person.monthName}
        celebrating={isToday}
        palette={palette}
      >
        <div className="flex items-center gap-5 px-[18px] py-6">
          <BigDate size={106}>{person.day}</BigDate>
          <span>
            <BigDate size={42}>{countdownLabel(person.days)}</BigDate>
            <span className="mt-2 block text-[14px]" style={{ color: palette.textSecondary }}>
              Turns {ageOf(person)}, born {person.birthYear}
            </span>
          </span>
        </div>
      </CalendarPage>

      <section className="mt-6">
        <SectionHeader title="Reminders" palette={palette} trailing={<TextButton palette={palette}>Add</TextButton>} />
        {person.reminders.map((reminder) => (
          <ReminderRow key={reminder.id} reminder={reminder} palette={palette} />
        ))}
      </section>

      <section className="mt-6">
        <SectionHeader title="Gift ideas" palette={palette} />
        <div className="flex flex-wrap gap-2">
          {person.giftIdeas.map((idea) => (
            <Chip key={idea} palette={palette}>
              {idea}
            </Chip>
          ))}
        </div>
      </section>

      {person.notes ? (
        <section className="mt-6">
          <SectionHeader title="Notes" palette={palette} />
          <p className="text-[14px]">{person.notes}</p>
        </section>
      ) : null}

      {person.phone ? (
        <section className="mt-6">
          <SectionHeader title="Contact" palette={palette} />
          <div className="space-y-3 text-[15px]">
            <p className="flex justify-between">
              {person.phone} <span style={{ color: palette.textSecondary }}>copy</span>
            </p>
            <p className="flex justify-between">
              {person.email} <span style={{ color: palette.textSecondary }}>copy</span>
            </p>
          </div>
        </section>
      ) : null}
    </ScreenFrame>
  )
}

/** The date page of the form. A tap opens the day, month and year wheels. */
function DateField({ day, title, sub, action }: { day: string; title: string; sub: string; action: string }) {
  return (
    <CalendarPage start="Birthday" end={action}>
      <div className="flex items-center gap-5 px-[18px] py-5">
        <BigDate size={62} color={day === '?' ? p.textSecondary : undefined}>
          {day}
        </BigDate>
        <span>
          <b className="block text-[20px]">{title}</b>
          <span className="text-[14px]" style={{ color: p.textSecondary }}>
            {sub}
          </span>
        </span>
      </div>
    </CalendarPage>
  )
}

function FormHead({ initials, name, photoAction }: { initials: string; name?: string; photoAction: string }) {
  return (
    <div className="mt-4">
      <div className="flex items-center gap-3.5">
        <Avatar person={{ initials }} size={72} />
        <input
          className="min-w-0 flex-1 rounded-[10px] px-4 py-3.5 text-[16px] outline-none"
          style={{ background: p.surface, border: `1px solid ${p.border}` }}
          defaultValue={name}
          placeholder="Name"
        />
      </div>
      <div className="mt-2 mb-4 pl-2">
        <TextButton>{photoAction}</TextButton>
      </div>
    </div>
  )
}

function Relationship({ selected }: { selected?: string }) {
  return (
    <section className="mt-5">
      <SectionHeader title="Relationship" />
      <div className="flex flex-wrap gap-2">
        {relationshipFilters.slice(4).map((option) => (
          <Chip key={option} active={option === selected}>
            {option}
          </Chip>
        ))}
      </div>
    </section>
  )
}

function RemindMe({ reminders }: { reminders: Person['reminders'] }) {
  return (
    <section className="mt-5">
      <div className="flex items-center justify-between gap-6">
        <span>
          <h2 className={typography.title}>Remind me</h2>
          <span className="text-[14px]" style={{ color: p.textSecondary }}>
            Push notifications before the birthday, in your timezone.
          </span>
        </span>
        <Toggle on />
      </div>
      {reminders.map((reminder) => (
        <ReminderRow key={reminder.id} reminder={reminder} />
      ))}
      <div className="mt-3">
        <TextButton>+ Add another reminder</TextButton>
      </div>
    </section>
  )
}

export function AddBirthdayScreen() {
  return (
    <ScreenFrame title="Add birthday" sub="Only name and birthday are required">
      <h1 className={typography.title}>Add birthday</h1>
      <FormHead initials="◎" photoAction="Add photo" />
      <DateField day="?" title="Select month and day" sub="Year is optional" action="Choose" />
      <Relationship />
      <RemindMe reminders={people[0].reminders.slice(0, 1)} />
      <div className="mt-5">
        <Card>
          <div className="flex items-center justify-between">
            <span>
              <b className="block text-[15px]">More details</b>
              <span className="text-[14px]" style={{ color: p.textSecondary }}>
                Gift ideas, notes, phone and email
              </span>
            </span>
            <span>⌄</span>
          </div>
        </Card>
      </div>
      <div className="mt-6 grid grid-cols-[110px_1fr] gap-2.5">
        <SecondaryButton>Import</SecondaryButton>
        <PrimaryButton>Save birthday</PrimaryButton>
      </div>
    </ScreenFrame>
  )
}

/** Opened by the date page, so scrolling the form can never change the date. */
export function DatePickerSheet() {
  const columns = [
    ['Day', '22', '23', '24', '25'],
    ['Month', 'August', 'September', 'October', 'November'],
    ['Year', '2001', '2000', '1999', '1998'],
  ]
  return (
    <ScreenFrame title="Birthday wheels" sub="Bottom sheet over the form">
      <h2 className={typography.headline}>Birthday</h2>
      <p className="mt-1 text-[14px]" style={{ color: p.textSecondary }}>
        Leave the year blank if you do not know it.
      </p>
      <div className="mt-5 grid grid-cols-[1fr_1.5fr_1fr] gap-2.5 text-center">
        {columns.map(([label, before, selected, ...after]) => (
          <div key={label} className="text-[18px]" style={{ color: p.textSecondary }}>
            <span className="text-[12px] font-medium">{label}</span>
            <p className="py-2">{before}</p>
            <p
              className="py-2 font-bold"
              style={{
                color: p.textPrimary,
                borderTop: `2px solid ${p.primary}`,
                borderBottom: `2px solid ${p.primary}`,
              }}
            >
              {selected}
            </p>
            {after.map((value) => (
              <p key={value} className="py-2">
                {value}
              </p>
            ))}
          </div>
        ))}
      </div>
      <div className="mt-8 space-y-4 text-center">
        <PrimaryButton>Set</PrimaryButton>
        <TextButton>Cancel</TextButton>
      </div>
    </ScreenFrame>
  )
}

export function EditBirthdayScreen() {
  const person = people[0]
  return (
    <ScreenFrame title="Edit birthday" sub="Same form, prefilled, details open">
      <h1 className={typography.title}>Edit birthday</h1>
      <FormHead initials={person.initials} name={person.name} photoAction="Add photo" />
      <DateField
        day={`${person.day}`}
        title={person.monthName}
        sub={`Born ${person.birthYear}`}
        action="Change"
      />
      <Relationship selected={person.relationship} />
      <RemindMe reminders={person.reminders.slice(0, 2)} />
      <section className="mt-5">
        <SectionHeader title="Gift ideas" />
        <div className="flex flex-wrap gap-2">
          {person.giftIdeas.map((idea) => (
            <Chip key={idea}>{idea} ✕</Chip>
          ))}
        </div>
      </section>
      <div className="mt-6">
        <PrimaryButton>Save changes</PrimaryButton>
      </div>
    </ScreenFrame>
  )
}

export function ReminderEditorScreen() {
  return (
    <ScreenFrame title="Reminder editor" sub="Add, retime, disable or remove">
      <div className="mx-auto h-1.5 w-10 rounded-full" style={{ background: p.border }} />
      <h2 className="mt-5 text-[22px] font-bold">Reminders</h2>
      <p className="mt-1 text-[13px]" style={{ color: p.textSecondary }}>
        Sarah Tan · 30 September
      </p>
      <div className="mt-5 space-y-3">
        {people[0].reminders.map((reminder) => (
          <Card key={reminder.id}>
            <div className="flex items-center justify-between">
              <span>
                <b className="block text-[15px]">{reminderLabel(reminder.daysBefore)}</b>
                <span className="text-[12px]" style={{ color: p.textSecondary }}>
                  09:00 AM
                </span>
              </span>
              <Toggle on={reminder.enabled} />
            </div>
          </Card>
        ))}
      </div>
      <div className="mt-5">
        <PrimaryButton>Add another reminder</PrimaryButton>
      </div>
      <div className="mt-6">
        <Label>Available periods</Label>
        <div className="mt-2 flex flex-wrap gap-2">
          {[0, 1, 3, 7, 14, 30].map((days) => (
            <Chip key={days}>{reminderLabel(days)}</Chip>
          ))}
        </div>
      </div>
    </ScreenFrame>
  )
}

export function CalendarScreen() {
  // 1 September 2026 is a Tuesday, in weeks that start on Monday.
  const days = [undefined, ...Array.from({ length: 30 }, (_, index) => index + 1)]
  const initials: Record<number, string> = { 23: 'ST', 30: 'ML' }
  return (
    <ScreenFrame title="Calendar" sub="Month page, initials on birthdays, day list">
      <div className="mb-4 flex items-center justify-between">
        <h1 className={typography.display}>Calendar</h1>
        <SecondaryButton full={false}>Today</SecondaryButton>
      </div>
      <CalendarPage start={<>‹</>} end={<>›</>}>
        <p className="-mt-[33px] mb-4 text-center font-bold" style={{ color: p.onPrimary }}>
          September 2026
        </p>
        <div className="grid grid-cols-7 gap-y-1 px-2 pb-3 text-center">
          {['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'].map((weekday) => (
            <span key={weekday} className="text-[12px]" style={{ color: p.textSecondary }}>
              {weekday}
            </span>
          ))}
          {days.map((day, index) => {
            const isToday = day === 23
            const birthday = day ? initials[day] : undefined
            return (
              <span
                key={index}
                className="mx-px flex h-[50px] flex-col items-center rounded-[8px] pt-2"
                style={{
                  background: birthday ? (isToday ? p.celebration : p.tint) : 'transparent',
                  color: birthday && isToday ? p.onCelebration : p.textPrimary,
                  // The outline marks the selected day.
                  boxShadow: isToday ? `inset 0 0 0 2px ${p.primary}` : undefined,
                }}
              >
                <BigDate size={20}>{day}</BigDate>
                <span className="mt-1 text-[10px] font-bold">{birthday}</span>
              </span>
            )
          })}
        </div>
      </CalendarPage>
      <section className="mt-6">
        <h2 className={typography.title}>Wednesday, 23 September</h2>
        <BirthdayRow person={people[0]} showDate={false} />
        <p className="mt-4 text-[14px]" style={{ color: p.textSecondary }}>
          2 birthdays in September · 1 still to come
        </p>
      </section>
      <BottomNav active="Calendar" />
    </ScreenFrame>
  )
}

export function ContactImportScreen() {
  const selected = contacts.filter((contact) => contact.selected).length
  return (
    <ScreenFrame title="Contact import" sub="Only selected contacts are uploaded">
      <h1 className={typography.display}>Import birthdays</h1>
      <p className="mt-2 text-[13px]" style={{ color: p.textSecondary }}>
        {selected} of {contacts.length} selected · only these are saved to your account
      </p>
      <div className="mt-5 space-y-2">
        {contacts.map((contact) => (
          <Card key={contact.id} className="!py-3">
            <div className="flex items-center justify-between">
              <span>
                <b className="block text-[15px]">{contact.name}</b>
                <span className="text-[12px]" style={{ color: p.textSecondary }}>
                  {contact.day} / {contact.month}
                </span>
              </span>
              <span
                className="grid h-6 w-6 place-items-center rounded-full text-[12px] font-bold"
                style={{
                  background: contact.selected ? p.primary : 'transparent',
                  border: `1px solid ${contact.selected ? p.primary : p.border}`,
                  color: p.onPrimary,
                }}
              >
                {contact.selected ? '✓' : ''}
              </span>
            </div>
          </Card>
        ))}
      </div>
      <div className="mt-5">
        <PrimaryButton>Import {selected} birthdays</PrimaryButton>
      </div>
      <div className="mt-6">
        <Label>Permission state</Label>
        <div className="mt-3">
          <Card>
            <b className="block text-[15px]">🔒 Contact access needed</b>
            <p className="mt-1 text-[12px]" style={{ color: p.textSecondary }}>
              Allow contact access to find birthdays. Only the contacts you pick are saved.
            </p>
          </Card>
        </div>
      </div>
      <div className="mt-6">
        <Label>Duplicate handling</Label>
        <div className="mt-3">
          <Card>
            <b className="block text-[15px]">Sarah Tan</b>
            <span className="text-[12px]" style={{ color: p.textSecondary }}>
              30 September
            </span>
            <p className="mt-2 text-[13px]">This birthday already exists.</p>
            <div className="mt-3 flex justify-end gap-4 text-[13px] font-bold">
              <span style={{ color: p.textSecondary }}>Cancel</span>
              <span style={{ color: p.primary }}>Update existing</span>
            </div>
          </Card>
        </div>
      </div>
    </ScreenFrame>
  )
}

export function CountdownReferenceScreen() {
  return (
    <ScreenFrame title="Countdown reference" sub="Every relative state in one place">
      <h1 className={typography.display}>Countdowns</h1>
      <div className="mt-5 space-y-2">
        {[0, 1, 3, 7, 14, 30].map((days) => (
          <Card key={days}>
            <div className="flex items-center justify-between">
              <span className="text-[14px]">{reminderLabel(days)}</span>
              <span className="text-[13px] font-bold" style={{ color: p.primary }}>
                {countdownLabel(days)}
              </span>
            </div>
          </Card>
        ))}
      </div>
    </ScreenFrame>
  )
}
