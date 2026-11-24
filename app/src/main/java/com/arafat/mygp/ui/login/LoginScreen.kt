package com.arafat.mygp.ui.login

import android.content.res.Configuration
import android.widget.Toast
import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.core.FastOutSlowInEasing
import androidx.compose.animation.core.LinearEasing
import androidx.compose.animation.core.RepeatMode
import androidx.compose.animation.core.Spring
import androidx.compose.animation.core.animateFloat
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.infiniteRepeatable
import androidx.compose.animation.core.rememberInfiniteTransition
import androidx.compose.animation.core.spring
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
import androidx.compose.foundation.gestures.detectDragGestures
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.isSystemInDarkTheme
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
import androidx.compose.material.icons.rounded.Lock
import androidx.compose.material.icons.rounded.Pause
import androidx.compose.material.icons.rounded.PhoneAndroid
import androidx.compose.material.icons.rounded.PlayArrow
import androidx.compose.material.icons.rounded.Shield
import androidx.compose.material.icons.rounded.VerifiedUser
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
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.arafat.mygp.ui.components.WalletIconBadge
import com.arafat.mygp.ui.components.WalletSurfaceCard
import com.arafat.mygp.ui.theme.GpCyanDark
import com.arafat.mygp.ui.theme.GpCyanLight
import com.arafat.mygp.ui.theme.GpGreenAccent
import com.arafat.mygp.ui.theme.GpOrangeAccent
import com.arafat.mygp.ui.theme.MYGPTheme
import com.arafat.mygp.ui.theme.WalletBlueElectric
import com.arafat.mygp.ui.theme.WalletNavyDeep
import com.arafat.mygp.ui.theme.WalletNavyMid
import com.arafat.mygp.ui.theme.WalletPurpleAccent
import com.arafat.mygp.ui.theme.WalletSkyAccent
import kotlinx.coroutines.delay
import java.util.Locale
import kotlin.math.PI
import kotlin.math.cos
import kotlin.math.sin
import kotlin.time.Duration.Companion.milliseconds
import kotlin.time.Duration.Companion.seconds

private data class Vec3(val x: Float, val y: Float, val z: Float)

private fun rotateVec3(v: Vec3, ax: Float, ay: Float, az: Float): Vec3 {
    val cosX = cos(ax)
    val sinX = sin(ax)
    val y1 = v.y * cosX - v.z * sinX
    val z1 = v.y * sinX + v.z * cosX

    val cosY = cos(ay)
    val sinY = sin(ay)
    val x2 = v.x * cosY + z1 * sinY
    val z2 = -v.x * sinY + z1 * cosY

    val cosZ = cos(az)
    val sinZ = sin(az)
    val x3 = x2 * cosZ - y1 * sinZ
    val y3 = x2 * sinZ + y1 * cosZ

    return Vec3(x3, y3, z2)
}

private fun projectVec3(
    v: Vec3,
    center: Offset,
    scale: Float,
    fov: Float = 3.6f
): Offset {
    val depth = (fov + v.z).coerceAtLeast(0.6f)
    val factor = (fov / depth) * scale
    return Offset(center.x + v.x * factor, center.y + v.y * factor)
}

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
    var screenEntered by remember { mutableStateOf(false) }
    val context = LocalContext.current

    LaunchedEffect(Unit) {
        screenEntered = true
    }

    LaunchedEffect(uiState.isLoggedIn) {
        if (uiState.isLoggedIn) {
            onLoginSuccess()
        }
    }

    val entryScale by animateFloatAsState(
        targetValue = if (screenEntered) 1f else 0.94f,
        animationSpec = spring(dampingRatio = 0.72f, stiffness = Spring.StiffnessLow),
        label = "screenEntryScale"
    )
    val entryPitch by animateFloatAsState(
        targetValue = if (screenEntered) 0f else 10f,
        animationSpec = tween(durationMillis = 700, easing = FastOutSlowInEasing),
        label = "screenEntryPitch"
    )
    val formFlipAngle by animateFloatAsState(
        targetValue = if (uiState.isOtpSent) 360f else 0f,
        animationSpec = spring(dampingRatio = 0.78f, stiffness = Spring.StiffnessMediumLow),
        label = "formFlipAngle"
    )
    val formCardLift by animateFloatAsState(
        targetValue = if (uiState.isOtpSent) 1.015f else 1f,
        animationSpec = spring(dampingRatio = 0.7f),
        label = "formCardLift"
    )

    val infiniteTransition = rememberInfiniteTransition(label = "lockScreen3dMaster")
    val globalPhase by infiniteTransition.animateFloat(
        initialValue = 0f,
        targetValue = (2f * PI).toFloat(),
        animationSpec = infiniteRepeatable(
            animation = tween(durationMillis = 12000, easing = LinearEasing),
            repeatMode = RepeatMode.Restart
        ),
        label = "globalPhase"
    )
    val shimmerOffset by infiniteTransition.animateFloat(
        initialValue = -0.5f,
        targetValue = 1.6f,
        animationSpec = infiniteRepeatable(
            animation = tween(durationMillis = 3200, easing = FastOutSlowInEasing),
            repeatMode = RepeatMode.Restart
        ),
        label = "shimmerOffset"
    )

    Scaffold(
        modifier = modifier.fillMaxSize(),
        containerColor = Color.Transparent,
    ) { innerPadding ->
        Box(modifier = Modifier.fillMaxSize()) {
            LockScreen3DBackdrop(
                phase = globalPhase,
                isOtpSent = uiState.isOtpSent,
                modifier = Modifier.fillMaxSize()
            )

            Column(
                modifier = Modifier
                    .fillMaxSize()
                    .padding(innerPadding)
                    .verticalScroll(rememberScrollState())
                    .padding(horizontal = 20.dp, vertical = 16.dp)
                    .graphicsLayer {
                        scaleX = entryScale
                        scaleY = entryScale
                        rotationX = entryPitch
                        cameraDistance = 16f * density
                    },
                horizontalAlignment = Alignment.CenterHorizontally,
                verticalArrangement = Arrangement.SpaceBetween,
            ) {
                Column(
                    horizontalAlignment = Alignment.CenterHorizontally,
                    verticalArrangement = Arrangement.spacedBy(16.dp),
                ) {
                    GpBrandHeader(
                        currentLanguage = currentLanguage,
                        phase = globalPhase,
                        onLanguageToggle = { selectedLang ->
                            currentLanguage = selectedLang
                            Toast.makeText(context, "Language set to $selectedLang", Toast.LENGTH_SHORT).show()
                        }
                    )

                    WalletVideoPromoCard(
                        isOtpSent = uiState.isOtpSent,
                        phoneNumber = uiState.phoneNumber,
                        globalPhase = globalPhase,
                        shimmerOffset = shimmerOffset
                    )

                    Box(
                        modifier = Modifier
                            .fillMaxWidth()
                            .graphicsLayer {
                                val normalized = (formFlipAngle % 360f)
                                val safeTilt = if (normalized > 90f && normalized < 270f) {
                                    normalized - 180f
                                } else {
                                    normalized
                                }
                                rotationX = safeTilt * 0.14f
                                scaleX = formCardLift
                                scaleY = formCardLift
                                cameraDistance = 14f * density
                            }
                    ) {
                        WalletSurfaceCard(
                            borderColor = MaterialTheme.colorScheme.primary.copy(alpha = 0.28f)
                        ) {
                            Column(
                                modifier = Modifier.padding(18.dp),
                                verticalArrangement = Arrangement.spacedBy(14.dp)
                            ) {
                                Row(
                                    modifier = Modifier.fillMaxWidth(),
                                    horizontalArrangement = Arrangement.SpaceBetween,
                                    verticalAlignment = Alignment.CenterVertically
                                ) {
                                    Row(
                                        verticalAlignment = Alignment.CenterVertically,
                                        horizontalArrangement = Arrangement.spacedBy(10.dp)
                                    ) {
                                        WalletIconBadge(
                                            icon = if (uiState.isOtpSent) Icons.Rounded.VerifiedUser else Icons.Rounded.Lock,
                                            tint = if (uiState.isOtpSent) GpGreenAccent else WalletBlueElectric,
                                            sizeDp = 38
                                        )
                                        Column {
                                            Text(
                                                text = if (uiState.isOtpSent) "2-Step OTP Unlock" else "Secure Wallet Unlock",
                                                style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold),
                                                color = MaterialTheme.colorScheme.onSurface
                                            )
                                            Text(
                                                text = if (uiState.isOtpSent) "Verify code to open wallet" else "3D encrypted GP sign-in",
                                                style = MaterialTheme.typography.labelSmall,
                                                color = MaterialTheme.colorScheme.onSurfaceVariant
                                            )
                                        }
                                    }

                                    Surface(
                                        shape = RoundedCornerShape(10.dp),
                                        color = if (uiState.isOtpSent) {
                                            GpGreenAccent.copy(alpha = 0.14f)
                                        } else {
                                            MaterialTheme.colorScheme.primaryContainer
                                        }
                                    ) {
                                        Text(
                                            text = if (uiState.isOtpSent) "OTP" else "LOCKED",
                                            style = MaterialTheme.typography.labelSmall.copy(
                                                fontWeight = FontWeight.ExtraBold,
                                                letterSpacing = 0.6.sp
                                            ),
                                            color = if (uiState.isOtpSent) GpGreenAccent else MaterialTheme.colorScheme.primary,
                                            modifier = Modifier.padding(horizontal = 8.dp, vertical = 4.dp)
                                        )
                                    }
                                }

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
                                        verticalArrangement = Arrangement.spacedBy(14.dp),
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
                                    text = if (uiState.isOtpSent) "Verify & Unlock Wallet" else "Continue with OTP",
                                    shimmerOffset = shimmerOffset,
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
                    }

                    if (!uiState.isOtpSent) {
                        WalletSurfaceCard(
                            onClick = { onQuickLogin("01712345678") },
                            borderColor = MaterialTheme.colorScheme.primary.copy(alpha = 0.38f)
                        ) {
                            Row(
                                modifier = Modifier
                                    .fillMaxWidth()
                                    .padding(horizontal = 14.dp, vertical = 12.dp),
                                verticalAlignment = Alignment.CenterVertically,
                                horizontalArrangement = Arrangement.SpaceBetween
                            ) {
                                Row(
                                    verticalAlignment = Alignment.CenterVertically,
                                    horizontalArrangement = Arrangement.spacedBy(10.dp)
                                ) {
                                    WalletIconBadge(
                                        icon = Icons.Rounded.PhoneAndroid,
                                        tint = WalletBlueElectric,
                                        sizeDp = 36
                                    )
                                    Column {
                                        Text(
                                            text = "Quick Demo Unlock",
                                            style = MaterialTheme.typography.labelLarge.copy(
                                                color = MaterialTheme.colorScheme.onSurface,
                                                fontWeight = FontWeight.Bold
                                            )
                                        )
                                        Text(
                                            text = "01712345678",
                                            style = MaterialTheme.typography.labelSmall,
                                            color = MaterialTheme.colorScheme.primary
                                        )
                                    }
                                }
                                Surface(
                                    shape = RoundedCornerShape(12.dp),
                                    color = WalletBlueElectric
                                ) {
                                    Text(
                                        text = "Instant Open",
                                        style = MaterialTheme.typography.labelSmall.copy(
                                            color = Color.White,
                                            fontWeight = FontWeight.Bold
                                        ),
                                        modifier = Modifier.padding(horizontal = 12.dp, vertical = 6.dp)
                                    )
                                }
                            }
                        }
                    }
                }

                Spacer(modifier = Modifier.height(18.dp))

                BiometricAuthRow(
                    phase = globalPhase,
                    onBiometricClick = { method ->
                        Toast.makeText(context, "$method authentication successful", Toast.LENGTH_SHORT).show()
                        onQuickLogin("01700000000")
                    }
                )
            }
        }
    }
}

@Composable
fun LockScreen3DBackdrop(
    phase: Float,
    isOtpSent: Boolean,
    modifier: Modifier = Modifier
) {
    val isDark = isSystemInDarkTheme()
    val bgTop = if (isDark) Color(0xFF050B16) else Color(0xFFEAF3FF)
    val bgMid = if (isDark) Color(0xFF0A1930) else Color(0xFFF3F8FF)
    val bgBottom = if (isDark) Color(0xFF081020) else Color(0xFFF8FAFF)

    val gridColor = if (isDark) WalletSkyAccent.copy(alpha = 0.16f) else WalletBlueElectric.copy(alpha = 0.11f)
    val wireframeColor = if (isOtpSent) {
        GpGreenAccent.copy(alpha = if (isDark) 0.30f else 0.22f)
    } else {
        WalletSkyAccent.copy(alpha = if (isDark) 0.28f else 0.22f)
    }
    val secondaryWireColor = WalletPurpleAccent.copy(alpha = if (isDark) 0.26f else 0.18f)

    Box(
        modifier = modifier.background(
            Brush.verticalGradient(colors = listOf(bgTop, bgMid, bgBottom))
        )
    ) {
        Canvas(modifier = Modifier.fillMaxSize()) {
            val w = size.width
            val h = size.height

            // Soft 3D ambient radial glows
            drawCircle(
                brush = Brush.radialGradient(
                    colors = listOf(
                        WalletBlueElectric.copy(alpha = if (isDark) 0.26f else 0.14f),
                        Color.Transparent
                    ),
                    center = Offset(w * 0.18f, h * 0.14f),
                    radius = w * 0.62f
                ),
                radius = w * 0.62f,
                center = Offset(w * 0.18f, h * 0.14f)
            )
            drawCircle(
                brush = Brush.radialGradient(
                    colors = listOf(
                        WalletPurpleAccent.copy(alpha = if (isDark) 0.22f else 0.12f),
                        Color.Transparent
                    ),
                    center = Offset(w * 0.85f, h * 0.56f),
                    radius = w * 0.55f
                ),
                radius = w * 0.55f,
                center = Offset(w * 0.85f, h * 0.56f)
            )

            // 3D Perspective Floor Grid near bottom
            val horizonY = h * 0.66f
            val vanishX = w * 0.5f + sin(phase) * (w * 0.04f)
            for (i in -5..5) {
                val bottomX = w * 0.5f + i * (w * 0.24f)
                drawLine(
                    color = gridColor,
                    start = Offset(vanishX, horizonY),
                    end = Offset(bottomX, h),
                    strokeWidth = 1.dp.toPx()
                )
            }
            for (row in 1..6) {
                val t = (row / 6f)
                val y = horizonY + (h - horizonY) * (t * t)
                drawLine(
                    color = gridColor.copy(alpha = gridColor.alpha * (0.4f + 0.6f * t)),
                    start = Offset(0f, y),
                    end = Offset(w, y),
                    strokeWidth = 1.dp.toPx()
                )
            }

            // Floating 3D Octahedron Wireframe (top-right depth)
            val octaVertices = listOf(
                Vec3(0f, -1.1f, 0f),
                Vec3(1f, 0f, 0f),
                Vec3(0f, 0f, 1f),
                Vec3(-1f, 0f, 0f),
                Vec3(0f, 0f, -1f),
                Vec3(0f, 1.1f, 0f)
            )
            val octaEdges = listOf(
                0 to 1, 0 to 2, 0 to 3, 0 to 4,
                5 to 1, 5 to 2, 5 to 3, 5 to 4,
                1 to 2, 2 to 3, 3 to 4, 4 to 1
            )
            val octaCenter = Offset(w * 0.84f, h * 0.16f + sin(phase * 2f) * 12.dp.toPx())
            val projectedOcta = octaVertices.map { v ->
                val rotated = rotateVec3(v, phase * 0.8f, phase * 1.2f, phase * 0.4f)
                projectVec3(rotated, octaCenter, scale = 42.dp.toPx())
            }
            octaEdges.forEach { (a, b) ->
                drawLine(
                    color = wireframeColor,
                    start = projectedOcta[a],
                    end = projectedOcta[b],
                    strokeWidth = 1.5.dp.toPx(),
                    cap = StrokeCap.Round
                )
            }

            // Floating 3D Cube Wireframe (bottom-left depth)
            val cubeVertices = listOf(
                Vec3(-0.7f, -0.7f, -0.7f),
                Vec3(0.7f, -0.7f, -0.7f),
                Vec3(0.7f, 0.7f, -0.7f),
                Vec3(-0.7f, 0.7f, -0.7f),
                Vec3(-0.7f, -0.7f, 0.7f),
                Vec3(0.7f, -0.7f, 0.7f),
                Vec3(0.7f, 0.7f, 0.7f),
                Vec3(-0.7f, 0.7f, 0.7f)
            )
            val cubeEdges = listOf(
                0 to 1, 1 to 2, 2 to 3, 3 to 0,
                4 to 5, 5 to 6, 6 to 7, 7 to 4,
                0 to 4, 1 to 5, 2 to 6, 3 to 7
            )
            val cubeCenter = Offset(w * 0.14f, h * 0.76f + cos(phase * 1.5f) * 10.dp.toPx())
            val projectedCube = cubeVertices.map { v ->
                val rotated = rotateVec3(v, phase * 0.6f, -phase * 0.9f, phase * 0.5f)
                projectVec3(rotated, cubeCenter, scale = 34.dp.toPx())
            }
            cubeEdges.forEach { (a, b) ->
                drawLine(
                    color = secondaryWireColor,
                    start = projectedCube[a],
                    end = projectedCube[b],
                    strokeWidth = 1.3.dp.toPx(),
                    cap = StrokeCap.Round
                )
            }

            // Floating glossy 3D spheres
            val orb1Center = Offset(
                w * 0.12f + cos(phase) * 10.dp.toPx(),
                h * 0.34f + sin(phase * 2f) * 10.dp.toPx()
            )
            drawCircle(
                brush = Brush.radialGradient(
                    colors = listOf(
                        Color.White.copy(alpha = if (isDark) 0.28f else 0.85f),
                        WalletSkyAccent.copy(alpha = 0.32f),
                        Color.Transparent
                    ),
                    center = Offset(orb1Center.x - 6.dp.toPx(), orb1Center.y - 6.dp.toPx()),
                    radius = 22.dp.toPx()
                ),
                radius = 18.dp.toPx(),
                center = orb1Center
            )
        }
    }
}

@Composable
fun WalletVideoPromoCard(
    isOtpSent: Boolean,
    phoneNumber: String,
    modifier: Modifier = Modifier,
    globalPhase: Float = 0f,
    shimmerOffset: Float = 0f
) {
    var isPlaying by remember { mutableStateOf(true) }
    var activeScene by remember { mutableIntStateOf(0) }
    var reelProgress by remember { mutableFloatStateOf(0f) }

    var dragTiltX by remember { mutableFloatStateOf(0f) }
    var dragTiltY by remember { mutableFloatStateOf(0f) }

    val smoothDragX by animateFloatAsState(
        targetValue = dragTiltX,
        animationSpec = spring(dampingRatio = 0.65f, stiffness = Spring.StiffnessMediumLow),
        label = "dragTiltX"
    )
    val smoothDragY by animateFloatAsState(
        targetValue = dragTiltY,
        animationSpec = spring(dampingRatio = 0.65f, stiffness = Spring.StiffnessMediumLow),
        label = "dragTiltY"
    )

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
        initialValue = 0.80f,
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

    val autoTiltX = if (isPlaying) sin(globalPhase * 2f) * 3.5f else 0f
    val autoTiltY = if (isPlaying) cos(globalPhase * 2f) * 5.0f else 0f

    val sceneTitles = listOf(
        "3D Wallet Security",
        "Instant Gift & Share",
        "5G Packs & Flexiplan"
    )
    val sceneSubtitles = listOf(
        "Interactive 3D vault protects balance, SIM and GP Points",
        "Send data, minutes and balance to friends in seconds",
        "Build custom bundles with exclusive wallet savings"
    )

    Card(
        modifier = modifier
            .fillMaxWidth()
            .height(182.dp)
            .pointerInput(Unit) {
                detectDragGestures(
                    onDragEnd = {
                        dragTiltX = 0f
                        dragTiltY = 0f
                    },
                    onDragCancel = {
                        dragTiltX = 0f
                        dragTiltY = 0f
                    },
                    onDrag = { change, dragAmount ->
                        change.consume()
                        dragTiltY = (dragTiltY + dragAmount.x * 0.14f).coerceIn(-14f, 14f)
                        dragTiltX = (dragTiltX - dragAmount.y * 0.14f).coerceIn(-10f, 10f)
                    }
                )
            }
            .graphicsLayer {
                rotationX = autoTiltX + smoothDragX
                rotationY = autoTiltY + smoothDragY
                cameraDistance = 14f * density
            },
        shape = RoundedCornerShape(24.dp),
        colors = CardDefaults.cardColors(containerColor = Color.Transparent),
        border = BorderStroke(
            1.3.dp,
            Brush.linearGradient(
                colors = listOf(
                    Color.White.copy(alpha = 0.50f),
                    WalletSkyAccent.copy(alpha = 0.35f),
                    Color.White.copy(alpha = 0.10f)
                )
            )
        ),
        elevation = CardDefaults.cardElevation(defaultElevation = 10.dp)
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

                // Holographic diagonal light shimmer sweep
                val sweepCenter = w * shimmerOffset
                drawRect(
                    brush = Brush.linearGradient(
                        colors = listOf(
                            Color.Transparent,
                            Color.White.copy(alpha = 0.14f),
                            Color.Transparent
                        ),
                        start = Offset(sweepCenter - 90.dp.toPx(), 0f),
                        end = Offset(sweepCenter + 90.dp.toPx(), h)
                    )
                )

                // Flowing background wave curve
                val wavePath = Path().apply {
                    moveTo(0f, h * 0.74f)
                    var x = 0f
                    while (x <= w) {
                        val y = h * 0.74f + sin((x / w) * 2.5f * PI + phase).toFloat() * (h * 0.08f)
                        lineTo(x, y)
                        x += 12f
                    }
                    lineTo(w, h)
                    lineTo(0f, h)
                    close()
                }
                drawPath(
                    path = wavePath,
                    color = WalletSkyAccent.copy(alpha = 0.16f)
                )

                // True 3D projected motion object on the right side
                val centerX = w * 0.81f
                val centerY = h * 0.48f
                val center = Offset(centerX, centerY)

                when {
                    isOtpSent || activeScene == 0 -> {
                        // Rotating 3D Cube Vault + inner glowing core
                        val verts = listOf(
                            Vec3(-0.75f, -0.75f, -0.75f),
                            Vec3(0.75f, -0.75f, -0.75f),
                            Vec3(0.75f, 0.75f, -0.75f),
                            Vec3(-0.75f, 0.75f, -0.75f),
                            Vec3(-0.75f, -0.75f, 0.75f),
                            Vec3(0.75f, -0.75f, 0.75f),
                            Vec3(0.75f, 0.75f, 0.75f),
                            Vec3(-0.75f, 0.75f, 0.75f)
                        )
                        val edges = listOf(
                            0 to 1, 1 to 2, 2 to 3, 3 to 0,
                            4 to 5, 5 to 6, 6 to 7, 7 to 4,
                            0 to 4, 1 to 5, 2 to 6, 3 to 7
                        )
                        drawCircle(
                            brush = Brush.radialGradient(
                                colors = listOf(
                                    WalletSkyAccent.copy(alpha = 0.36f),
                                    Color.Transparent
                                ),
                                center = center,
                                radius = 44.dp.toPx() * pulse
                            ),
                            radius = 44.dp.toPx() * pulse,
                            center = center
                        )
                        val projected = verts.map { v ->
                            val r = rotateVec3(v, phase * 0.65f, phase, phase * 0.3f)
                            projectVec3(r, center, scale = 30.dp.toPx())
                        }
                        edges.forEach { (a, b) ->
                            drawLine(
                                color = Color.White.copy(alpha = 0.82f),
                                start = projected[a],
                                end = projected[b],
                                strokeWidth = 1.8.dp.toPx(),
                                cap = StrokeCap.Round
                            )
                        }
                        drawCircle(
                            color = GpGreenAccent,
                            radius = 7.dp.toPx() * pulse,
                            center = center
                        )
                    }
                    activeScene == 1 -> {
                        // 3D Orbital Transfer Arc between two glowing spheres
                        val startPt = Offset(w * 0.68f, h * 0.62f)
                        val endPt = Offset(w * 0.90f, h * 0.32f)
                        drawLine(
                            color = Color.White.copy(alpha = 0.34f),
                            start = startPt,
                            end = endPt,
                            strokeWidth = 2.dp.toPx(),
                            cap = StrokeCap.Round
                        )
                        drawCircle(
                            brush = Brush.radialGradient(
                                colors = listOf(Color.White, GpOrangeAccent),
                                center = Offset(startPt.x - 3.dp.toPx(), startPt.y - 3.dp.toPx()),
                                radius = 12.dp.toPx()
                            ),
                            radius = 10.dp.toPx(),
                            center = startPt
                        )
                        drawCircle(
                            brush = Brush.radialGradient(
                                colors = listOf(Color.White, GpGreenAccent),
                                center = Offset(endPt.x - 3.dp.toPx(), endPt.y - 3.dp.toPx()),
                                radius = 12.dp.toPx()
                            ),
                            radius = 10.dp.toPx(),
                            center = endPt
                        )
                        val orbX = startPt.x + (endPt.x - startPt.x) * travel
                        val orbY = startPt.y + (endPt.y - startPt.y) * travel - sin(travel * PI).toFloat() * 22.dp.toPx()
                        drawCircle(
                            color = Color.White,
                            radius = 6.dp.toPx(),
                            center = Offset(orbX, orbY)
                        )
                    }
                    else -> {
                        // 3D Gyroscope Rings + Orbiting 5G Nodes
                        val ringPoints = 24
                        for (ringIdx in 0..1) {
                            val ringPath = Path()
                            for (i in 0..ringPoints) {
                                val angle = (i.toFloat() / ringPoints) * (2f * PI).toFloat()
                                val raw = Vec3(cos(angle), sin(angle), 0f)
                                val rot = if (ringIdx == 0) {
                                    rotateVec3(raw, 0.9f, phase, 0.2f)
                                } else {
                                    rotateVec3(raw, -0.7f, -phase * 0.8f, 1.1f)
                                }
                                val pt = projectVec3(rot, center, scale = 34.dp.toPx())
                                if (i == 0) ringPath.moveTo(pt.x, pt.y) else ringPath.lineTo(pt.x, pt.y)
                            }
                            drawPath(
                                path = ringPath,
                                color = if (ringIdx == 0) Color.White.copy(alpha = 0.72f) else WalletSkyAccent.copy(alpha = 0.72f),
                                style = Stroke(width = 2.dp.toPx())
                            )
                        }
                        val satRaw = Vec3(cos(phase * 1.5f), sin(phase * 1.5f), 0f)
                        val satRot = rotateVec3(satRaw, 0.9f, phase, 0.2f)
                        val satPt = projectVec3(satRot, center, scale = 34.dp.toPx())
                        drawCircle(
                            color = GpGreenAccent,
                            radius = 5.5.dp.toPx(),
                            center = satPt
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
                        color = Color.White.copy(alpha = 0.16f),
                        border = BorderStroke(0.8.dp, Color.White.copy(alpha = 0.28f))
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
                                text = if (isOtpSent) "3D OTP VAULT" else "3D WALLET REEL  |  TILT",
                                style = MaterialTheme.typography.labelSmall.copy(fontWeight = FontWeight.Bold),
                                color = Color.White
                            )
                        }
                    }

                    if (!isOtpSent) {
                        Surface(
                            shape = CircleShape,
                            color = Color.White.copy(alpha = 0.18f),
                            border = BorderStroke(1.dp, Color.White.copy(alpha = 0.32f)),
                            modifier = Modifier
                                .size(32.dp)
                                .clip(CircleShape)
                                .clickable { isPlaying = !isPlaying }
                        ) {
                            Box(contentAlignment = Alignment.Center) {
                                Icon(
                                    imageVector = if (isPlaying) Icons.Rounded.Pause else Icons.Rounded.PlayArrow,
                                    contentDescription = if (isPlaying) "Pause animation" else "Play animation",
                                    tint = Color.White,
                                    modifier = Modifier.size(17.dp)
                                )
                            }
                        }
                    }
                }

                Box(modifier = Modifier.fillMaxWidth(0.66f)) {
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
                                .height(3.5.dp)
                                .clip(RoundedCornerShape(2.dp))
                                .background(Color.White.copy(alpha = 0.22f))
                        ) {
                            Box(
                                modifier = Modifier
                                    .fillMaxWidth(segmentFill)
                                    .height(3.5.dp)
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
 * 1. GP Branded Header with 3D Rotating Brand Coin & Language Switch Toggle Button (EN / BN)
 */
@Composable
fun GpBrandHeader(
    currentLanguage: String,
    phase: Float = 0f,
    onLanguageToggle: (String) -> Unit,
    modifier: Modifier = Modifier
) {
    Row(
        modifier = modifier.fillMaxWidth(),
        horizontalArrangement = Arrangement.SpaceBetween,
        verticalAlignment = Alignment.CenterVertically
    ) {
        Row(
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            // 3D Glossy Rotating GP Brand Emblem
            Surface(
                shape = CircleShape,
                color = Color.Transparent,
                shadowElevation = 6.dp,
                border = BorderStroke(1.5.dp, Color.White.copy(alpha = 0.7f)),
                modifier = Modifier
                    .size(44.dp)
                    .graphicsLayer {
                        rotationY = sin(phase * 2f) * 18f
                        rotationX = cos(phase * 2f) * 8f
                        cameraDistance = 12f * density
                    }
            ) {
                Canvas(modifier = Modifier.fillMaxSize()) {
                    val radius = size.minDimension / 2f
                    drawCircle(
                        brush = Brush.radialGradient(
                            colors = listOf(Color(0xFF6AD4FF), GpCyanLight, WalletBlueElectric, GpCyanDark),
                            center = Offset(size.width * 0.3f, size.height * 0.25f),
                            radius = radius * 1.4f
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
            }

            Column {
                Row(
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(6.dp)
                ) {
                    Text(
                        text = "myGP",
                        style = MaterialTheme.typography.titleLarge.copy(
                            fontWeight = FontWeight.ExtraBold,
                            color = MaterialTheme.colorScheme.primary
                        )
                    )
                    Surface(
                        shape = RoundedCornerShape(6.dp),
                        color = MaterialTheme.colorScheme.primaryContainer
                    ) {
                        Row(
                            modifier = Modifier.padding(horizontal = 6.dp, vertical = 2.dp),
                            verticalAlignment = Alignment.CenterVertically,
                            horizontalArrangement = Arrangement.spacedBy(3.dp)
                        ) {
                            Icon(
                                imageVector = Icons.Rounded.Shield,
                                contentDescription = null,
                                tint = MaterialTheme.colorScheme.primary,
                                modifier = Modifier.size(10.dp)
                            )
                            Text(
                                text = "3D LOCK",
                                style = MaterialTheme.typography.labelSmall.copy(
                                    fontSize = 9.sp,
                                    fontWeight = FontWeight.ExtraBold
                                ),
                                color = MaterialTheme.colorScheme.primary
                            )
                        }
                    }
                }
                Text(
                    text = "Grameenphone Digital Wallet",
                    style = MaterialTheme.typography.labelMedium.copy(
                        color = MaterialTheme.colorScheme.onSurfaceVariant
                    )
                )
            }
        }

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
        color = MaterialTheme.colorScheme.surface.copy(alpha = 0.88f),
        border = BorderStroke(1.dp, MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.8f)),
        shadowElevation = 2.dp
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
                        modifier = Modifier.padding(horizontal = 13.dp, vertical = 6.dp),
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
        drawRect(
            color = Color(0xFF006A4E),
            size = size
        )
        val radius = height * 0.28f
        val center = Offset(width * 0.45f, height * 0.5f)
        drawCircle(
            color = Color(0xFFF42A41),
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
        shape = RoundedCornerShape(16.dp)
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
                    shape = RoundedCornerShape(16.dp),
                    color = MaterialTheme.colorScheme.surface,
                    border = BorderStroke(
                        width = if (isFocused) 2.dp else 1.dp,
                        color = if (isFocused) MaterialTheme.colorScheme.primary else MaterialTheme.colorScheme.outlineVariant
                    ),
                    shadowElevation = if (isFocused) 5.dp else 1.dp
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
 * 4. 3D Glossy Gradient Action Button with Shimmer Sweep
 */
@Composable
fun GradientActionButton(
    text: String,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    shimmerOffset: Float = 0.5f,
    enabled: Boolean = true,
    isLoading: Boolean = false
) {
    val gradientBrush = Brush.horizontalGradient(
        colors = listOf(
            WalletBlueElectric,
            GpCyanLight,
            WalletNavyMid
        )
    )

    Surface(
        modifier = modifier
            .fillMaxWidth()
            .height(54.dp)
            .clip(RoundedCornerShape(16.dp))
            .clickable(enabled = enabled && !isLoading, onClick = onClick),
        shape = RoundedCornerShape(16.dp),
        color = Color.Transparent,
        border = if (enabled) {
            BorderStroke(
                1.dp,
                Brush.linearGradient(
                    colors = listOf(
                        Color.White.copy(alpha = 0.55f),
                        Color.White.copy(alpha = 0.12f)
                    )
                )
            )
        } else {
            null
        },
        shadowElevation = if (enabled) 6.dp else 0.dp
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
            if (enabled && !isLoading) {
                Canvas(modifier = Modifier.fillMaxSize()) {
                    val sweepCenter = size.width * shimmerOffset
                    drawRect(
                        brush = Brush.linearGradient(
                            colors = listOf(
                                Color.Transparent,
                                Color.White.copy(alpha = 0.22f),
                                Color.Transparent
                            ),
                            start = Offset(sweepCenter - 70.dp.toPx(), 0f),
                            end = Offset(sweepCenter + 70.dp.toPx(), size.height)
                        )
                    )
                    drawRoundRect(
                        brush = Brush.verticalGradient(
                            colors = listOf(Color.White.copy(alpha = 0.24f), Color.Transparent)
                        ),
                        topLeft = Offset(0f, 0f),
                        size = Size(size.width, size.height * 0.45f),
                        cornerRadius = CornerRadius(16.dp.toPx(), 16.dp.toPx())
                    )
                }
            }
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
 * 5. Biometric Face / Fingerprint Authentication Options Row with 3D Badges
 */
@Composable
fun BiometricAuthRow(
    phase: Float = 0f,
    onBiometricClick: (String) -> Unit,
    modifier: Modifier = Modifier
) {
    Column(
        modifier = modifier.fillMaxWidth(),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.spacedBy(14.dp)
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
                text = "  Or 3D Biometric Unlock  ",
                style = MaterialTheme.typography.labelMedium.copy(
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                    fontWeight = FontWeight.SemiBold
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
            OutlinedCard(
                onClick = { onBiometricClick("Fingerprint") },
                modifier = Modifier
                    .weight(1f)
                    .graphicsLayer {
                        rotationY = sin(phase * 2f) * 3f
                        cameraDistance = 12f * density
                    },
                shape = RoundedCornerShape(18.dp),
                colors = CardDefaults.outlinedCardColors(
                    containerColor = MaterialTheme.colorScheme.surface.copy(alpha = 0.92f)
                ),
                border = BorderStroke(1.dp, WalletBlueElectric.copy(alpha = 0.28f))
            ) {
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(vertical = 10.dp, horizontal = 12.dp),
                    horizontalArrangement = Arrangement.Center,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    WalletIconBadge(
                        icon = Icons.Rounded.Fingerprint,
                        tint = WalletBlueElectric,
                        sizeDp = 34
                    )
                    Spacer(modifier = Modifier.width(8.dp))
                    Text(
                        text = "Fingerprint",
                        style = MaterialTheme.typography.labelLarge.copy(
                            fontWeight = FontWeight.Bold,
                            color = MaterialTheme.colorScheme.onSurface
                        )
                    )
                }
            }

            OutlinedCard(
                onClick = { onBiometricClick("Face ID") },
                modifier = Modifier
                    .weight(1f)
                    .graphicsLayer {
                        rotationY = -sin(phase * 2f) * 3f
                        cameraDistance = 12f * density
                    },
                shape = RoundedCornerShape(18.dp),
                colors = CardDefaults.outlinedCardColors(
                    containerColor = MaterialTheme.colorScheme.surface.copy(alpha = 0.92f)
                ),
                border = BorderStroke(1.dp, GpGreenAccent.copy(alpha = 0.30f))
            ) {
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(vertical = 10.dp, horizontal = 12.dp),
                    horizontalArrangement = Arrangement.Center,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    WalletIconBadge(
                        icon = Icons.Rounded.Face,
                        tint = GpGreenAccent,
                        sizeDp = 34
                    )
                    Spacer(modifier = Modifier.width(8.dp))
                    Text(
                        text = "Face ID",
                        style = MaterialTheme.typography.labelLarge.copy(
                            fontWeight = FontWeight.Bold,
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
