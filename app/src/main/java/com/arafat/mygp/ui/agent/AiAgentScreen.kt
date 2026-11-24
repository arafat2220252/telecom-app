package com.arafat.mygp.ui.agent

import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.core.LinearEasing
import androidx.compose.animation.core.RepeatMode
import androidx.compose.animation.core.animateFloat
import androidx.compose.animation.core.infiniteRepeatable
import androidx.compose.animation.core.rememberInfiniteTransition
import androidx.compose.animation.core.tween
import androidx.compose.animation.fadeIn
import androidx.compose.animation.slideInVertically
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.lazy.rememberLazyListState
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.KeyboardActions
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.rounded.Send
import androidx.compose.material.icons.rounded.AutoAwesome
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateListOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.unit.dp
import com.arafat.mygp.ui.components.WalletGradientCard
import com.arafat.mygp.ui.components.WalletIconBadge
import com.arafat.mygp.ui.components.WalletTopBar
import com.arafat.mygp.ui.home.HomeUiState
import com.arafat.mygp.ui.theme.GpCyanPrimary
import com.arafat.mygp.ui.theme.GpGreenAccent
import com.arafat.mygp.ui.theme.WalletBlueElectric
import com.arafat.mygp.ui.theme.WalletNavyDeep
import com.arafat.mygp.ui.theme.WalletNavyMid
import com.arafat.mygp.ui.theme.WalletPurpleAccent
import com.arafat.mygp.ui.theme.WalletSkyAccent
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import java.util.Locale
import kotlin.math.PI
import kotlin.math.cos
import kotlin.math.sin
import kotlin.time.Duration.Companion.milliseconds

enum class AiQuickActionType {
    RECHARGE,
    FLASH_DEAL,
    GIFT_PACK,
    FLEXIPLAN,
    GP_POINTS,
    EMERGENCY,
    PROFILE_SETUP
}

data class AiChatMessage(
    val id: String,
    val text: String,
    val isUser: Boolean,
    val actionLabel: String? = null,
    val actionType: AiQuickActionType? = null
)

@Composable
fun AiAgentScreen(
    uiState: HomeUiState,
    onNavigateAction: (AiQuickActionType) -> Unit,
    onBack: () -> Unit,
    modifier: Modifier = Modifier
) {
    val firstName = remember(uiState.user.name) { uiState.user.name.substringBefore(" ") }
    val messages = remember {
        mutableStateListOf(
            AiChatMessage(
                id = "welcome",
                text = "Hi $firstName! I am your MyGP AI Agent. Ask me about your wallet balance, best 5G data deals, sending gifts, GP Points, or profile setup.",
                isUser = false,
                actionLabel = if (!uiState.user.profileCompleted) "Complete Profile (+100 pts)" else "Top Up Wallet",
                actionType = if (!uiState.user.profileCompleted) AiQuickActionType.PROFILE_SETUP else AiQuickActionType.RECHARGE
            )
        )
    }
    var promptInput by remember { mutableStateOf("") }
    var isThinking by remember { mutableStateOf(false) }
    val listState = rememberLazyListState()
    val coroutineScope = rememberCoroutineScope()

    val quickPrompts = listOf(
        "Check my balance",
        "Best 5G data deal",
        "Send a gift pack",
        "How to use GP Points",
        "Emergency loan",
        "Profile setup"
    )

    val orbTransition = rememberInfiniteTransition(label = "aiOrbTransition")
    val orbPhase by orbTransition.animateFloat(
        initialValue = 0f,
        targetValue = (2f * PI).toFloat(),
        animationSpec = infiniteRepeatable(
            animation = tween(durationMillis = 4200, easing = LinearEasing),
            repeatMode = RepeatMode.Restart
        ),
        label = "orbPhase"
    )

    LaunchedEffect(messages.size, isThinking) {
        if (messages.isNotEmpty()) {
            listState.animateScrollToItem(messages.lastIndex)
        }
    }

    fun submitQuery(rawQuery: String) {
        val query = rawQuery.trim()
        if (query.isEmpty() || isThinking) return
        promptInput = ""
        messages.add(
            AiChatMessage(
                id = "u_${System.currentTimeMillis()}",
                text = query,
                isUser = true
            )
        )
        isThinking = true
        coroutineScope.launch {
            delay(550.milliseconds)
            val reply = buildAiReply(query, uiState)
            isThinking = false
            messages.add(reply)
        }
    }

    Scaffold(
        modifier = modifier.fillMaxSize(),
        containerColor = MaterialTheme.colorScheme.background,
        topBar = {
            WalletTopBar(
                title = "MyGP AI Agent",
                subtitle = "Smart 24/7 wallet & plan assistant",
                onBack = onBack
            )
        },
        bottomBar = {
            Surface(
                color = MaterialTheme.colorScheme.surface,
                shadowElevation = 8.dp,
                border = BorderStroke(0.8.dp, MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.6f)),
                modifier = Modifier
                    .fillMaxWidth()
                    .navigationBarsPadding()
                    .imePadding()
            ) {
                Column(modifier = Modifier.padding(horizontal = 14.dp, vertical = 10.dp)) {
                    Row(
                        modifier = Modifier
                            .fillMaxWidth()
                            .horizontalScroll(rememberScrollState()),
                        horizontalArrangement = Arrangement.spacedBy(8.dp)
                    ) {
                        quickPrompts.forEach { chip ->
                            Surface(
                                shape = RoundedCornerShape(14.dp),
                                color = MaterialTheme.colorScheme.primaryContainer.copy(alpha = 0.7f),
                                border = BorderStroke(0.8.dp, MaterialTheme.colorScheme.primary.copy(alpha = 0.25f)),
                                modifier = Modifier
                                    .clip(RoundedCornerShape(14.dp))
                                    .clickable { submitQuery(chip) }
                            ) {
                                Text(
                                    text = chip,
                                    style = MaterialTheme.typography.labelMedium.copy(fontWeight = FontWeight.SemiBold),
                                    color = MaterialTheme.colorScheme.primary,
                                    modifier = Modifier.padding(horizontal = 12.dp, vertical = 6.dp)
                                )
                            }
                        }
                    }

                    Spacer(modifier = Modifier.height(10.dp))

                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(8.dp)
                    ) {
                        OutlinedTextField(
                            value = promptInput,
                            onValueChange = { promptInput = it },
                            placeholder = { Text("Ask AI about packs, balance, gifts...") },
                            singleLine = true,
                            shape = RoundedCornerShape(16.dp),
                            keyboardOptions = KeyboardOptions(imeAction = ImeAction.Send),
                            keyboardActions = KeyboardActions(onSend = { submitQuery(promptInput) }),
                            modifier = Modifier.weight(1f)
                        )
                        Surface(
                            shape = CircleShape,
                            color = if (promptInput.isNotBlank() && !isThinking) WalletBlueElectric else MaterialTheme.colorScheme.surfaceVariant,
                            shadowElevation = 4.dp,
                            modifier = Modifier
                                .size(50.dp)
                                .clip(CircleShape)
                                .clickable(enabled = promptInput.isNotBlank() && !isThinking) {
                                    submitQuery(promptInput)
                                }
                        ) {
                            Box(contentAlignment = Alignment.Center) {
                                Icon(
                                    imageVector = Icons.AutoMirrored.Rounded.Send,
                                    contentDescription = "Send prompt",
                                    tint = if (promptInput.isNotBlank() && !isThinking) Color.White else MaterialTheme.colorScheme.onSurfaceVariant,
                                    modifier = Modifier.size(20.dp)
                                )
                            }
                        }
                    }
                }
            }
        }
    ) { innerPadding ->
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(innerPadding)
                .padding(horizontal = 16.dp)
        ) {
            WalletGradientCard(
                colors = listOf(WalletNavyDeep, WalletPurpleAccent, WalletBlueElectric)
            ) {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Box(
                        modifier = Modifier.size(58.dp),
                        contentAlignment = Alignment.Center
                    ) {
                        Canvas(modifier = Modifier.fillMaxSize()) {
                            val center = Offset(size.width / 2f, size.height / 2f)
                            val radius = size.minDimension / 2f
                            drawCircle(
                                brush = Brush.radialGradient(
                                    colors = listOf(Color.White.copy(alpha = 0.42f), WalletSkyAccent.copy(alpha = 0.2f), Color.Transparent),
                                    center = center,
                                    radius = radius
                                ),
                                radius = radius
                            )
                            drawCircle(
                                color = Color.White.copy(alpha = 0.55f),
                                radius = radius * 0.82f,
                                style = Stroke(width = 1.6.dp.toPx())
                            )
                            val dotX = center.x + cos(orbPhase) * (radius * 0.82f)
                            val dotY = center.y + sin(orbPhase) * (radius * 0.82f)
                            drawCircle(
                                color = GpGreenAccent,
                                radius = 4.dp.toPx(),
                                center = Offset(dotX, dotY)
                            )
                        }
                        WalletIconBadge(
                            icon = Icons.Rounded.AutoAwesome,
                            tint = Color.White,
                            sizeDp = 38
                        )
                    }

                    Spacer(modifier = Modifier.width(12.dp))

                    Column(modifier = Modifier.weight(1f)) {
                        Text(
                            text = "MYGP AI ASSISTANT",
                            style = MaterialTheme.typography.labelSmall.copy(fontWeight = FontWeight.ExtraBold),
                            color = Color.White.copy(alpha = 0.8f)
                        )
                        Text(
                            text = String.format(
                                Locale.US,
                                "Tk %.2f  |  %.1f GB  |  %d pts",
                                uiState.balanceInfo.mainBalanceBdt,
                                uiState.balanceInfo.internetVolumeMb / 1024.0,
                                uiState.user.gpPoints
                            ),
                            style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold),
                            color = Color.White
                        )
                    }
                }
            }

            Spacer(modifier = Modifier.height(12.dp))

            LazyColumn(
                state = listState,
                modifier = Modifier
                    .fillMaxWidth()
                    .weight(1f),
                verticalArrangement = Arrangement.spacedBy(10.dp),
                contentPadding = PaddingValues(bottom = 12.dp)
            ) {
                items(messages, key = { it.id }) { msg ->
                    AnimatedVisibility(
                        visible = true,
                        enter = fadeIn(tween(240)) + slideInVertically { it / 3 }
                    ) {
                        AiChatBubble(
                            message = msg,
                            onActionClick = { actionType -> onNavigateAction(actionType) }
                        )
                    }
                }
                if (isThinking) {
                    item {
                        AiTypingIndicator(phase = orbPhase)
                    }
                }
            }
        }
    }
}

@Composable
private fun AiChatBubble(
    message: AiChatMessage,
    onActionClick: (AiQuickActionType) -> Unit
) {
    Row(
        modifier = Modifier.fillMaxWidth(),
        horizontalArrangement = if (message.isUser) Arrangement.End else Arrangement.Start
    ) {
        Surface(
            shape = RoundedCornerShape(
                topStart = 20.dp,
                topEnd = 20.dp,
                bottomStart = if (message.isUser) 20.dp else 6.dp,
                bottomEnd = if (message.isUser) 6.dp else 20.dp
            ),
            color = if (message.isUser) WalletBlueElectric else MaterialTheme.colorScheme.surface,
            border = if (message.isUser) {
                null
            } else {
                BorderStroke(1.dp, MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.7f))
            },
            shadowElevation = 2.dp,
            modifier = Modifier.widthIn(max = 310.dp)
        ) {
            Column(modifier = Modifier.padding(14.dp)) {
                Text(
                    text = message.text,
                    style = MaterialTheme.typography.bodyMedium,
                    color = if (message.isUser) Color.White else MaterialTheme.colorScheme.onSurface
                )

                val label = message.actionLabel
                val type = message.actionType
                if (!message.isUser && label != null && type != null) {
                    Spacer(modifier = Modifier.height(10.dp))
                    Button(
                        onClick = { onActionClick(type) },
                        shape = RoundedCornerShape(12.dp),
                        colors = ButtonDefaults.buttonColors(
                            containerColor = WalletNavyMid,
                            contentColor = Color.White
                        ),
                        contentPadding = PaddingValues(horizontal = 12.dp, vertical = 6.dp)
                    ) {
                        Text(
                            text = label,
                            style = MaterialTheme.typography.labelMedium.copy(fontWeight = FontWeight.Bold)
                        )
                    }
                }
            }
        }
    }
}

@Composable
private fun AiTypingIndicator(phase: Float) {
    Surface(
        shape = RoundedCornerShape(18.dp),
        color = MaterialTheme.colorScheme.surface,
        border = BorderStroke(1.dp, MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.6f))
    ) {
        Row(
            modifier = Modifier.padding(horizontal = 14.dp, vertical = 10.dp),
            horizontalArrangement = Arrangement.spacedBy(6.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            for (i in 0..2) {
                val lift = (sin(phase * 3f + i * 1.1f) * 3f).dp
                Box(
                    modifier = Modifier
                        .offset(y = lift)
                        .size(7.dp)
                        .clip(CircleShape)
                        .background(GpCyanPrimary)
                )
            }
            Spacer(modifier = Modifier.width(4.dp))
            Text(
                text = "AI thinking...",
                style = MaterialTheme.typography.labelSmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant
            )
        }
    }
}

private fun buildAiReply(query: String, state: HomeUiState): AiChatMessage {
    val lower = query.lowercase(Locale.US)
    val id = "ai_${System.currentTimeMillis()}"
    val bal = state.balanceInfo

    return when {
        lower.contains("balance") || lower.contains("tk") || lower.contains("money") -> {
            AiChatMessage(
                id = id,
                text = String.format(
                    Locale.US,
                    "Your main balance is Tk %.2f (%s). You have %.1f GB data, %d voice mins, and %d SMS left. Emergency due is Tk %.0f.",
                    bal.mainBalanceBdt,
                    bal.mainBalanceExpiry,
                    bal.internetVolumeMb / 1024.0,
                    bal.minutesRemaining,
                    bal.smsRemaining,
                    bal.emergencyBalanceBdt
                ),
                isUser = false,
                actionLabel = "Top Up Wallet",
                actionType = AiQuickActionType.RECHARGE
            )
        }
        lower.contains("deal") || lower.contains("5g") || lower.contains("data") || lower.contains("pack") || lower.contains("internet") -> {
            AiChatMessage(
                id = id,
                text = "Today's top recommendation is the 50 GB Flash Deal Pack (15 Days) for Tk 299 instead of Tk 499 (40% off) plus 100 bonus GP Points!",
                isUser = false,
                actionLabel = "Grab 50 GB Deal",
                actionType = AiQuickActionType.FLASH_DEAL
            )
        }
        lower.contains("gift") || lower.contains("friend") || lower.contains("share") -> {
            AiChatMessage(
                id = id,
                text = "You can send any internet, minute, or combo pack as a gift with a personal note, or build a custom Flexiplan gift for any GP number.",
                isUser = false,
                actionLabel = "Open Gift Store",
                actionType = AiQuickActionType.GIFT_PACK
            )
        }
        lower.contains("point") || lower.contains("reward") || lower.contains("star") -> {
            AiChatMessage(
                id = id,
                text = "You have ${state.user.gpPoints} GP Points (${state.user.starStatus}). You can redeem 450 points for 1 GB Free Data or unlock Platinum Star perks!",
                isUser = false,
                actionLabel = "Redeem GP Points",
                actionType = AiQuickActionType.GP_POINTS
            )
        }
        lower.contains("loan") || lower.contains("emergency") -> {
            AiChatMessage(
                id = id,
                text = String.format(
                    Locale.US,
                    "Your current emergency balance due is Tk %.0f out of Tk 100 limit. You can claim instant Tk 20 - Tk 50 emergency credit anytime.",
                    bal.emergencyBalanceBdt
                ),
                isUser = false,
                actionLabel = "Open Emergency Balance",
                actionType = AiQuickActionType.EMERGENCY
            )
        }
        lower.contains("profile") || lower.contains("setup") || lower.contains("email") || lower.contains("account") -> {
            val status = if (state.user.profileCompleted) "100% completed" else "pending email & auto-pay setup (earn +100 GP Points)"
            AiChatMessage(
                id = id,
                text = "Your profile for ${state.user.name} (${state.user.phoneNumber}) is currently $status. Customize your avatar theme, email, and Auto-Pay in Profile Setup.",
                isUser = false,
                actionLabel = "Open Profile Setup",
                actionType = AiQuickActionType.PROFILE_SETUP
            )
        }
        lower.contains("flexi") || lower.contains("custom") -> {
            AiChatMessage(
                id = id,
                text = "Flexiplan lets you pick exact MB/GB, voice minutes, SMS, and validity days for yourself or as a gift.",
                isUser = false,
                actionLabel = "Launch Flexiplan",
                actionType = AiQuickActionType.FLEXIPLAN
            )
        }
        else -> {
            AiChatMessage(
                id = id,
                text = String.format(
                    Locale.US,
                    "I checked your wallet (Tk %.2f, %.1f GB left). Try asking about '5G data deal', 'gift pack', 'GP Points', or 'profile setup'.",
                    bal.mainBalanceBdt,
                    bal.internetVolumeMb / 1024.0
                ),
                isUser = false,
                actionLabel = "Explore Flexiplan",
                actionType = AiQuickActionType.FLEXIPLAN
            )
        }
    }
}
