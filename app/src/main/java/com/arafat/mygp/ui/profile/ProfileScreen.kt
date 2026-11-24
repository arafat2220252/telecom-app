package com.arafat.mygp.ui.profile

import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.animateColorAsState
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.tween
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.rounded.Logout
import androidx.compose.material.icons.rounded.Add
import androidx.compose.material.icons.rounded.Check
import androidx.compose.material.icons.rounded.CheckCircle
import androidx.compose.material.icons.rounded.Delete
import androidx.compose.material.icons.rounded.ManageAccounts
import androidx.compose.material.icons.rounded.Star
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.FilterChip
import androidx.compose.material3.FilterChipDefaults
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Surface
import androidx.compose.material3.Switch
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.unit.dp
import com.arafat.mygp.data.model.User
import com.arafat.mygp.ui.components.WalletGradientCard
import com.arafat.mygp.ui.components.WalletIconBadge
import com.arafat.mygp.ui.components.WalletSurfaceCard
import com.arafat.mygp.ui.components.WalletTopBar
import com.arafat.mygp.ui.theme.GpCyanPrimary
import com.arafat.mygp.ui.theme.GpGreenAccent
import com.arafat.mygp.ui.theme.GpOrangeAccent
import com.arafat.mygp.ui.theme.WalletBlueElectric
import com.arafat.mygp.ui.theme.WalletGoldAccent
import com.arafat.mygp.ui.theme.WalletNavyDeep
import com.arafat.mygp.ui.theme.WalletNavyMid
import com.arafat.mygp.ui.theme.WalletPurpleAccent

@Composable
fun ProfileScreen(
    user: User,
    fnfNumbers: List<String>,
    onAddFnf: (String) -> Result<String>,
    onRemoveFnf: (String) -> Unit,
    onLogout: () -> Unit,
    onBack: () -> Unit,
    modifier: Modifier = Modifier,
    onSaveProfileSetup: (String, String, String, Int, Boolean) -> Result<String> = { _, _, _, _, _ -> Result.success("Saved") }
) {
    var newFnfInput by remember { mutableStateOf("") }
    var statusText by remember { mutableStateOf<String?>(null) }

    var nameInput by remember(user.name) { mutableStateOf(user.name) }
    var emailInput by remember(user.email) { mutableStateOf(user.email) }
    var userTypeInput by remember(user.userType) { mutableStateOf(user.userType) }
    var avatarColorIndex by remember(user.avatarColorIndex) { mutableIntStateOf(user.avatarColorIndex) }
    var autoPayEnabled by remember(user.autoPayEnabled) { mutableStateOf(user.autoPayEnabled) }
    var setupMessage by remember { mutableStateOf<String?>(null) }
    var setupIsError by remember { mutableStateOf(false) }

    val avatarPalette = listOf(
        WalletBlueElectric,
        GpGreenAccent,
        WalletPurpleAccent,
        GpOrangeAccent
    )
    val activeAvatarColor by animateColorAsState(
        targetValue = avatarPalette[avatarColorIndex.coerceIn(0, avatarPalette.lastIndex)],
        animationSpec = tween(durationMillis = 350),
        label = "avatarColor"
    )

    val completedSteps = listOf(
        nameInput.trim().length >= 2,
        user.phoneNumber.isNotBlank(),
        emailInput.trim().contains("@"),
        autoPayEnabled || user.profileCompleted
    ).count { it }
    val completionProgress by animateFloatAsState(
        targetValue = (completedSteps / 4f).coerceIn(0.25f, 1f),
        animationSpec = tween(durationMillis = 500),
        label = "profileCompletion"
    )
    val completionPercent = (completionProgress * 100).toInt()

    Scaffold(
        modifier = modifier.fillMaxSize(),
        containerColor = MaterialTheme.colorScheme.background,
        topBar = {
            WalletTopBar(
                title = "Profile & Setup",
                subtitle = "Personalize wallet, SIM & F&F contacts",
                onBack = onBack
            )
        }
    ) { innerPadding ->
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(innerPadding)
                .navigationBarsPadding()
                .verticalScroll(rememberScrollState())
                .padding(horizontal = 16.dp, vertical = 8.dp)
        ) {
            WalletGradientCard(
                colors = listOf(WalletNavyDeep, WalletNavyMid, activeAvatarColor)
            ) {
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Surface(
                        shape = CircleShape,
                        color = Color.Transparent,
                        border = BorderStroke(2.dp, Color.White.copy(alpha = 0.75f)),
                        modifier = Modifier.size(62.dp)
                    ) {
                        Box(
                            modifier = Modifier
                                .fillMaxSize()
                                .background(
                                    Brush.linearGradient(
                                        colors = listOf(activeAvatarColor, Color.White.copy(alpha = 0.28f))
                                    )
                                ),
                            contentAlignment = Alignment.Center
                        ) {
                            Text(
                                text = nameInput.trim().take(2).ifEmpty { "GP" }.uppercase(),
                                style = MaterialTheme.typography.titleLarge.copy(fontWeight = FontWeight.ExtraBold),
                                color = Color.White
                            )
                        }
                    }
                    Spacer(modifier = Modifier.width(14.dp))
                    Column {
                        Text(
                            text = user.name,
                            style = MaterialTheme.typography.titleLarge.copy(fontWeight = FontWeight.Bold),
                            color = Color.White
                        )
                        Text(
                            text = "${user.phoneNumber}  |  ${user.userType}",
                            style = MaterialTheme.typography.bodyMedium,
                            color = Color.White.copy(alpha = 0.88f)
                        )
                        Spacer(modifier = Modifier.height(6.dp))
                        Surface(
                            shape = RoundedCornerShape(10.dp),
                            color = Color.White.copy(alpha = 0.16f)
                        ) {
                            Row(
                                modifier = Modifier.padding(horizontal = 8.dp, vertical = 3.dp),
                                verticalAlignment = Alignment.CenterVertically
                            ) {
                                Icon(
                                    imageVector = Icons.Rounded.Star,
                                    contentDescription = null,
                                    tint = WalletGoldAccent,
                                    modifier = Modifier.size(14.dp)
                                )
                                Spacer(modifier = Modifier.width(4.dp))
                                Text(
                                    text = "${user.starStatus}  |  ${user.gpPoints} pts",
                                    style = MaterialTheme.typography.labelSmall.copy(fontWeight = FontWeight.Bold),
                                    color = Color.White
                                )
                            }
                        }
                    }
                }
            }

            Spacer(modifier = Modifier.height(18.dp))

            // Profile Setup Section
            WalletSurfaceCard(
                borderColor = activeAvatarColor.copy(alpha = 0.35f)
            ) {
                Column(modifier = Modifier.padding(16.dp)) {
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Row(verticalAlignment = Alignment.CenterVertically) {
                            WalletIconBadge(
                                icon = Icons.Rounded.ManageAccounts,
                                tint = activeAvatarColor,
                                sizeDp = 42
                            )
                            Spacer(modifier = Modifier.width(10.dp))
                            Column {
                                Text(
                                    text = "Profile Setup",
                                    style = MaterialTheme.typography.titleMedium.copy(fontWeight = FontWeight.Bold)
                                )
                                Text(
                                    text = if (user.profileCompleted) "100% Verified Profile" else "Complete setup to earn +100 GP Points",
                                    style = MaterialTheme.typography.labelSmall,
                                    color = if (user.profileCompleted) GpGreenAccent else MaterialTheme.colorScheme.onSurfaceVariant
                                )
                            }
                        }
                        Surface(
                            shape = RoundedCornerShape(10.dp),
                            color = activeAvatarColor.copy(alpha = 0.14f)
                        ) {
                            Text(
                                text = "$completionPercent%",
                                style = MaterialTheme.typography.labelMedium.copy(fontWeight = FontWeight.ExtraBold),
                                color = activeAvatarColor,
                                modifier = Modifier.padding(horizontal = 10.dp, vertical = 4.dp)
                            )
                        }
                    }

                    Spacer(modifier = Modifier.height(12.dp))

                    LinearProgressIndicator(
                        progress = { completionProgress },
                        modifier = Modifier
                            .fillMaxWidth()
                            .height(8.dp)
                            .clip(RoundedCornerShape(6.dp)),
                        color = if (completionPercent >= 100) GpGreenAccent else activeAvatarColor,
                        trackColor = activeAvatarColor.copy(alpha = 0.14f),
                        strokeCap = StrokeCap.Round
                    )

                    Spacer(modifier = Modifier.height(14.dp))

                    Text(
                        text = "Avatar Badge Theme",
                        style = MaterialTheme.typography.labelMedium.copy(fontWeight = FontWeight.SemiBold),
                        color = MaterialTheme.colorScheme.onSurfaceVariant
                    )
                    Spacer(modifier = Modifier.height(8.dp))
                    Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                        avatarPalette.forEachIndexed { index, color ->
                            val isSelected = avatarColorIndex == index
                            Surface(
                                shape = CircleShape,
                                color = color,
                                border = if (isSelected) BorderStroke(2.5.dp, MaterialTheme.colorScheme.onBackground) else null,
                                shadowElevation = if (isSelected) 5.dp else 1.dp,
                                modifier = Modifier
                                    .size(34.dp)
                                    .clip(CircleShape)
                                    .clickable { avatarColorIndex = index }
                            ) {
                                if (isSelected) {
                                    Box(contentAlignment = Alignment.Center) {
                                        Icon(
                                            imageVector = Icons.Rounded.Check,
                                            contentDescription = "Selected color",
                                            tint = Color.White,
                                            modifier = Modifier.size(18.dp)
                                        )
                                    }
                                }
                            }
                        }
                    }

                    Spacer(modifier = Modifier.height(14.dp))

                    OutlinedTextField(
                        value = nameInput,
                        onValueChange = { nameInput = it },
                        label = { Text("Display Name") },
                        singleLine = true,
                        shape = RoundedCornerShape(14.dp),
                        modifier = Modifier.fillMaxWidth()
                    )

                    Spacer(modifier = Modifier.height(10.dp))

                    OutlinedTextField(
                        value = emailInput,
                        onValueChange = { emailInput = it },
                        label = { Text("Recovery Email (optional)") },
                        placeholder = { Text("arafat@example.com") },
                        singleLine = true,
                        shape = RoundedCornerShape(14.dp),
                        keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Email),
                        modifier = Modifier.fillMaxWidth()
                    )

                    Spacer(modifier = Modifier.height(12.dp))

                    Text(
                        text = "SIM Connection Mode",
                        style = MaterialTheme.typography.labelMedium.copy(fontWeight = FontWeight.SemiBold),
                        color = MaterialTheme.colorScheme.onSurfaceVariant
                    )
                    Spacer(modifier = Modifier.height(6.dp))
                    Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                        listOf("Prepaid", "Postpaid").forEach { mode ->
                            val selected = userTypeInput == mode
                            FilterChip(
                                selected = selected,
                                onClick = { userTypeInput = mode },
                                label = { Text(mode, fontWeight = FontWeight.SemiBold) },
                                colors = FilterChipDefaults.filterChipColors(
                                    selectedContainerColor = activeAvatarColor,
                                    selectedLabelColor = Color.White
                                )
                            )
                        }
                    }

                    Spacer(modifier = Modifier.height(8.dp))

                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Column(modifier = Modifier.weight(1f)) {
                            Text(
                                text = "Smart Wallet Auto-Pay",
                                style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.SemiBold)
                            )
                            Text(
                                text = "Auto-renew active monthly packs",
                                style = MaterialTheme.typography.bodySmall,
                                color = MaterialTheme.colorScheme.onSurfaceVariant
                            )
                        }
                        Switch(
                            checked = autoPayEnabled,
                            onCheckedChange = { autoPayEnabled = it }
                        )
                    }

                    Spacer(modifier = Modifier.height(14.dp))

                    Button(
                        onClick = {
                            onSaveProfileSetup(
                                nameInput,
                                emailInput,
                                userTypeInput,
                                avatarColorIndex,
                                autoPayEnabled
                            )
                                .onSuccess { msg ->
                                    setupIsError = false
                                    setupMessage = msg
                                }
                                .onFailure { err ->
                                    setupIsError = true
                                    setupMessage = err.message
                                }
                        },
                        modifier = Modifier
                            .fillMaxWidth()
                            .height(50.dp),
                        shape = RoundedCornerShape(14.dp),
                        colors = ButtonDefaults.buttonColors(
                            containerColor = activeAvatarColor,
                            contentColor = Color.White
                        )
                    ) {
                        Text(
                            text = "Save Profile Setup",
                            style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold)
                        )
                    }

                    AnimatedVisibility(
                        visible = setupMessage != null,
                        enter = fadeIn(),
                        exit = fadeOut()
                    ) {
                        setupMessage?.let { msg ->
                            Surface(
                                shape = RoundedCornerShape(12.dp),
                                color = if (setupIsError) {
                                    MaterialTheme.colorScheme.errorContainer
                                } else {
                                    GpGreenAccent.copy(alpha = 0.14f)
                                },
                                modifier = Modifier
                                    .fillMaxWidth()
                                    .padding(top = 10.dp)
                            ) {
                                Row(
                                    modifier = Modifier.padding(horizontal = 12.dp, vertical = 8.dp),
                                    verticalAlignment = Alignment.CenterVertically
                                ) {
                                    Icon(
                                        imageVector = Icons.Rounded.CheckCircle,
                                        contentDescription = null,
                                        tint = if (setupIsError) MaterialTheme.colorScheme.error else GpGreenAccent,
                                        modifier = Modifier.size(18.dp)
                                    )
                                    Spacer(modifier = Modifier.width(8.dp))
                                    Text(
                                        text = msg,
                                        style = MaterialTheme.typography.bodySmall.copy(fontWeight = FontWeight.Medium),
                                        color = if (setupIsError) MaterialTheme.colorScheme.error else MaterialTheme.colorScheme.onSurface
                                    )
                                }
                            }
                        }
                    }
                }
            }

            Spacer(modifier = Modifier.height(18.dp))

            WalletSurfaceCard {
                Column(modifier = Modifier.padding(16.dp)) {
                    Text(
                        text = "SIM & Connection Details",
                        style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold)
                    )
                    Spacer(modifier = Modifier.height(10.dp))
                    ProfileDetailRow("Connection Type", user.userType)
                    ProfileDetailRow("Network", "4G+ / 5G Ready")
                    ProfileDetailRow("NID Verification", if (user.nidVerified) "Verified" else "Pending")
                    ProfileDetailRow("F&F Limit", "${fnfNumbers.size} / 5 Numbers")
                }
            }

            Spacer(modifier = Modifier.height(18.dp))

            Text(
                text = "Friends & Family (F&F) List",
                style = MaterialTheme.typography.titleMedium.copy(fontWeight = FontWeight.Bold)
            )
            Spacer(modifier = Modifier.height(8.dp))

            Row(
                modifier = Modifier.fillMaxWidth(),
                verticalAlignment = Alignment.CenterVertically
            ) {
                OutlinedTextField(
                    value = newFnfInput,
                    onValueChange = { input ->
                        newFnfInput = input.filter { it.isDigit() }.take(11)
                    },
                    label = { Text("Add F&F number") },
                    singleLine = true,
                    shape = RoundedCornerShape(14.dp),
                    keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Phone),
                    modifier = Modifier.weight(1f)
                )
                Spacer(modifier = Modifier.width(8.dp))
                Button(
                    onClick = {
                        onAddFnf(newFnfInput)
                            .onSuccess { msg ->
                                statusText = msg
                                newFnfInput = ""
                            }
                            .onFailure { err ->
                                statusText = err.message
                            }
                    },
                    shape = RoundedCornerShape(14.dp),
                    colors = ButtonDefaults.buttonColors(
                        containerColor = GpCyanPrimary,
                        contentColor = Color.White
                    ),
                    modifier = Modifier.height(54.dp)
                ) {
                    Icon(imageVector = Icons.Rounded.Add, contentDescription = "Add F&F")
                }
            }

            statusText?.let { msg ->
                Spacer(modifier = Modifier.height(6.dp))
                Text(
                    text = msg,
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.primary
                )
            }

            Spacer(modifier = Modifier.height(10.dp))

            WalletSurfaceCard {
                Column(modifier = Modifier.padding(12.dp)) {
                    if (fnfNumbers.isEmpty()) {
                        Text(
                            text = "No F&F numbers added",
                            style = MaterialTheme.typography.bodySmall,
                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                            modifier = Modifier.padding(8.dp)
                        )
                    } else {
                        fnfNumbers.forEachIndexed { index, number ->
                            Row(
                                modifier = Modifier
                                    .fillMaxWidth()
                                    .padding(horizontal = 4.dp, vertical = 4.dp),
                                horizontalArrangement = Arrangement.SpaceBetween,
                                verticalAlignment = Alignment.CenterVertically
                            ) {
                                Text(
                                    text = "${index + 1}. $number",
                                    style = MaterialTheme.typography.bodyMedium.copy(fontWeight = FontWeight.Medium)
                                )
                                IconButton(onClick = { onRemoveFnf(number) }) {
                                    Icon(
                                        imageVector = Icons.Rounded.Delete,
                                        contentDescription = "Remove",
                                        tint = MaterialTheme.colorScheme.error
                                    )
                                }
                            }
                            if (index < fnfNumbers.lastIndex) {
                                HorizontalDivider(color = MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.5f))
                            }
                        }
                    }
                }
            }

            Spacer(modifier = Modifier.height(24.dp))

            OutlinedButton(
                onClick = onLogout,
                modifier = Modifier
                    .fillMaxWidth()
                    .height(52.dp),
                shape = RoundedCornerShape(16.dp)
            ) {
                Icon(
                    imageVector = Icons.AutoMirrored.Rounded.Logout,
                    contentDescription = null,
                    tint = MaterialTheme.colorScheme.error
                )
                Spacer(modifier = Modifier.width(8.dp))
                Text(
                    text = "Log Out",
                    color = MaterialTheme.colorScheme.error,
                    style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold)
                )
            }
            Spacer(modifier = Modifier.height(16.dp))
        }
    }
}

@Composable
private fun ProfileDetailRow(label: String, value: String) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .padding(vertical = 4.dp),
        horizontalArrangement = Arrangement.SpaceBetween
    ) {
        Text(
            text = label,
            style = MaterialTheme.typography.bodyMedium,
            color = MaterialTheme.colorScheme.onSurfaceVariant
        )
        Text(
            text = value,
            style = MaterialTheme.typography.bodyMedium.copy(fontWeight = FontWeight.SemiBold)
        )
    }
}
