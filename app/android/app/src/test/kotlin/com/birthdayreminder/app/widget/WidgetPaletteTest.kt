package com.birthdayreminder.app.widget

import org.junit.Assert.assertEquals
import org.junit.Assert.assertSame
import org.junit.Test

class WidgetPaletteTest {
    @Test
    fun `uses the palette chosen in the app`() {
        assertSame(widgetPalettes["redBlack"], WidgetPalette.paletteFor("redBlack"))
    }

    @Test
    fun `falls back to the default when nothing or something unknown is saved`() {
        assertSame(widgetPalettes[DEFAULT_PALETTE], WidgetPalette.paletteFor(null))
        assertSame(widgetPalettes[DEFAULT_PALETTE], WidgetPalette.paletteFor("gone"))
    }

    @Test
    fun `has all five palettes`() {
        assertEquals(5, widgetPalettes.size)
    }
}
