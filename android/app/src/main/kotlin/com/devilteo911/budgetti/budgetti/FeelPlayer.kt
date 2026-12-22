package com.devilteo911.budgetti.budgetti

import android.content.Context
import android.media.AudioAttributes
import android.media.SoundPool
import android.provider.Settings
import android.view.View
import androidx.core.view.HapticFeedbackConstantsCompat
import androidx.core.view.ViewCompat

/**
 * The phone's side of `Feel` (lib/core/feel.dart): one call is one vibration of
 * the system's own tick effects and one click of sound.
 *
 * The vibration goes through View.performHapticFeedback, so it needs no
 * permission and the phone's own "touch feedback" setting silences it. The click
 * is a SoundPool of the five res/raw/feel_*.wav, played as sonification (the
 * system stream): the ringer's silent and vibrate modes mute it, and so does the
 * "touch sounds" switch of the system settings.
 */
class FeelPlayer(private val context: Context, private val view: View) {
    // The order of enum Feel in Dart: scrub, detent, land, stop, coin.
    private val clicks = intArrayOf(
        R.raw.feel_scrub, R.raw.feel_detent, R.raw.feel_land, R.raw.feel_stop,
        R.raw.feel_coin,
    )

    private val pool: SoundPool = SoundPool.Builder()
        .setMaxStreams(4)
        .setAudioAttributes(
            AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_ASSISTANCE_SONIFICATION)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .build()
        )
        .build()

    // play() answers 0 (nothing) for a click still loading: the first one of a
    // session may be missed, never a crash.
    private val ids = IntArray(clicks.size) { pool.load(context, clicks[it], 1) }

    fun play(feel: Int, haptic: Boolean, sound: Boolean, pitch: Float) {
        if (feel !in clicks.indices) return
        if (haptic) ViewCompat.performHapticFeedback(view, hapticFor(feel))
        if (sound && touchSoundsOn()) {
            pool.play(ids[feel], 1f, 1f, 1, 0, pitch.coerceIn(0.5f, 2f))
        }
    }

    fun release() = pool.release()

    // The study (docs/design/feedback/studio-vibrazioni-e-suoni.md, 1.1) picks the
    // constants; the Compat ones fall back by themselves on a phone older than
    // their API (SEGMENT_TICK to CONTEXT_CLICK, SEGMENT_FREQUENT_TICK to
    // CLOCK_TICK, GESTURE_END to CONTEXT_CLICK). Tune a feeling here.
    private fun hapticFor(feel: Int): Int = when (feel) {
        0 -> HapticFeedbackConstantsCompat.SEGMENT_FREQUENT_TICK // scrub: the softest
        1 -> HapticFeedbackConstantsCompat.SEGMENT_TICK // detent
        2 -> HapticFeedbackConstantsCompat.GESTURE_END // land
        // stop: no constant is made for the end of a travel; a click, firmer than
        // any tick and one pulse (REJECT is a double one and means "failed"); the coin's knock is the same one
        else -> HapticFeedbackConstantsCompat.VIRTUAL_KEY
    }

    private fun touchSoundsOn(): Boolean =
        Settings.System.getInt(
            context.contentResolver, Settings.System.SOUND_EFFECTS_ENABLED, 1,
        ) != 0
}
