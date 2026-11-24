package com.arafat.mygp.ui.theme

import android.os.Build
import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.darkColorScheme
import androidx.compose.material3.dynamicDarkColorScheme
import androidx.compose.material3.dynamicLightColorScheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.ui.platform.LocalContext

private val LightColorScheme = lightColorScheme(
    primary = GpPrimaryLight,
    onPrimary = GpOnPrimaryLight,
    primaryContainer = GpPrimaryContainerLight,
    onPrimaryContainer = GpOnPrimaryContainerLight,
    secondary = GpSecondaryLight,
    onSecondary = GpOnSecondaryLight,
    secondaryContainer = GpSecondaryContainerLight,
    onSecondaryContainer = GpOnSecondaryContainerLight,
    tertiary = GpTertiaryLight,
    onTertiary = GpOnTertiaryLight,
    tertiaryContainer = GpTertiaryContainerLight,
    onTertiaryContainer = GpOnTertiaryContainerLight,
    background = GpBackgroundLight,
    onBackground = GpOnBackgroundLight,
    surface = GpSurfaceLight,
    onSurface = GpOnSurfaceLight,
    surfaceVariant = GpSurfaceVariantLight,
    onSurfaceVariant = GpOnSurfaceVariantLight,
    outlineVariant = WalletOutlineLight
)

private val DarkColorScheme = darkColorScheme(
    primary = GpPrimaryDark,
    onPrimary = GpOnPrimaryDark,
    primaryContainer = GpPrimaryContainerDark,
    onPrimaryContainer = GpOnPrimaryContainerDark,
    secondary = GpSecondaryDark,
    onSecondary = GpOnSecondaryDark,
    secondaryContainer = GpSecondaryContainerDark,
    onSecondaryContainer = GpOnSecondaryContainerDark,
    tertiary = GpTertiaryDark,
    onTertiary = GpOnTertiaryDark,
    tertiaryContainer = GpTertiaryContainerDark,
    onTertiaryContainer = GpOnTertiaryContainerDark,
    background = GpBackgroundDark,
    onBackground = GpOnBackgroundDark,
    surface = GpSurfaceDark,
    onSurface = GpOnSurfaceDark,
    surfaceVariant = GpSurfaceVariantDark,
    onSurfaceVariant = GpOnSurfaceVariantDark,
    outlineVariant = WalletOutlineDark
)

@Composable
fun MYGPTheme(
    darkTheme: Boolean = isSystemInDarkTheme(),
    dynamicColor: Boolean = false,
    content: @Composable () -> Unit
) {
    val colorScheme = when {
        dynamicColor && Build.VERSION.SDK_INT >= Build.VERSION_CODES.S -> {
            val context = LocalContext.current
            if (darkTheme) dynamicDarkColorScheme(context) else dynamicLightColorScheme(context)
        }
        darkTheme -> DarkColorScheme
        else -> LightColorScheme
    }

    MaterialTheme(
        colorScheme = colorScheme,
        typography = Typography,
        content = content
    )
}
