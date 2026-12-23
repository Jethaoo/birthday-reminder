package com.birthdayreminder.app.widget

import android.content.Context
import android.net.Uri
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.DpSize
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.glance.GlanceId
import androidx.glance.GlanceModifier
import androidx.glance.LocalSize
import androidx.glance.action.Action
import androidx.glance.action.clickable
import androidx.glance.appwidget.GlanceAppWidget
import androidx.glance.appwidget.SizeMode
import androidx.glance.appwidget.appWidgetBackground
import androidx.glance.appwidget.cornerRadius
import androidx.glance.appwidget.provideContent
import androidx.glance.background
import androidx.glance.currentState
import androidx.glance.layout.Alignment
import androidx.glance.layout.Box
import androidx.glance.layout.Column
import androidx.glance.layout.Row
import androidx.glance.layout.Spacer
import androidx.glance.layout.fillMaxHeight
import androidx.glance.layout.fillMaxSize
import androidx.glance.layout.fillMaxWidth
import androidx.glance.layout.height
import androidx.glance.layout.padding
import androidx.glance.layout.size
import androidx.glance.layout.width
import androidx.glance.state.GlanceStateDefinition
import androidx.glance.text.FontFamily
import androidx.glance.text.FontWeight
import androidx.glance.text.Text
import androidx.glance.text.TextStyle
import androidx.glance.unit.ColorProvider
import com.birthdayreminder.app.MainActivity
import com.birthdayreminder.app.R
import es.antonborri.home_widget.HomeWidgetGlanceState
import es.antonborri.home_widget.HomeWidgetGlanceStateDefinition
import es.antonborri.home_widget.actionStartActivity
import java.text.SimpleDateFormat
import java.util.GregorianCalendar
import java.util.Locale

/** The 2x2 countdown: whoever is next, and how many days away they are. */
class NextBirthdayWidget : GlanceAppWidget() {
    override val stateDefinition: GlanceStateDefinition<*>? = HomeWidgetGlanceStateDefinition()
    override val sizeMode: SizeMode = squareSizes

    override suspend fun provideGlance(context: Context, id: GlanceId) {
        provideContent {
            val render = WidgetRender.load(context, upcomingLimit = 1)
            if (render.upcoming.isEmpty()) {
                MessageCard(context, render)
            } else {
                WidgetCard(render.palette, onClick = openApp(context)) {
                    NextBirthdayBody(context, render)
                }
            }
        }
    }
}

/** The 4x2 list: the nearest birthday on the page, the next two beside it. */
class NextBirthdaysWidget : GlanceAppWidget() {
    override val stateDefinition: GlanceStateDefinition<*>? = HomeWidgetGlanceStateDefinition()
    override val sizeMode: SizeMode = wideSizes

    override suspend fun provideGlance(context: Context, id: GlanceId) {
        provideContent {
            val render = WidgetRender.load(context, upcomingLimit = 3)
            if (render.upcoming.isEmpty()) {
                MessageCard(context, render)
            } else {
                WidgetCard(render.palette, onClick = openApp(context)) {
                    NextBirthdaysBody(context, render)
                }
            }
        }
    }
}

/** The 4x2 "who is today, who is next" layout. */
class TodayAndNextWidget : GlanceAppWidget() {
    override val stateDefinition: GlanceStateDefinition<*>? = HomeWidgetGlanceStateDefinition()
    override val sizeMode: SizeMode = wideSizes

    override suspend fun provideGlance(context: Context, id: GlanceId) {
        provideContent {
            val render = WidgetRender.load(context, upcomingLimit = Int.MAX_VALUE)
            if (render.upcoming.isEmpty()) {
                MessageCard(context, render)
            } else {
                WidgetCard(render.palette, onClick = openApp(context)) {
                    TodayAndNextBody(context, render)
                }
            }
        }
    }
}

/**
 * Everything a widget needs for one render: the palette to draw with and the
 * countdowns worked out against the device's local date.
 */
private class WidgetRender(
    val palette: WidgetPalette,
    val signedIn: Boolean,
    val today: List<Countdown>,
    val upcoming: List<Countdown>,
) {
    companion object {
        /**
         * Has to be called inside `provideContent`. Glance keeps a widget's
         * composition alive for about 45 seconds and only recomposes it on an
         * update, so anything read before `provideContent` would stay on screen,
         * including the names after a sign-out.
         */
        @Composable
        fun load(context: Context, upcomingLimit: Int): WidgetRender {
            val prefs = currentState<HomeWidgetGlanceState>().preferences
            val raw = prefs.getString(WidgetSnapshot.KEY, null)
            val snapshot = WidgetSnapshot.parse(raw)
            val today = CivilDate.now()

            return WidgetRender(
                palette = WidgetPalette.forContext(context),
                signedIn = raw != null,
                today = CountdownMath.today(snapshot.birthdays, today),
                upcoming = CountdownMath.upcoming(snapshot.birthdays, today, upcomingLimit),
            )
        }
    }
}

/** Rounded card that every layout sits in. Tapping the card opens the app. */
@Composable
private fun WidgetCard(palette: WidgetPalette, onClick: Action, content: @Composable () -> Unit) {
    Box(
        modifier = GlanceModifier
            .fillMaxSize()
            .appWidgetBackground()
            .background(palette.surface)
            .cornerRadius(22.dp)
            .clickable(onClick),
        contentAlignment = Alignment.TopStart,
        content = content,
    )
}

/** The signed-out and nothing-saved messages, on a plain card. */
@Composable
private fun MessageCard(context: Context, render: WidgetRender) {
    WidgetCard(render.palette, onClick = openApp(context)) {
        if (render.signedIn) {
            EmptyState(
                context,
                render.palette,
                R.string.widget_no_birthdays_title,
                R.string.widget_no_birthdays_message,
            )
        } else {
            EmptyState(
                context,
                render.palette,
                R.string.widget_signed_out_title,
                R.string.widget_signed_out_message,
            )
        }
    }
}

/**
 * The calendar page every layout leads with: a strip with the date, then the
 * count. On the day the strip takes the birthday colour and a cake replaces the
 * count. Short widgets keep the count and the name and drop the rest.
 */
@Composable
private fun CountdownPage(
    context: Context,
    palette: WidgetPalette,
    countdown: Countdown,
    detail: String?,
    modifier: GlanceModifier = GlanceModifier.fillMaxSize(),
) {
    val isToday = countdown.daysUntil == 0
    val roomy = LocalSize.current.height >= ROOMY_HEIGHT
    val numberSize = if (roomy) 48f else 34f

    Column(modifier = modifier) {
        PageStrip(
            text = if (isToday) context.getString(R.string.widget_today) else shortDate(countdown.date),
            background = if (isToday) palette.celebration else palette.primary,
            content = if (isToday) palette.onCelebration else palette.onPrimary,
        )
        Column(
            modifier = GlanceModifier
                .fillMaxWidth()
                .defaultWeight()
                .padding(start = 14.dp, end = 8.dp, top = 2.dp, bottom = if (roomy) 12.dp else 8.dp),
        ) {
            Box(
                modifier = GlanceModifier.fillMaxWidth().defaultWeight(),
                contentAlignment = Alignment.CenterStart,
            ) {
                if (isToday) {
                    Text(
                        text = CAKE,
                        style = textStyle(palette.textPrimary, fixedSize(context, numberSize * 0.7f)),
                        maxLines = 1,
                    )
                } else {
                    DayCount(context, countdown.daysUntil, palette.textPrimary, numberSize)
                }
            }
            Text(
                text = countdown.birthday.name,
                // Constrained to the page so a long name clips at the edge
                // instead of pushing past it.
                modifier = GlanceModifier.fillMaxWidth(),
                style = textStyle(palette.textPrimary, 15f, FontWeight.Bold),
                maxLines = 1,
            )
            if (roomy && detail != null) {
                Text(
                    text = detail,
                    modifier = GlanceModifier.fillMaxWidth(),
                    style = textStyle(palette.textSecondary, 12f),
                    maxLines = 1,
                )
            }
        }
    }
}

/** The coloured strip across the top of a page. */
@Composable
private fun PageStrip(text: String, background: Color, content: Color) {
    val padding = if (LocalSize.current.height >= ROOMY_HEIGHT) 8.dp else 5.dp
    Text(
        text = text,
        modifier = GlanceModifier
            .fillMaxWidth()
            .background(background)
            .padding(horizontal = 14.dp, vertical = padding),
        style = textStyle(content, 13f, FontWeight.Bold),
        maxLines = 1,
    )
}

/** The line between a page and what sits beside it. */
@Composable
private fun PageEdge(palette: WidgetPalette) {
    Spacer(modifier = GlanceModifier.width(1.dp).fillMaxHeight().background(palette.border))
}

/** The large number with its unit beside it. */
@Composable
private fun DayCount(context: Context, days: Int, color: Color, size: Float) {
    // Three digits need the room that two leave for the unit.
    val fitted = if (days >= 100) size * 0.7f else size
    Row(verticalAlignment = Alignment.Bottom) {
        Text(
            text = days.toString(),
            style = textStyle(color, fixedSize(context, fitted), FontWeight.Bold),
            maxLines = 1,
        )
        Text(
            text = context.getString(
                if (days == 1) R.string.widget_day_unit else R.string.widget_days_unit,
            ),
            modifier = GlanceModifier.padding(start = 6.dp, bottom = (fitted * 0.18f).dp),
            style = textStyle(color, fixedSize(context, 14f), FontWeight.Medium),
            maxLines = 1,
        )
    }
}

@Composable
private fun NextBirthdayBody(context: Context, render: WidgetRender) {
    val next = render.upcoming.first()
    CountdownPage(context, render.palette, next, detail = turns(context, next))
}

@Composable
private fun NextBirthdaysBody(context: Context, render: WidgetRender) {
    val palette = render.palette
    val next = render.upcoming.first()
    val rest = render.upcoming.drop(1)
    val split = rest.isNotEmpty() && LocalSize.current.width >= SPLIT_WIDTH

    Row(modifier = GlanceModifier.fillMaxSize()) {
        CountdownPage(
            context = context,
            palette = palette,
            countdown = next,
            detail = turns(context, next),
            modifier = pageModifier(split).clickable(openBirthday(context, next.birthday.id)),
        )
        if (split) {
            PageEdge(palette)
            Column(
                modifier = GlanceModifier.defaultWeight().fillMaxHeight().padding(horizontal = 12.dp),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                rest.forEachIndexed { index, countdown ->
                    if (index > 0) {
                        Spacer(
                            modifier = GlanceModifier
                                .fillMaxWidth()
                                .height(1.dp)
                                .background(palette.border),
                        )
                    }
                    PersonRow(
                        context,
                        palette,
                        countdown,
                        GlanceModifier.fillMaxWidth().defaultWeight(),
                    )
                }
            }
        }
    }
}

@Composable
private fun PersonRow(
    context: Context,
    palette: WidgetPalette,
    countdown: Countdown,
    modifier: GlanceModifier,
) {
    Row(
        modifier = modifier.clickable(openBirthday(context, countdown.birthday.id)),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Avatar(context, palette, countdown.birthday, sizeDp = 32)
        Spacer(modifier = GlanceModifier.width(9.dp))
        Column(modifier = GlanceModifier.defaultWeight()) {
            Text(
                text = countdown.birthday.name,
                modifier = GlanceModifier.fillMaxWidth(),
                style = textStyle(palette.textPrimary, 14f, FontWeight.Bold),
                maxLines = 1,
            )
            Row(modifier = GlanceModifier.fillMaxWidth()) {
                Text(
                    text = countdownLabel(context, countdown.daysUntil),
                    style = textStyle(palette.primary, 12f, FontWeight.Bold),
                    maxLines = 1,
                )
                Text(
                    text = " · ${formatDate(countdown.date, "d MMM")}",
                    modifier = GlanceModifier.defaultWeight(),
                    style = textStyle(palette.textSecondary, 12f),
                    maxLines = 1,
                )
            }
        }
    }
}

@Composable
private fun TodayAndNextBody(context: Context, render: WidgetRender) {
    val palette = render.palette
    val today = render.today.firstOrNull()
    val next = render.upcoming.firstOrNull { it.daysUntil > 0 }
    val split = next != null && LocalSize.current.width >= SPLIT_WIDTH

    Row(modifier = GlanceModifier.fillMaxSize()) {
        if (today != null) {
            val others = render.today.size - 1
            CountdownPage(
                context = context,
                palette = palette,
                countdown = today,
                detail = if (others > 0) {
                    context.getString(R.string.widget_more_today, others)
                } else {
                    turns(context, today)
                },
                modifier = pageModifier(split),
            )
        } else {
            NobodyTodayPage(context, palette, pageModifier(split))
        }
        if (next != null && split) {
            PageEdge(palette)
            NextUp(context, palette, next, GlanceModifier.defaultWeight().fillMaxHeight())
        }
    }
}

/** Most days nobody has a birthday, so this keeps the page calm. */
@Composable
private fun NobodyTodayPage(context: Context, palette: WidgetPalette, modifier: GlanceModifier) {
    Column(modifier = modifier) {
        PageStrip(
            text = context.getString(R.string.widget_today),
            background = palette.primary,
            content = palette.onPrimary,
        )
        Box(
            modifier = GlanceModifier.fillMaxWidth().defaultWeight().padding(horizontal = 14.dp),
            contentAlignment = Alignment.CenterStart,
        ) {
            Text(
                text = context.getString(R.string.widget_no_birthdays_today),
                modifier = GlanceModifier.fillMaxWidth(),
                style = textStyle(palette.textPrimary, 15f, FontWeight.Bold),
                maxLines = 2,
            )
        }
    }
}

@Composable
private fun NextUp(
    context: Context,
    palette: WidgetPalette,
    next: Countdown,
    modifier: GlanceModifier,
) {
    Column(modifier = modifier.padding(14.dp)) {
        if (LocalSize.current.height >= ROOMY_HEIGHT) {
            Text(
                text = context.getString(R.string.widget_heading_next_up),
                style = textStyle(palette.textSecondary, 12f, FontWeight.Medium),
                maxLines = 1,
            )
        }
        Row(
            modifier = GlanceModifier.fillMaxWidth().defaultWeight(),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Avatar(context, palette, next.birthday, sizeDp = 36)
            Spacer(modifier = GlanceModifier.width(10.dp))
            Column(modifier = GlanceModifier.defaultWeight()) {
                Text(
                    text = next.birthday.name,
                    modifier = GlanceModifier.fillMaxWidth(),
                    style = textStyle(palette.textPrimary, 15f, FontWeight.Bold),
                    maxLines = 1,
                )
                Text(
                    text = dateAndAge(context, next),
                    modifier = GlanceModifier.fillMaxWidth(),
                    style = textStyle(palette.textSecondary, 12f),
                    maxLines = 1,
                )
                Text(
                    text = if (next.daysUntil == 1) {
                        context.getString(R.string.widget_tomorrow)
                    } else {
                        context.getString(R.string.widget_in_days, next.daysUntil)
                    },
                    style = textStyle(palette.primary, 14f, FontWeight.Bold),
                    maxLines = 1,
                )
            }
        }
    }
}

/** Initials, the same as in the app. */
@Composable
private fun Avatar(context: Context, palette: WidgetPalette, birthday: BirthdayFacts, sizeDp: Int) {
    Box(
        modifier = GlanceModifier
            .size(sizeDp.dp)
            .background(palette.tint)
            .cornerRadius((sizeDp / 2).dp),
        contentAlignment = Alignment.Center,
    ) {
        Text(
            text = birthday.initials,
            style = textStyle(
                palette.textPrimary,
                fixedSize(context, sizeDp * 0.38f),
                FontWeight.Bold,
            ),
            maxLines = 1,
        )
    }
}

@Composable
private fun EmptyState(context: Context, palette: WidgetPalette, titleRes: Int, messageRes: Int) {
    Column(
        modifier = GlanceModifier.fillMaxSize().padding(14.dp),
        verticalAlignment = Alignment.Vertical.CenterVertically,
        horizontalAlignment = Alignment.Horizontal.Start,
    ) {
        Text(
            text = context.getString(titleRes),
            modifier = GlanceModifier.fillMaxWidth(),
            style = textStyle(palette.textPrimary, 14f, FontWeight.Bold),
            maxLines = 2,
        )
        Spacer(modifier = GlanceModifier.height(4.dp))
        Text(
            text = context.getString(messageRes),
            modifier = GlanceModifier.fillMaxWidth(),
            style = textStyle(palette.textSecondary, 12f),
            maxLines = 2,
        )
    }
}

/** `Today`, `Tomorrow`, `12 days`, matching the app's `countdownLabel`. */
private fun countdownLabel(context: Context, daysUntil: Int): String = when (daysUntil) {
    0 -> context.getString(R.string.widget_today)
    1 -> context.getString(R.string.widget_tomorrow)
    else -> context.getString(R.string.widget_days, daysUntil)
}

/** `Mon 28 Dec`. Always English, like the rest of the app, whatever the phone uses. */
private fun shortDate(date: CivilDate): String = formatDate(date, "EEE d MMM")

private fun formatDate(date: CivilDate, pattern: String): String =
    SimpleDateFormat(pattern, Locale.ENGLISH)
        .format(GregorianCalendar(date.year, date.month - 1, date.day).time)

/** `28 Dec · turns 28`, or `Mon 28 Dec` when there is no age to make room for. */
private fun dateAndAge(context: Context, countdown: Countdown): String {
    val age = countdown.turningAge?.takeIf { it > 0 } ?: return shortDate(countdown.date)
    val date = formatDate(countdown.date, "d MMM")
    return "$date · ${context.getString(R.string.widget_turning, age)}"
}

/** `Turns 30`, or nothing without a birth year. */
private fun turns(context: Context, countdown: Countdown): String? =
    countdown.turningAge?.takeIf { it > 0 }?.let { context.getString(R.string.widget_turns, it) }

private fun openApp(context: Context): Action =
    actionStartActivity<MainActivity>(context, Uri.parse("birthdayreminder://home"))

private fun openBirthday(context: Context, id: String): Action =
    actionStartActivity<MainActivity>(context, Uri.parse("birthdayreminder://birthdays/$id"))

/** Beside a list the page has a set width; alone it fills the card. */
private fun pageModifier(split: Boolean): GlanceModifier =
    if (split) GlanceModifier.width(134.dp).fillMaxHeight() else GlanceModifier.fillMaxSize()

/**
 * A text size that ignores the phone's font scale. Only for the number, its unit
 * and the initials, which sit in fixed spaces; names and dates do scale.
 */
private fun fixedSize(context: Context, size: Float): Float =
    size / context.resources.configuration.fontScale

/**
 * Weight is asked for by font name, not with Glance's `fontWeight`: Xiaomi phones
 * ignore the numeric weight and draw it thin, but do honour the named fonts.
 */
private fun textStyle(color: Color, sizeSp: Float, weight: FontWeight? = null): TextStyle =
    TextStyle(
        color = ColorProvider(color),
        fontSize = sizeSp.sp,
        fontFamily = when (weight) {
            FontWeight.Bold -> FontFamily("sans-serif-black")
            FontWeight.Medium -> FontFamily("sans-serif-medium")
            else -> null
        },
    )

private const val CAKE = "\uD83C\uDF82"

/** From this height there is room for the age and the heading. */
private val ROOMY_HEIGHT = 140.dp

/** From this width the page fits beside a list. */
private val SPLIT_WIDTH = 250.dp

/** The sizes each layout is drawn at; the launcher shows the best fit. */
private val squareSizes = SizeMode.Responsive(
    setOf(DpSize(110.dp, 110.dp), DpSize(110.dp, ROOMY_HEIGHT)),
)
private val wideSizes = SizeMode.Responsive(
    setOf(
        DpSize(110.dp, 110.dp),
        DpSize(110.dp, ROOMY_HEIGHT),
        DpSize(SPLIT_WIDTH, 110.dp),
        DpSize(SPLIT_WIDTH, ROOMY_HEIGHT),
    ),
)
