package com.arafat.mygp.ui.flexiplan

import androidx.compose.foundation.clickable
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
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
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.CardGiftcard
import androidx.compose.material.icons.rounded.CheckCircle
import androidx.compose.material.icons.rounded.Language
import androidx.compose.material.icons.rounded.Phone
import androidx.compose.material.icons.rounded.Sms
import androidx.compose.material.icons.rounded.Tune
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.FilterChip
import androidx.compose.material3.FilterChipDefaults
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Surface
import androidx.compose.material3.Switch
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.unit.dp
import com.arafat.mygp.ui.components.WalletGradientCard
import com.arafat.mygp.ui.components.WalletSurfaceCard
import com.arafat.mygp.ui.components.WalletTopBar
import com.arafat.mygp.ui.theme.GpCyanPrimary
import com.arafat.mygp.ui.theme.GpGreenAccent
import com.arafat.mygp.ui.theme.GpOrangeAccent
import com.arafat.mygp.ui.theme.WalletBlueElectric
import com.arafat.mygp.ui.theme.WalletNavyDeep
import com.arafat.mygp.ui.theme.WalletNavyMid
import java.util.Locale
import kotlin.math.roundToInt

@Composable
fun FlexiplanScreen(
    mainBalanceBdt: Double,
    fnfNumbers: List<String>,
    onPurchaseFlexiplan: (Int, Int, Int, Int, Double, String?) -> Result<String>,
    onBack: () -> Unit,
    modifier: Modifier = Modifier
) {
    Scaffold(
        modifier = modifier.fillMaxSize(),
        containerColor = MaterialTheme.colorScheme.background,
        topBar = {
            WalletTopBar(
                title = "Flexiplan",
                subtitle = "Build your custom wallet bundle",
                onBack = onBack
            )
        }
    ) { innerPadding ->
        FlexiplanContent(
            mainBalanceBdt = mainBalanceBdt,
            fnfNumbers = fnfNumbers,
            onPurchaseFlexiplan = onPurchaseFlexiplan,
            modifier = Modifier
                .padding(innerPadding)
                .navigationBarsPadding()
        )
    }
}

@Composable
fun FlexiplanContent(
    mainBalanceBdt: Double,
    fnfNumbers: List<String>,
    onPurchaseFlexiplan: (Int, Int, Int, Int, Double, String?) -> Result<String>,
    modifier: Modifier = Modifier
) {
    val validityOptions = listOf(1, 3, 7, 15, 30)
    val dataOptionsMb = listOf(0, 500, 1024, 3072, 5120, 10240, 25600)
    val minuteOptions = listOf(0, 50, 100, 200, 500, 1000)
    val smsOptions = listOf(0, 50, 100, 300, 500)

    var selectedValidity by remember { mutableIntStateOf(7) }
    var selectedDataMb by remember { mutableIntStateOf(3072) }
    var selectedMinutes by remember { mutableIntStateOf(100) }
    var selectedSms by remember { mutableIntStateOf(50) }
    var sendAsGift by remember { mutableStateOf(false) }
    var recipientNumber by remember { mutableStateOf("") }
    var feedbackMessage by remember { mutableStateOf<String?>(null) }
    var isSuccessFeedback by remember { mutableStateOf(true) }

    val baseDataPrice = when (selectedDataMb) {
        0 -> 0.0
        500 -> 24.0
        1024 -> 42.0
        3072 -> 89.0
        5120 -> 129.0
        10240 -> 199.0
        else -> 349.0
    }
    val baseMinPrice = selectedMinutes * 0.55
    val baseSmsPrice = selectedSms * 0.12
    val validityFactor = when (selectedValidity) {
        1 -> 0.75
        3 -> 0.85
        7 -> 1.0
        15 -> 1.15
        else -> 1.30
    }
    val rawPrice = (baseDataPrice + baseMinPrice + baseSmsPrice) * validityFactor
    val finalPrice = (rawPrice * 0.90).roundToInt().toDouble().coerceAtLeast(0.0)
    val savings = (rawPrice - finalPrice).roundToInt().coerceAtLeast(0)
    val earnedPoints = (finalPrice / 5.0).roundToInt().coerceAtLeast(5)

    Column(
        modifier = modifier
            .fillMaxSize()
            .verticalScroll(rememberScrollState())
            .padding(16.dp)
    ) {
        WalletGradientCard(
            colors = listOf(WalletNavyDeep, WalletNavyMid, WalletBlueElectric)
        ) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Icon(
                        imageVector = Icons.Rounded.Tune,
                        contentDescription = null,
                        tint = Color.White,
                        modifier = Modifier.size(20.dp)
                    )
                    Spacer(modifier = Modifier.width(8.dp))
                    Text(
                        text = "CUSTOM BUNDLE",
                        style = MaterialTheme.typography.labelSmall.copy(fontWeight = FontWeight.Bold),
                        color = Color.White.copy(alpha = 0.75f)
                    )
                }
                Surface(
                    shape = RoundedCornerShape(10.dp),
                    color = GpGreenAccent
                ) {
                    Text(
                        text = "10% Savings",
                        style = MaterialTheme.typography.labelSmall.copy(fontWeight = FontWeight.Bold),
                        color = Color.White,
                        modifier = Modifier.padding(horizontal = 8.dp, vertical = 3.dp)
                    )
                }
            }

            Spacer(modifier = Modifier.height(10.dp))

            Text(
                text = String.format(Locale.US, "Tk %.0f", finalPrice),
                style = MaterialTheme.typography.headlineLarge.copy(fontWeight = FontWeight.ExtraBold),
                color = Color.White
            )
            Text(
                text = String.format(
                    Locale.US,
                    "Wallet: Tk %.2f  |  Save Tk %d  |  +%d GP Points",
                    mainBalanceBdt,
                    savings,
                    earnedPoints
                ),
                style = MaterialTheme.typography.bodySmall,
                color = Color.White.copy(alpha = 0.88f)
            )
        }

        Spacer(modifier = Modifier.height(18.dp))

        WalletSurfaceCard {
            Column(
                modifier = Modifier.padding(16.dp),
                verticalArrangement = Arrangement.spacedBy(14.dp)
            ) {
                FlexiSelectorSection(
                    title = "Validity",
                    icon = Icons.Rounded.Tune,
                    options = validityOptions,
                    selected = selectedValidity,
                    labelFor = { "$it ${if (it == 1) "Day" else "Days"}" },
                    onSelect = { selectedValidity = it }
                )

                FlexiSelectorSection(
                    title = "Internet Data",
                    icon = Icons.Rounded.Language,
                    options = dataOptionsMb,
                    selected = selectedDataMb,
                    labelFor = { mb ->
                        when {
                            mb == 0 -> "0 MB"
                            mb >= 1024 -> "${mb / 1024} GB"
                            else -> "$mb MB"
                        }
                    },
                    onSelect = { selectedDataMb = it }
                )

                FlexiSelectorSection(
                    title = "Talktime Minutes",
                    icon = Icons.Rounded.Phone,
                    options = minuteOptions,
                    selected = selectedMinutes,
                    labelFor = { "$it Mins" },
                    onSelect = { selectedMinutes = it }
                )

                FlexiSelectorSection(
                    title = "SMS Pack",
                    icon = Icons.Rounded.Sms,
                    options = smsOptions,
                    selected = selectedSms,
                    labelFor = { "$it SMS" },
                    onSelect = { selectedSms = it }
                )
            }
        }

        Spacer(modifier = Modifier.height(16.dp))

        WalletSurfaceCard(
            borderColor = if (sendAsGift) GpOrangeAccent else MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.6f)
        ) {
            Column(modifier = Modifier.padding(16.dp)) {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        Icon(
                            imageVector = Icons.Rounded.CardGiftcard,
                            contentDescription = null,
                            tint = GpOrangeAccent,
                            modifier = Modifier.size(22.dp)
                        )
                        Spacer(modifier = Modifier.width(10.dp))
                        Column {
                            Text(
                                text = "Send Flexiplan as Gift",
                                style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold)
                            )
                            Text(
                                text = "Surprise a GP friend with a custom bundle",
                                style = MaterialTheme.typography.bodySmall,
                                color = MaterialTheme.colorScheme.onSurfaceVariant
                            )
                        }
                    }
                    Switch(
                        checked = sendAsGift,
                        onCheckedChange = { sendAsGift = it }
                    )
                }

                if (sendAsGift) {
                    Spacer(modifier = Modifier.height(12.dp))
                    OutlinedTextField(
                        value = recipientNumber,
                        onValueChange = { input ->
                            recipientNumber = input.filter { it.isDigit() }.take(11)
                        },
                        label = { Text("Recipient GP Number (017XXXXXXXX)") },
                        singleLine = true,
                        shape = RoundedCornerShape(14.dp),
                        keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Phone),
                        modifier = Modifier.fillMaxWidth()
                    )

                    if (fnfNumbers.isNotEmpty()) {
                        Spacer(modifier = Modifier.height(8.dp))
                        Row(
                            modifier = Modifier.horizontalScroll(rememberScrollState()),
                            horizontalArrangement = Arrangement.spacedBy(8.dp)
                        ) {
                            fnfNumbers.forEach { number ->
                                Surface(
                                    shape = RoundedCornerShape(12.dp),
                                    color = MaterialTheme.colorScheme.primaryContainer,
                                    modifier = Modifier.clickable { recipientNumber = number }
                                ) {
                                    Text(
                                        text = "F&F: $number",
                                        style = MaterialTheme.typography.labelSmall.copy(fontWeight = FontWeight.SemiBold),
                                        color = MaterialTheme.colorScheme.primary,
                                        modifier = Modifier.padding(horizontal = 10.dp, vertical = 6.dp)
                                    )
                                }
                            }
                        }
                    }
                }
            }
        }

        Spacer(modifier = Modifier.height(20.dp))

        Button(
            onClick = {
                val result = onPurchaseFlexiplan(
                    selectedDataMb,
                    selectedMinutes,
                    selectedSms,
                    selectedValidity,
                    finalPrice,
                    if (sendAsGift) recipientNumber else null
                )
                result.onSuccess { msg ->
                    isSuccessFeedback = true
                    feedbackMessage = msg
                }.onFailure { err ->
                    isSuccessFeedback = false
                    feedbackMessage = err.message ?: "Could not complete request"
                }
            },
            enabled = finalPrice > 0.0,
            modifier = Modifier
                .fillMaxWidth()
                .height(54.dp),
            shape = RoundedCornerShape(16.dp),
            colors = ButtonDefaults.buttonColors(
                containerColor = if (sendAsGift) GpOrangeAccent else GpCyanPrimary,
                contentColor = Color.White
            ),
            contentPadding = PaddingValues(horizontal = 16.dp)
        ) {
            Text(
                text = if (sendAsGift) {
                    String.format(Locale.US, "Send Flexiplan Gift - Tk %.0f", finalPrice)
                } else {
                    String.format(Locale.US, "Buy Flexiplan - Tk %.0f", finalPrice)
                },
                style = MaterialTheme.typography.titleMedium.copy(fontWeight = FontWeight.Bold)
            )
        }

        Spacer(modifier = Modifier.height(24.dp))
    }

    feedbackMessage?.let { message ->
        AlertDialog(
            onDismissRequest = { feedbackMessage = null },
            icon = {
                Icon(
                    imageVector = Icons.Rounded.CheckCircle,
                    contentDescription = null,
                    tint = if (isSuccessFeedback) GpGreenAccent else GpOrangeAccent
                )
            },
            title = {
                Text(text = if (isSuccessFeedback) "Flexiplan Confirmed" else "Unable to Proceed")
            },
            text = { Text(text = message) },
            confirmButton = {
                TextButton(onClick = { feedbackMessage = null }) {
                    Text("OK")
                }
            }
        )
    }
}

@Composable
private fun <T> FlexiSelectorSection(
    title: String,
    icon: ImageVector,
    options: List<T>,
    selected: T,
    labelFor: (T) -> String,
    onSelect: (T) -> Unit
) {
    Column(modifier = Modifier.fillMaxWidth()) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Icon(
                imageVector = icon,
                contentDescription = null,
                tint = GpCyanPrimary,
                modifier = Modifier.size(18.dp)
            )
            Spacer(modifier = Modifier.width(6.dp))
            Text(
                text = title,
                style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold),
                color = MaterialTheme.colorScheme.onBackground
            )
        }
        Spacer(modifier = Modifier.height(8.dp))
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .horizontalScroll(rememberScrollState()),
            horizontalArrangement = Arrangement.spacedBy(8.dp)
        ) {
            options.forEach { option ->
                val isSelected = option == selected
                FilterChip(
                    selected = isSelected,
                    onClick = { onSelect(option) },
                    label = {
                        Text(
                            text = labelFor(option),
                            fontWeight = if (isSelected) FontWeight.Bold else FontWeight.Normal
                        )
                    },
                    shape = RoundedCornerShape(12.dp),
                    colors = FilterChipDefaults.filterChipColors(
                        selectedContainerColor = WalletNavyDeep,
                        selectedLabelColor = Color.White
                    )
                )
            }
        }
    }
}
