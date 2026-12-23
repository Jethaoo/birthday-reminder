package com.birthdayreminder.app.widget

import android.content.Context
import android.content.res.Configuration
import androidx.compose.ui.graphics.Color

/** The colours the widgets need from `app/lib/app/palettes.dart`, under the same names. */
data class WidgetPalette(
    val surface: Color,
    val tint: Color,
    val textPrimary: Color,
    val textSecondary: Color,
    val border: Color,
    val primary: Color,
    val onPrimary: Color,
    val celebration: Color,
    val onCelebration: Color,
) {
    companion object {
        /**
         * The palette this device should use.
         *
         * Both the palette and light/dark can be chosen in the app, so those
         * choices win; otherwise the widget follows the phone's light/dark
         * setting. Glance re-renders on a configuration change, so a system
         * theme switch is picked up without any explicit refresh.
         */
        fun forContext(context: Context): WidgetPalette {
            val palette = paletteFor(preference(context, PALETTE_KEY))
            return when (preference(context, THEME_MODE_KEY)) {
                "light" -> palette.light
                "dark" -> palette.dark
                else -> if (isSystemDark(context)) palette.dark else palette.light
            }
        }

        /** An unknown or missing name means the app's default palette. */
        internal fun paletteFor(name: String?): PalettePair =
            widgetPalettes[name] ?: widgetPalettes.getValue(DEFAULT_PALETTE)
    }
}

internal data class PalettePair(val light: WidgetPalette, val dark: WidgetPalette)

internal const val DEFAULT_PALETTE = "tealPink"

/** Keyed by the names of `PaletteChoice` in the app. */
internal val widgetPalettes: Map<String, PalettePair> = mapOf(
    "forestCoral" to PalettePair(
        light = WidgetPalette(
            surface = Color(0xFFFFFFFF),
            tint = Color(0xFFDCE9DD),
            textPrimary = Color(0xFF17291F),
            textSecondary = Color(0xFF4C6154),
            border = Color(0xFFCDDACF),
            primary = Color(0xFF245C40),
            onPrimary = Color(0xFFFFFFFF),
            celebration = Color(0xFFFF8F76),
            onCelebration = Color(0xFF17291F),
        ),
        dark = WidgetPalette(
            surface = Color(0xFF16231C),
            tint = Color(0xFF23392D),
            textPrimary = Color(0xFFEDF5EF),
            textSecondary = Color(0xFFA5B9AC),
            border = Color(0xFF2C4336),
            primary = Color(0xFF8FD0A8),
            onPrimary = Color(0xFF0C1511),
            celebration = Color(0xFFFF9C86),
            onCelebration = Color(0xFF2A120C),
        ),
    ),
    "redBlack" to PalettePair(
        light = WidgetPalette(
            surface = Color(0xFFFFFFFF),
            tint = Color(0xFFF9DFDD),
            textPrimary = Color(0xFF1B1B1F),
            textSecondary = Color(0xFF5A5A62),
            border = Color(0xFFDADAE0),
            primary = Color(0xFFBE1622),
            onPrimary = Color(0xFFFFFFFF),
            celebration = Color(0xFFFFD040),
            onCelebration = Color(0xFF1B1B1F),
        ),
        dark = WidgetPalette(
            surface = Color(0xFF1E1E22),
            tint = Color(0xFF432024),
            textPrimary = Color(0xFFF6F6F8),
            textSecondary = Color(0xFFB2B2BC),
            border = Color(0xFF37373E),
            primary = Color(0xFFFF8A85),
            onPrimary = Color(0xFF2B0507),
            celebration = Color(0xFFFFD040),
            onCelebration = Color(0xFF1B1B1F),
        ),
    ),
    "plumApricot" to PalettePair(
        light = WidgetPalette(
            surface = Color(0xFFFFFFFF),
            tint = Color(0xFFF0DCEB),
            textPrimary = Color(0xFF2E1229),
            textSecondary = Color(0xFF6A4F64),
            border = Color(0xFFE3D3DF),
            primary = Color(0xFF7A2464),
            onPrimary = Color(0xFFFFFFFF),
            celebration = Color(0xFFFFB45E),
            onCelebration = Color(0xFF2E1229),
        ),
        dark = WidgetPalette(
            surface = Color(0xFF281726),
            tint = Color(0xFF45243F),
            textPrimary = Color(0xFFFCF0F9),
            textSecondary = Color(0xFFCBAFC4),
            border = Color(0xFF432C3F),
            primary = Color(0xFFF2A0DA),
            onPrimary = Color(0xFF2E0C26),
            celebration = Color(0xFFFFB45E),
            onCelebration = Color(0xFF2E1229),
        ),
    ),
    "tealPink" to PalettePair(
        light = WidgetPalette(
            surface = Color(0xFFFFFFFF),
            tint = Color(0xFFD0E9E9),
            textPrimary = Color(0xFF0D2C30),
            textSecondary = Color(0xFF44636A),
            border = Color(0xFFC7DCDD),
            primary = Color(0xFF0A6870),
            onPrimary = Color(0xFFFFFFFF),
            celebration = Color(0xFFFF9DBB),
            onCelebration = Color(0xFF3A0A1C),
        ),
        dark = WidgetPalette(
            surface = Color(0xFF10282C),
            tint = Color(0xFF1A3F45),
            textPrimary = Color(0xFFE9F8F8),
            textSecondary = Color(0xFF9FBFC3),
            border = Color(0xFF24474C),
            primary = Color(0xFF6FD3D8),
            onPrimary = Color(0xFF06201F),
            celebration = Color(0xFFFF9DBB),
            onCelebration = Color(0xFF3A0A1C),
        ),
    ),
    "inkLime" to PalettePair(
        light = WidgetPalette(
            surface = Color(0xFFFFFFFF),
            tint = Color(0xFFE1E4DA),
            textPrimary = Color(0xFF181A15),
            textSecondary = Color(0xFF56594F),
            border = Color(0xFFD7DACF),
            primary = Color(0xFF24271F),
            onPrimary = Color(0xFFFFFFFF),
            celebration = Color(0xFFC4EE4B),
            onCelebration = Color(0xFF181A15),
        ),
        dark = WidgetPalette(
            surface = Color(0xFF1C1E19),
            tint = Color(0xFF33372B),
            textPrimary = Color(0xFFF4F6EF),
            textSecondary = Color(0xFFB2B6A8),
            border = Color(0xFF363A30),
            primary = Color(0xFFE4E8DA),
            onPrimary = Color(0xFF181A15),
            celebration = Color(0xFFC4EE4B),
            onCelebration = Color(0xFF181A15),
        ),
    ),
)

/** `shared_preferences` on Android writes here, with every key prefixed. */
private const val FLUTTER_PREFERENCES = "FlutterSharedPreferences"
private const val THEME_MODE_KEY = "flutter.pref_theme_mode"
private const val PALETTE_KEY = "flutter.pref_palette"

private fun preference(context: Context, key: String): String? = runCatching {
    context
        .getSharedPreferences(FLUTTER_PREFERENCES, Context.MODE_PRIVATE)
        .getString(key, null)
}.getOrNull()

private fun isSystemDark(context: Context): Boolean {
    val mode = context.resources.configuration.uiMode and Configuration.UI_MODE_NIGHT_MASK
    return mode == Configuration.UI_MODE_NIGHT_YES
}
