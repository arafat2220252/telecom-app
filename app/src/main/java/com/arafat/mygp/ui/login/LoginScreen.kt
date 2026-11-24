package com.arafat.mygp.ui.login

import android.content.res.Configuration
import android.widget.Toast
import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.core.LinearEasing
import androidx.compose.animation.core.RepeatMode
import androidx.compose.animation.core.animateFloat
import androidx.compose.animation.core.infiniteRepeatable
import androidx.compose.animation.core.rememberInfiniteTransition
import androidx.compose.animation.core.tween
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.slideInVertically
import androidx.compose.animation.slideOutVertically
import androidx.compose.animation.togetherWith
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicTextField
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.Face
import androidx.compose.material.icons.rounded.Fingerprint
import androidx.compose.material.icons.rounded.Pause
import androidx.compose.material.icons.rounded.PhoneAndroid
import androidx.compose.material.icons.rounded.PlayArrow
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedCard
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.VerticalDivider
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.draw.clip
import androidx.compose.ui.focus.FocusRequester
import androidx.compose.ui.focus.focusRequester
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.arafat.mygp.ui.components.WalletSurfaceCard
import com.arafat.mygp.ui.theme.GpCyanDark
import com.arafat.mygp.ui.theme.GpCyanLight
import com.arafat.mygp.ui.theme.GpGreenAccent
import com.arafat.mygp.ui.theme.GpOrangeAccent
import com.arafat.mygp.ui.theme.MYGPTheme
import com.arafat.mygp.ui.theme.WalletBlueElectric
import com.arafat.mygp.ui.theme.WalletNavyDeep
import com.arafat.mygp.ui.theme.WalletNavyMid
import com.arafat.mygp.ui.theme.WalletSkyAccent
import kotlinx.coroutines.delay
import java.util.Locale
import kotlin.math.PI
import kotlin.math.cos
import kotlin.math.sin
import kotlin.time.Duration.Companion.milliseconds
import kotlin.time.Duration.Companion.seconds

@Composable
fun LoginRoute(
    viewModel: LoginViewModel,
    onLoginSuccess: () -> Unit,
    modifier: Modifier = Modifier,
) {
    val uiState by viewModel.uiState.collectAsStateWithLifecycle()

    LoginScreen(
        uiState = uiState,
        onPhoneNumberChanged = viewModel::onPhoneNumberChanged,
        onOtpCodeChanged = viewModel::onOtpCodeChanged,
        onSendOtp = viewModel::sendOtp,
        onVerifyOtp = viewModel::verifyOtp,
        onQuickLogin = viewModel::quickLogin,
        onLoginSuccess = onLoginSuccess,
        modifier = modifier,
    )
}

@Composable
fun LoginScreen(
    uiState: LoginUiState,
    onPhoneNumberChanged: (String) -> Unit,
    onOtpCodeChanged: (String) -> Unit,
    onSendOtp: () -> Unit,
    onVerifyOtp: () -> Unit,
    onQuickLogin: (String) -> Unit,
    onLoginSuccess: () -> Unit,
    modifier: Modifier = Modifier,
) {
    var currentLanguage by remember { mutableStateOf("EN") }
    val context = LocalContext.current

    LaunchedEffect(uiState.isLoggedIn) {
        if (uiState.isLoggedIn) {
            onLoginSuccess()
        }
    }

    Scaffold(
        modifier = modifier.fillMaxSize(),
        containerColor = MaterialTheme.colorScheme.background,
    ) { innerPadding ->
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(innerPadding)
                .verticalScroll(rememberScrollState())
                .padding(horizontal = 20.dp, vertical = 16.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.SpaceBetween,
        ) {
            Column(
                horizontalAlignment = Alignment.CenterHorizontally,
                verticalArrangement = Arrangement.spacedBy(18.dp),
            ) {
                GpBrandHeader(
                    currentLanguage = currentLanguage,
                    onLanguageToggle = { selectedLang ->
                        currentLanguage = selectedLang
                        Toast.makeText(context, "Language set to $selectedLang", Toast.LENGTH_SHORT).show()
                    }
                )

                WalletVideoPromoCard(
                    isOtpSent = uiState.isOtpSent,
                    phoneNumber = uiState.phoneNumber
                )

                WalletSurfaceCard {
                    Column(
                        modifier = Modifier.padding(18.dp),
                        verticalArrangement = Arrangement.spacedBy(16.dp)
                    ) {
                        MobileNumberInputField(
                            phoneNumber = uiState.phoneNumber,
                            onPhoneNumberChanged = onPhoneNumberChanged,
                            errorMessage = uiState.errorMessage,
                            enabled = !uiState.isOtpSent
                        )

                        AnimatedVisibility(
                            visible = uiState.isOtpSent,
                            enter = fadeIn() + slideInVertically(),
                            exit = fadeOut() + slideOutVertically()
                        ) {
                            Column(
                                horizontalAlignment = Alignment.CenterHorizontally,
                                verticalArrangement = Arrangement.spacedBy(16.dp),
                                modifier = Modifier.fillMaxWidth()
                            ) {
                                OtpCodeInputRow(
                                    otpCode = uiState.otpCode,
                                    onOtpCodeChanged = onOtpCodeChanged
                                )

                                OtpTimerReadout(
                                    isOtpSent = uiState.isOtpSent,
                                    onResendClick = {
                                        Toast.makeText(
                                            context,
                                            "OTP resent to +880 ${uiState.phoneNumber}",
                                            Toast.LENGTH_SHORT
                                        ).show()
                                        onSendOtp()
                                    }
                                )
                            }
                        }

                        GradientActionButton(
                            text = if (uiState.isOtpSent) "Verify & Login" else "Continue with OTP",
                            onClick = {
                                if (uiState.isOtpSent) {
                                    onVerifyOtp()
                                } else {
                                    onSendOtp()
                                }
                            },
                            enabled = if (uiState.isOtpSent) uiState.otpCode.length == 4 else uiState.phoneNumber.length >= 10,
                            isLoading = uiState.isLoading
                        )
                    }
                }

                if (!uiState.isOtpSent) {
                    WalletSurfaceCard(
                        onClick = { onQuickLogin("01712345678") },
                        borderColor = MaterialTheme.colorScheme.primary.copy(alpha = 0.35f)
                    ) {
                        Row(
                            modifier = Modifier
                                .fillMaxWidth()
                                .padding(horizontal = 16.dp, vertical = 12.dp),
                            verticalAlignment = Alignment.CenterVertically,
                            horizontalArrangement = Arrangement.SpaceBetween
                        ) {
                            Row(
                                verticalAlignment = Alignment.CenterVertically,
                                horizontalArrangement = Arrangement.spacedBy(10.dp)
                            ) {
                                Icon(
                                    imageVector = Icons.Rounded.PhoneAndroid,
                                    contentDescription = null,
                                    tint = MaterialTheme.colorScheme.primary,
                                    modifier = Modifier.size(18.dp)
                                )
                                Text(
                                    text = "Quick Demo: 01712345678",
                                    style = MaterialTheme.typography.labelLarge.copy(
                                        color = MaterialTheme.colorScheme.primary,
                                        fontWeight = FontWeight.SemiBold
                                    )
                                )
                            }
                            Surface(
                                shape = RoundedCornerShape(10.dp),
                                color = MaterialTheme.colorScheme.primaryContainer
                            ) {
                                Text(
                                    text = "Auto Fill",
                                    style = MaterialTheme.typography.labelSmall.copy(
                                        color = MaterialTheme.colorScheme.primary,
                                        fontWeight = FontWeight.Bold
                                    ),
                                    modifier = Modifier.padding(horizontal = 10.dp, vertical = 4.dp)
                                )
                            }
                        }
                    }
                }
            }

            Spacer(modifier = Modifier.height(20.dp))

            BiometricAuthRow(
                onBiometricClick = { method ->
                    Toast.makeText(context, "$method authentication successful", Toast.LENGTH_SHORT).show()
                    onQuickLogin("01700000000")
                }
            )
        }
    }
}

@Composable
fun WalletVideoPromoCard(
    isOtpSent: Boolean,
    phoneNumber: String,
    modifier: Modifier = Modifier
) {
    var isPlaying by remember { mutableStateOf(true) }
    var activeScene by remember { mutableIntStateOf(0) }
    var reelProgress by remember { mutableFloatStateOf(0f) }

    LaunchedEffect(isPlaying, isOtpSent) {
        if (isOtpSent) {
            activeScene = 0
            return@LaunchedEffect
        }
        while (isPlaying) {
            delay(50.milliseconds)
            reelProgress += 0.005f
            if (reelProgress >= 1f) {
                reelProgress = 0f
            }
            activeScene = ((reelProgress * 3f).toInt()).coerceIn(0, 2)
        }
    }

    val infiniteTransition = rememberInfiniteTransition(label = "walletVideoReel")
    val wavePhase by infiniteTransition.animateFloat(
        initialValue = 0f,
        targetValue = (2f * PI).toFloat(),
        animationSpec = infiniteRepeatable(
            animation = tween(durationMillis = 3600, easing = LinearEasing),
            repeatMode = RepeatMode.Restart
        ),
        label = "wavePhase"
    )
    val pulseScale by infiniteTransition.animateFloat(
        initialValue = 0.75f,
        targetValue = 1.15f,
        animationSpec = infiniteRepeatable(
            animation = tween(durationMillis = 1500, easing = LinearEasing),
            repeatMode = RepeatMode.Reverse
        ),
        label = "pulseScale"
    )
    val packetTravel by infiniteTransition.animateFloat(
        initialValue = 0f,
        targetValue = 1f,
        animationSpec = infiniteRepeatable(
            animation = tween(durationMillis = 2000, easing = LinearEasing),
            repeatMode = RepeatMode.Restart
        ),
        label = "packetTravel"
    )

    val sceneTitles = listOf(
        "Smart Mobile Wallet",
        "Instant Gift & Share",
        "5G Packs & Flexiplan"
    )
    val sceneSubtitles = listOf(
        "Top up, track balance and earn GP Points in one tap",
        "Send data, minutes and balance to friends in seconds",
        "Build custom bundles with exclusive wallet savings"
    )

    Card(
        modifier = modifier
            .fillMaxWidth()
            .height(174.dp),
        shape = RoundedCornerShape(24.dp),
        colors = CardDefaults.cardColors(containerColor = Color.Transparent),
        elevation = CardDefaults.cardElevation(defaultElevation = 6.dp)
    ) {
        Box(
            modifier = Modifier
                .fillMaxSize()
                .background(
                    Brush.linearGradient(
                        colors = listOf(WalletNavyDeep, WalletNavyMid, WalletBlueElectric)
                    )
                )
        ) {
            Canvas(modifier = Modifier.fillMaxSize()) {
                val w = size.width
                val h = size.height
                val phase = if (isPlaying) wavePhase else 0.8f
                val travel = if (isPlaying) packetTravel else 0.5f
                val pulse = if (isPlaying) pulseScale else 0.95f

                // Flowing background wave curve
                val wavePath = Path().apply {
                    moveTo(0f, h * 0.72f)
                    var x = 0f
                    while (x <= w) {
                        val y = h * 0.72f + sin((x / w) * 2.5f * PI + phase).toFloat() * (h * 0.08f)
                        lineTo(x, y)
                        x += 12f
                    }
                    lineTo(w, h)
                    lineTo(0f, h)
                    close()
                }
                drawPath(
                    path = wavePath,
                    color = WalletSkyAccent.copy(alpha = 0.14f)
                )

                // Animated scene motion graphic on right side
                val centerX = w * 0.82f
                val centerY = h * 0.48f

                when {
                    isOtpSent || activeScene == 0 -> {
                        // Orbiting wallet card + floating bars
                        drawCircle(
                            color = WalletSkyAccent.copy(alpha = 0.18f),
                            radius = 38.dp.toPx() * pulse,
                            center = Offset(centerX, centerY)
                        )
                        drawRoundRect(
                            color = Color.White.copy(alpha = 0.18f),
                            topLeft = Offset(centerX - 34.dp.toPx(), centerY - 22.dp.toPx()),
                            size = Size(68.dp.toPx(), 44.dp.toPx()),
                            cornerRadius = CornerRadius(10.dp.toPx(), 10.dp.toPx())
                        )
                        // Animated chart bars inside card
                        for (i in 0..3) {
                            val barH = (10f + 12f * ((sin(phase + i * 1.1f) + 1f) / 2f)).dp.toPx()
                            drawRoundRect(
                                color = if (i == 3) GpGreenAccent else Color.White.copy(alpha = 0.8f),
                                topLeft = Offset(
                                    centerX - 20.dp.toPx() + i * 11.dp.toPx(),
                                    centerY + 12.dp.toPx() - barH
                                ),
                                size = Size(6.dp.toPx(), barH),
                                cornerRadius = CornerRadius(3.dp.toPx(), 3.dp.toPx())
                            )
                        }
                    }
                    activeScene == 1 -> {
                        // Gift transfer arc between two nodes
                        val startPt = Offset(w * 0.68f, h * 0.60f)
                        val endPt = Offset(w * 0.90f, h * 0.34f)
                        drawLine(
                            color = Color.White.copy(alpha = 0.28f),
                            start = startPt,
                            end = endPt,
                            strokeWidth = 2.dp.toPx(),
                            cap = StrokeCap.Round
                        )
                        drawCircle(
                            color = GpOrangeAccent,
                            radius = 9.dp.toPx(),
                            center = startPt
                        )
                        drawCircle(
                            color = GpGreenAccent,
                            radius = 9.dp.toPx(),
                            center = endPt
                        )
                        val orbX = startPt.x + (endPt.x - startPt.x) * travel
                        val orbY = startPt.y + (endPt.y - startPt.y) * travel - sin(travel * PI).toFloat() * 18.dp.toPx()
                        drawCircle(
                            color = Color.White,
                            radius = 5.dp.toPx(),
                            center = Offset(orbX, orbY)
                        )
                    }
                    else -> {
                        // 5G pulse rings + orbiting satellite dot
                        for (ring in 1..3) {
                            drawCircle(
                                color = WalletSkyAccent.copy(alpha = 0.25f / ring),
                                radius = (14 * ring).dp.toPx() * pulse,
                                center = Offset(centerX, centerY),
                                style = Stroke(width = 2.dp.toPx())
                            )
                        }
                        val orbitX = centerX + cos(phase) * 28.dp.toPx()
                        val orbitY = centerY + sin(phase) * 28.dp.toPx()
                        drawCircle(
                            color = GpGreenAccent,
                            radius = 5.dp.toPx(),
                            center = Offset(orbitX, orbitY)
                        )
                    }
                }
            }

            Column(
                modifier = Modifier
                    .fillMaxSize()
                    .padding(16.dp),
                verticalArrangement = Arrangement.SpaceBetween
            ) {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Surface(
                        shape = RoundedCornerShape(10.dp),
                        color = Color.White.copy(alpha = 0.14f)
                    ) {
                        Row(
                            modifier = Modifier.padding(horizontal = 10.dp, vertical = 4.dp),
                            verticalAlignment = Alignment.CenterVertically,
                            horizontalArrangement = Arrangement.spacedBy(6.dp)
                        ) {
                            Box(
                                modifier = Modifier
                                    .size(7.dp)
                                    .background(
                                        color = if (isPlaying) GpGreenAccent else GpOrangeAccent,
                                        shape = CircleShape
                                    )
                            )
                            Text(
                                text = if (isOtpSent) "OTP VERIFICATION" else "MYGP WALLET REEL",
                                style = MaterialTheme.typography.labelSmall.copy(fontWeight = FontWeight.Bold),
                                color = Color.White
                            )
                        }
                    }

                    if (!isOtpSent) {
                        Surface(
                            shape = CircleShape,
                            color = Color.White.copy(alpha = 0.16f),
                            modifier = Modifier
                                .size(30.dp)
                                .clip(CircleShape)
                                .clickable { isPlaying = !isPlaying }
                        ) {
                            Box(contentAlignment = Alignment.Center) {
                                Icon(
                                    imageVector = if (isPlaying) Icons.Rounded.Pause else Icons.Rounded.PlayArrow,
                                    contentDescription = if (isPlaying) "Pause animation" else "Play animation",
                                    tint = Color.White,
                                    modifier = Modifier.size(16.dp)
                                )
                            }
                        }
                    }
                }

                Box(modifier = Modifier.fillMaxWidth(0.68f)) {
                    if (isOtpSent) {
                        Column {
                            Text(
                                text = "Enter Verification Code",
                                style = MaterialTheme.typography.titleLarge.copy(fontWeight = FontWeight.ExtraBold),
                                color = Color.White
                            )
                            Spacer(modifier = Modifier.height(4.dp))
                            Text(
                                text = "4-digit OTP sent to +880 $phoneNumber",
                                style = MaterialTheme.typography.bodySmall,
                                color = Color.White.copy(alpha = 0.85f)
                            )
                        }
                    } else {
                        AnimatedContent(
                            targetState = activeScene,
                            transitionSpec = { fadeIn(tween(350)) togetherWith fadeOut(tween(250)) },
                            label = "videoSceneText"
                        ) { scene ->
                            Column {
                                Text(
                                    text = sceneTitles[scene],
                                    style = MaterialTheme.typography.titleLarge.copy(fontWeight = FontWeight.ExtraBold),
                                    color = Color.White
                                )
                                Spacer(modifier = Modifier.height(4.dp))
                                Text(
                                    text = sceneSubtitles[scene],
                                    style = MaterialTheme.typography.bodySmall,
                                    color = Color.White.copy(alpha = 0.85f),
                                    maxLines = 2
                                )
                            }
                        }
                    }
                }

                // Bottom video timeline scrubber
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.spacedBy(6.dp),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    repeat(3) { index ->
                        val segmentFill = when {
                            isOtpSent -> if (index == 0) 1f else 0.25f
                            index < activeScene -> 1f
                            index == activeScene -> ((reelProgress * 3f) - index).coerceIn(0.05f, 1f)
                            else -> 0f
                        }
                        Box(
                            modifier = Modifier
                                .weight(1f)
                                .height(3.dp)
                                .clip(RoundedCornerShape(2.dp))
                                .background(Color.White.copy(alpha = 0.22f))
                        ) {
                            Box(
                                modifier = Modifier
                                    .fillMaxWidth(segmentFill)
                                    .height(3.dp)
                                    .background(Color.White)
                            )
                        }
                    }
                }
            }
        }
    }
}

/**
 * 1. GP Branded Header with Language Switch Toggle Button (EN / BN)
 */
@Composable
fun GpBrandHeader(
    currentLanguage: String,
    onLanguageToggle: (String) -> Unit,
    modifier: Modifier = Modifier
) {
    Row(
        modifier = modifier.fillMaxWidth(),
        horizontalArrangement = Arrangement.SpaceBetween,
        verticalAlignment = Alignment.CenterVertically
    ) {
        // GP Brand Logo & Name
        Row(
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(10.dp)
        ) {
            // Drawn GP Cyan Brand Emblem Icon
            Canvas(modifier = Modifier.size(38.dp)) {
                val radius = size.minDimension / 2f
                drawCircle(
                    brush = Brush.radialGradient(
                        colors = listOf(GpCyanLight, GpCyanDark)
                    ),
                    radius = radius
                )
                val path = Path().apply {
                    moveTo(size.width * 0.28f, size.height * 0.72f)
                    cubicTo(
                        size.width * 0.18f, size.height * 0.28f,
                        size.width * 0.62f, size.height * 0.18f,
                        size.width * 0.82f, size.height * 0.38f
                    )
                    cubicTo(
                        size.width * 0.72f, size.height * 0.68f,
                        size.width * 0.42f, size.height * 0.82f,
                        size.width * 0.28f, size.height * 0.72f
                    )
                    close()
                }
                drawPath(path = path, color = Color.White)
            }

            Column {
                Text(
                    text = "myGP",
                    style = MaterialTheme.typography.titleLarge.copy(
                        fontWeight = FontWeight.Bold,
                        color = MaterialTheme.colorScheme.primary
                    )
                )
                Text(
                    text = "Grameenphone",
                    style = MaterialTheme.typography.labelMedium.copy(
                        color = MaterialTheme.colorScheme.onSurfaceVariant
                    )
                )
            }
        }

        // Language Switcher Toggle Button (EN / BN)
        LanguageSwitchToggle(
            currentLanguage = currentLanguage,
            onLanguageToggle = onLanguageToggle
        )
    }
}

/**
 * Language Switch Toggle Button (EN / BN)
 */
@Composable
fun LanguageSwitchToggle(
    currentLanguage: String,
    onLanguageToggle: (String) -> Unit,
    modifier: Modifier = Modifier
) {
    Surface(
        modifier = modifier,
        shape = RoundedCornerShape(20.dp),
        color = MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.5f),
        border = BorderStroke(1.dp, MaterialTheme.colorScheme.outline.copy(alpha = 0.2f))
    ) {
        Row(
            modifier = Modifier.padding(3.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            val languages = listOf("EN", "BN")
            languages.forEach { lang ->
                val isSelected = currentLanguage == lang
                Surface(
                    modifier = Modifier
                        .clip(RoundedCornerShape(16.dp))
                        .clickable { onLanguageToggle(lang) },
                    shape = RoundedCornerShape(16.dp),
                    color = if (isSelected) MaterialTheme.colorScheme.primary else Color.Transparent
                ) {
                    Text(
                        text = lang,
                        modifier = Modifier.padding(horizontal = 14.dp, vertical = 6.dp),
                        style = MaterialTheme.typography.labelMedium.copy(
                            fontWeight = if (isSelected) FontWeight.Bold else FontWeight.Medium,
                            color = if (isSelected) MaterialTheme.colorScheme.onPrimary else MaterialTheme.colorScheme.onSurfaceVariant
                        )
                    )
                }
            }
        }
    }
}

/**
 * 2. BD Flag Representation (drawn using Compose Canvas / Shapes / Vector, NO emojis or non-ASCII)
 */
@Composable
fun BdFlagIcon(
    modifier: Modifier = Modifier
) {
    Canvas(modifier = modifier) {
        val width = size.width
        val height = size.height
        // Draw green rectangle background
        drawRect(
            color = Color(0xFF006A4E), // Bangladesh Green
            size = size
        )
        // Draw red circle slightly offset to left of center
        val radius = height * 0.28f
        val center = Offset(width * 0.45f, height * 0.5f)
        drawCircle(
            color = Color(0xFFF42A41), // Bangladesh Red
            radius = radius,
            center = center
        )
    }
}

/**
 * 2. Mobile Number Input Section with "+880" prefix and BD flag
 */
@Composable
fun MobileNumberInputField(
    phoneNumber: String,
    onPhoneNumberChanged: (String) -> Unit,
    errorMessage: String?,
    modifier: Modifier = Modifier,
    enabled: Boolean = true
) {
    OutlinedTextField(
        value = phoneNumber,
        onValueChange = onPhoneNumberChanged,
        enabled = enabled,
        modifier = modifier.fillMaxWidth(),
        label = { Text("Mobile Number") },
        placeholder = { Text("017XXXXXXXX") },
        leadingIcon = {
            Row(
                verticalAlignment = Alignment.CenterVertically,
                modifier = Modifier.padding(start = 12.dp, end = 4.dp)
            ) {
                // BD Flag Vector Canvas
                BdFlagIcon(
                    modifier = Modifier
                        .size(width = 24.dp, height = 16.dp)
                        .clip(RoundedCornerShape(2.dp))
                )
                Spacer(modifier = Modifier.width(6.dp))
                Text(
                    text = "+880",
                    style = MaterialTheme.typography.bodyMedium.copy(
                        fontWeight = FontWeight.Bold,
                        color = MaterialTheme.colorScheme.onSurface
                    )
                )
                Spacer(modifier = Modifier.width(6.dp))
                VerticalDivider(
                    modifier = Modifier
                        .height(20.dp)
                        .width(1.dp),
                    color = MaterialTheme.colorScheme.outlineVariant
                )
            }
        },
        isError = errorMessage != null,
        supportingText = {
            if (errorMessage != null) {
                Text(
                    text = errorMessage,
                    color = MaterialTheme.colorScheme.error,
                    style = MaterialTheme.typography.bodySmall
                )
            } else {
                Text(
                    text = "Enter 11-digit GP number (e.g. 017XXXXXXXX)",
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )
            }
        },
        singleLine = true,
        keyboardOptions = KeyboardOptions(
            keyboardType = KeyboardType.Phone,
            imeAction = ImeAction.Done
        ),
        shape = RoundedCornerShape(14.dp)
    )
}

/**
 * 3. 4-digit OTP Code Input Boxes
 */
@Composable
fun OtpCodeInputRow(
    otpCode: String,
    onOtpCodeChanged: (String) -> Unit,
    modifier: Modifier = Modifier
) {
    val focusRequester = remember { FocusRequester() }

    Box(
        modifier = modifier.fillMaxWidth(),
        contentAlignment = Alignment.Center
    ) {
        // Hidden BasicTextField capturing keyboard input
        BasicTextField(
            value = otpCode,
            onValueChange = { newValue ->
                if ((newValue.length <= 4) && newValue.all { it.isDigit() }) {
                    onOtpCodeChanged(newValue)
                }
            },
            keyboardOptions = KeyboardOptions(
                keyboardType = KeyboardType.Number,
                imeAction = ImeAction.Done
            ),
            modifier = Modifier
                .focusRequester(focusRequester)
                .size(1.dp)
                .alpha(0.01f)
        )

        // Visual 4-digit boxes
        Row(
            horizontalArrangement = Arrangement.spacedBy(14.dp),
            verticalAlignment = Alignment.CenterVertically,
            modifier = Modifier.clickable(
                interactionSource = remember { MutableInteractionSource() },
                indication = null
            ) {
                focusRequester.requestFocus()
            }
        ) {
            repeat(4) { index ->
                val digit = otpCode.getOrNull(index)?.toString() ?: ""
                val isFocused = (otpCode.length == index) || ((otpCode.length == 4) && (index == 3))

                Surface(
                    modifier = Modifier.size(58.dp, 62.dp),
                    shape = RoundedCornerShape(14.dp),
                    color = MaterialTheme.colorScheme.surface,
                    border = BorderStroke(
                        width = if (isFocused) 2.dp else 1.dp,
                        color = if (isFocused) MaterialTheme.colorScheme.primary else MaterialTheme.colorScheme.outline.copy(alpha = 0.3f)
                    ),
                    shadowElevation = if (isFocused) 3.dp else 0.dp
                ) {
                    Box(
                        contentAlignment = Alignment.Center,
                        modifier = Modifier.fillMaxSize()
                    ) {
                        Text(
                            text = digit,
                            style = MaterialTheme.typography.headlineSmall.copy(
                                fontWeight = FontWeight.Bold,
                                color = MaterialTheme.colorScheme.onSurface
                            )
                        )
                    }
                }
            }
        }
    }
}

/**
 * 3. Live/interactive Countdown Timer Readout
 */
@Composable
fun OtpTimerReadout(
    isOtpSent: Boolean,
    onResendClick: () -> Unit,
    modifier: Modifier = Modifier
) {
    var timerSeconds by remember(isOtpSent) { mutableIntStateOf(119) }
    var isTimerRunning by remember(isOtpSent) { mutableStateOf(isOtpSent) }

    LaunchedEffect(isOtpSent, isTimerRunning) {
        if (isOtpSent && isTimerRunning && (timerSeconds > 0)) {
            while (timerSeconds > 0) {
                delay(1.seconds)
                timerSeconds--
            }
            isTimerRunning = false
        }
    }

    val minutes = timerSeconds / 60
    val seconds = timerSeconds % 60
    val formattedTime = String.format(Locale.US, "%02d:%02d", minutes, seconds)

    Row(
        modifier = modifier.fillMaxWidth(),
        horizontalArrangement = Arrangement.Center,
        verticalAlignment = Alignment.CenterVertically
    ) {
        if (timerSeconds > 0) {
            Text(
                text = "Resend OTP in ",
                style = MaterialTheme.typography.bodyMedium.copy(
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )
            )
            Text(
                text = formattedTime,
                style = MaterialTheme.typography.bodyMedium.copy(
                    fontWeight = FontWeight.Bold,
                    color = MaterialTheme.colorScheme.primary
                )
            )
        } else {
            TextButton(
                onClick = {
                    timerSeconds = 119
                    isTimerRunning = true
                    onResendClick()
                }
            ) {
                Text(
                    text = "Resend OTP Code",
                    style = MaterialTheme.typography.bodyMedium.copy(
                        fontWeight = FontWeight.Bold,
                        color = MaterialTheme.colorScheme.primary
                    )
                )
            }
        }
    }
}

/**
 * 4. Gradient Action Button "Continue with OTP" (Grameenphone cyan gradient)
 */
@Composable
fun GradientActionButton(
    text: String,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    enabled: Boolean = true,
    isLoading: Boolean = false
) {
    val gradientBrush = Brush.horizontalGradient(
        colors = listOf(
            GpCyanLight,
            GpCyanDark
        )
    )

    Surface(
        modifier = modifier
            .fillMaxWidth()
            .height(52.dp)
            .clip(RoundedCornerShape(16.dp))
            .clickable(enabled = enabled && !isLoading, onClick = onClick),
        shape = RoundedCornerShape(16.dp),
        color = Color.Transparent,
        shadowElevation = if (enabled) 4.dp else 0.dp
    ) {
        Box(
            modifier = Modifier
                .fillMaxSize()
                .background(
                    brush = if (enabled) gradientBrush else Brush.horizontalGradient(
                        colors = listOf(
                            MaterialTheme.colorScheme.onSurface.copy(alpha = 0.12f),
                            MaterialTheme.colorScheme.onSurface.copy(alpha = 0.12f)
                        )
                    )
                ),
            contentAlignment = Alignment.Center
        ) {
            if (isLoading) {
                CircularProgressIndicator(
                    modifier = Modifier.size(24.dp),
                    color = Color.White,
                    strokeWidth = 2.5.dp
                )
            } else {
                Text(
                    text = text,
                    style = MaterialTheme.typography.titleMedium.copy(
                        fontWeight = FontWeight.Bold,
                        color = if (enabled) Color.White else MaterialTheme.colorScheme.onSurface.copy(alpha = 0.38f)
                    )
                )
            }
        }
    }
}

/**
 * 5. Biometric Face / Fingerprint Authentication Options Row
 */
@Composable
fun BiometricAuthRow(
    onBiometricClick: (String) -> Unit,
    modifier: Modifier = Modifier
) {
    Column(
        modifier = modifier.fillMaxWidth(),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.spacedBy(16.dp)
    ) {
        Row(
            modifier = Modifier.fillMaxWidth(),
            verticalAlignment = Alignment.CenterVertically
        ) {
            HorizontalDivider(
                modifier = Modifier.weight(1f),
                color = MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.6f)
            )
            Text(
                text = "  Or Quick Biometric Login  ",
                style = MaterialTheme.typography.labelMedium.copy(
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )
            )
            HorizontalDivider(
                modifier = Modifier.weight(1f),
                color = MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.6f)
            )
        }

        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.spacedBy(14.dp)
        ) {
            // Fingerprint Button
            OutlinedCard(
                onClick = { onBiometricClick("Fingerprint") },
                modifier = Modifier.weight(1f),
                shape = RoundedCornerShape(14.dp),
                border = BorderStroke(1.dp, MaterialTheme.colorScheme.outline.copy(alpha = 0.25f))
            ) {
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(vertical = 12.dp, horizontal = 12.dp),
                    horizontalArrangement = Arrangement.Center,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Icon(
                        imageVector = Icons.Rounded.Fingerprint,
                        contentDescription = "Fingerprint Login",
                        tint = MaterialTheme.colorScheme.primary,
                        modifier = Modifier.size(22.dp)
                    )
                    Spacer(modifier = Modifier.width(8.dp))
                    Text(
                        text = "Fingerprint",
                        style = MaterialTheme.typography.labelLarge.copy(
                            fontWeight = FontWeight.Medium,
                            color = MaterialTheme.colorScheme.onSurface
                        )
                    )
                }
            }

            // Face ID Button
            OutlinedCard(
                onClick = { onBiometricClick("Face ID") },
                modifier = Modifier.weight(1f),
                shape = RoundedCornerShape(14.dp),
                border = BorderStroke(1.dp, MaterialTheme.colorScheme.outline.copy(alpha = 0.25f))
            ) {
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(vertical = 12.dp, horizontal = 12.dp),
                    horizontalArrangement = Arrangement.Center,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Icon(
                        imageVector = Icons.Rounded.Face,
                        contentDescription = "Face ID Login",
                        tint = MaterialTheme.colorScheme.primary,
                        modifier = Modifier.size(22.dp)
                    )
                    Spacer(modifier = Modifier.width(8.dp))
                    Text(
                        text = "Face ID",
                        style = MaterialTheme.typography.labelLarge.copy(
                            fontWeight = FontWeight.Medium,
                            color = MaterialTheme.colorScheme.onSurface
                        )
                    )
                }
            }
        }
    }
}

/**
 * 6. Interactive Compose Previews (@Preview) for Light and Dark modes
 */
@Preview(name = "Login Screen Light", showBackground = true)
@Composable
fun LoginScreenLightPreview() {
    MYGPTheme(darkTheme = false) {
        LoginScreen(
            uiState = LoginUiState(phoneNumber = "01712345678"),
            onPhoneNumberChanged = {},
            onOtpCodeChanged = {},
            onSendOtp = {},
            onVerifyOtp = {},
            onQuickLogin = {},
            onLoginSuccess = {}
        )
    }
}

@Preview(name = "Login Screen OTP Sent Light", showBackground = true)
@Composable
fun LoginScreenOtpSentLightPreview() {
    MYGPTheme(darkTheme = false) {
        LoginScreen(
            uiState = LoginUiState(
                phoneNumber = "01712345678",
                isOtpSent = true,
                otpCode = "12"
            ),
            onPhoneNumberChanged = {},
            onOtpCodeChanged = {},
            onSendOtp = {},
            onVerifyOtp = {},
            onQuickLogin = {},
            onLoginSuccess = {}
        )
    }
}

@Preview(name = "Login Screen Dark", uiMode = Configuration.UI_MODE_NIGHT_YES, showBackground = true)
@Composable
fun LoginScreenDarkPreview() {
    MYGPTheme(darkTheme = true) {
        LoginScreen(
            uiState = LoginUiState(phoneNumber = "01712345678"),
            onPhoneNumberChanged = {},
            onOtpCodeChanged = {},
            onSendOtp = {},
            onVerifyOtp = {},
            onQuickLogin = {},
            onLoginSuccess = {}
        )
    }
}

@Preview(name = "Login Screen OTP Sent Dark", uiMode = Configuration.UI_MODE_NIGHT_YES, showBackground = true)
@Composable
fun LoginScreenOtpSentDarkPreview() {
    MYGPTheme(darkTheme = true) {
        LoginScreen(
            uiState = LoginUiState(
                phoneNumber = "01712345678",
                isOtpSent = true,
                otpCode = "1234"
            ),
            onPhoneNumberChanged = {},
            onOtpCodeChanged = {},
            onSendOtp = {},
            onVerifyOtp = {},
            onQuickLogin = {},
            onLoginSuccess = {}
        )
    }
}
