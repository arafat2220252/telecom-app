package com.arafat.mygp.ui.gift

import androidx.compose.foundation.clickable
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.Arrangement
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
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.CardGiftcard
import androidx.compose.material.icons.rounded.CheckCircle
import androidx.compose.material.icons.rounded.Person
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
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.unit.dp
import com.arafat.mygp.data.model.PackCategory
import com.arafat.mygp.data.model.PackItem
import com.arafat.mygp.ui.components.WalletGradientCard
import com.arafat.mygp.ui.components.WalletIconBadge
import com.arafat.mygp.ui.components.WalletSurfaceCard
import com.arafat.mygp.ui.components.WalletTopBar
import com.arafat.mygp.ui.theme.GpCyanPrimary
import com.arafat.mygp.ui.theme.GpGreenAccent
import com.arafat.mygp.ui.theme.GpOrangeAccent
import com.arafat.mygp.ui.theme.WalletBlueElectric
import com.arafat.mygp.ui.theme.WalletNavyDeep
import com.arafat.mygp.ui.theme.WalletNavyMid
import java.util.Locale

@Composable
fun GiftPackScreen(
    packs: List<PackItem>,
    fnfNumbers: List<String>,
    mainBalanceBdt: Double,
    preselectedPackId: String?,
    onSendGift: (String, String, String) -> Result<String>,
    onBack: () -> Unit,
    modifier: Modifier = Modifier
) {
    var recipientNumber by remember { mutableStateOf("") }
    var giftNote by remember { mutableStateOf("Enjoy this gift pack!") }
    var selectedCategory by remember { mutableStateOf<PackCategory?>(null) }
    var selectedPackId by remember(preselectedPackId, packs) {
        mutableStateOf(preselectedPackId ?: packs.firstOrNull()?.id.orEmpty())
    }
    var dialogMessage by remember { mutableStateOf<String?>(null) }
    var dialogSuccess by remember { mutableStateOf(true) }

    val filteredPacks = remember(packs, selectedCategory) {
        if (selectedCategory == null) packs else packs.filter { it.category == selectedCategory }
    }
    val selectedPack = packs.find { it.id == selectedPackId } ?: filteredPacks.firstOrNull()

    val quickNotes = listOf(
        "Enjoy this gift pack!",
        "Happy Birthday!",
        "Stay connected!",
        "Thank you!"
    )

    Scaffold(
        modifier = modifier.fillMaxSize(),
        containerColor = MaterialTheme.colorScheme.background,
        topBar = {
            WalletTopBar(
                title = "Send a Gift",
                subtitle = "Instant data & talktime gifting",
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
                colors = listOf(WalletNavyDeep, WalletNavyMid, WalletBlueElectric)
            ) {
                Row(verticalAlignment = Alignment.CenterVertically) {
                    WalletIconBadge(
                        icon = Icons.Rounded.CardGiftcard,
                        tint = Color.White,
                        sizeDp = 48
                    )
                    Spacer(modifier = Modifier.width(14.dp))
                    Column {
                        Text(
                            text = "MYGP GIFT STORE",
                            style = MaterialTheme.typography.labelSmall.copy(fontWeight = FontWeight.Bold),
                            color = Color.White.copy(alpha = 0.75f)
                        )
                        Text(
                            text = String.format(Locale.US, "Wallet Balance: Tk %.2f", mainBalanceBdt),
                            style = MaterialTheme.typography.titleMedium.copy(fontWeight = FontWeight.Bold),
                            color = Color.White
                        )
                    }
                }
            }

            Spacer(modifier = Modifier.height(16.dp))

            WalletSurfaceCard {
                Column(modifier = Modifier.padding(16.dp)) {
                    Text(
                        text = "1. Recipient GP Number",
                        style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold)
                    )
                    Spacer(modifier = Modifier.height(8.dp))
                    OutlinedTextField(
                        value = recipientNumber,
                        onValueChange = { input ->
                            recipientNumber = input.filter { it.isDigit() }.take(11)
                        },
                        label = { Text("Enter 11-digit number (017XXXXXXXX)") },
                        leadingIcon = {
                            Icon(imageVector = Icons.Rounded.Person, contentDescription = null)
                        },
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
                            fnfNumbers.forEach { num ->
                                Surface(
                                    shape = RoundedCornerShape(12.dp),
                                    color = MaterialTheme.colorScheme.primaryContainer,
                                    modifier = Modifier.clickable { recipientNumber = num }
                                ) {
                                    Text(
                                        text = num,
                                        style = MaterialTheme.typography.labelMedium.copy(fontWeight = FontWeight.SemiBold),
                                        color = MaterialTheme.colorScheme.primary,
                                        modifier = Modifier.padding(horizontal = 12.dp, vertical = 6.dp)
                                    )
                                }
                            }
                        }
                    }
                }
            }

            Spacer(modifier = Modifier.height(16.dp))

            Text(
                text = "2. Choose Gift Pack",
                style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold)
            )
            Spacer(modifier = Modifier.height(8.dp))

            Row(
                modifier = Modifier.horizontalScroll(rememberScrollState()),
                horizontalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                GiftCategoryChip("All", selectedCategory == null) { selectedCategory = null }
                GiftCategoryChip("Internet", selectedCategory == PackCategory.INTERNET) {
                    selectedCategory = PackCategory.INTERNET
                }
                GiftCategoryChip("Voice", selectedCategory == PackCategory.MINUTE) {
                    selectedCategory = PackCategory.MINUTE
                }
                GiftCategoryChip("Combo", selectedCategory == PackCategory.BUNDLE) {
                    selectedCategory = PackCategory.BUNDLE
                }
            }

            Spacer(modifier = Modifier.height(8.dp))

            filteredPacks.forEach { pack ->
                val isSelected = pack.id == selectedPack?.id
                WalletSurfaceCard(
                    onClick = { selectedPackId = pack.id },
                    borderColor = if (isSelected) GpOrangeAccent else MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.6f),
                    modifier = Modifier.padding(vertical = 4.dp)
                ) {
                    Row(
                        modifier = Modifier
                            .fillMaxWidth()
                            .padding(14.dp),
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Column(modifier = Modifier.weight(1f)) {
                            Text(
                                text = pack.title,
                                style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold)
                            )
                            Text(
                                text = "${pack.volumeText} | ${pack.validityText} | +${pack.gpPointsEarned} pts",
                                style = MaterialTheme.typography.bodySmall,
                                color = MaterialTheme.colorScheme.onSurfaceVariant
                            )
                        }
                        Text(
                            text = String.format(Locale.US, "Tk %.0f", pack.priceBdt),
                            style = MaterialTheme.typography.titleMedium.copy(fontWeight = FontWeight.ExtraBold),
                            color = if (isSelected) GpOrangeAccent else GpCyanPrimary
                        )
                    }
                }
            }

            Spacer(modifier = Modifier.height(16.dp))

            WalletSurfaceCard {
                Column(modifier = Modifier.padding(16.dp)) {
                    Text(
                        text = "3. Personal Gift Message",
                        style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold)
                    )
                    Spacer(modifier = Modifier.height(8.dp))
                    OutlinedTextField(
                        value = giftNote,
                        onValueChange = { giftNote = it.take(80) },
                        label = { Text("Write a short note") },
                        singleLine = true,
                        shape = RoundedCornerShape(14.dp),
                        modifier = Modifier.fillMaxWidth()
                    )

                    Spacer(modifier = Modifier.height(8.dp))
                    Row(
                        modifier = Modifier.horizontalScroll(rememberScrollState()),
                        horizontalArrangement = Arrangement.spacedBy(8.dp)
                    ) {
                        quickNotes.forEach { preset ->
                            Surface(
                                shape = RoundedCornerShape(12.dp),
                                color = MaterialTheme.colorScheme.surfaceVariant,
                                modifier = Modifier.clickable { giftNote = preset }
                            ) {
                                Text(
                                    text = preset,
                                    style = MaterialTheme.typography.labelSmall,
                                    modifier = Modifier.padding(horizontal = 10.dp, vertical = 6.dp)
                                )
                            }
                        }
                    }
                }
            }

            Spacer(modifier = Modifier.height(20.dp))

            Button(
                onClick = {
                    val pack = selectedPack
                    if (pack == null) {
                        dialogSuccess = false
                        dialogMessage = "Please select a gift pack"
                    } else {
                        onSendGift(pack.id, recipientNumber, giftNote)
                            .onSuccess { msg ->
                                dialogSuccess = true
                                dialogMessage = msg
                            }
                            .onFailure { err ->
                                dialogSuccess = false
                                dialogMessage = err.message ?: "Failed to send gift"
                            }
                    }
                },
                modifier = Modifier
                    .fillMaxWidth()
                    .height(54.dp),
                shape = RoundedCornerShape(16.dp),
                colors = ButtonDefaults.buttonColors(
                    containerColor = GpOrangeAccent,
                    contentColor = Color.White
                )
            ) {
                Icon(
                    imageVector = Icons.Rounded.CardGiftcard,
                    contentDescription = null,
                    modifier = Modifier.size(20.dp)
                )
                Spacer(modifier = Modifier.width(8.dp))
                Text(
                    text = if (selectedPack != null) {
                        String.format(Locale.US, "Send Gift - Tk %.0f", selectedPack.priceBdt)
                    } else {
                        "Send Gift"
                    },
                    style = MaterialTheme.typography.titleMedium.copy(fontWeight = FontWeight.Bold)
                )
            }

            Spacer(modifier = Modifier.height(16.dp))
        }
    }

    dialogMessage?.let { msg ->
        AlertDialog(
            onDismissRequest = { dialogMessage = null },
            icon = {
                Icon(
                    imageVector = Icons.Rounded.CheckCircle,
                    contentDescription = null,
                    tint = if (dialogSuccess) GpGreenAccent else GpOrangeAccent
                )
            },
            title = { Text(text = if (dialogSuccess) "Gift Sent" else "Gift Error") },
            text = { Text(text = msg) },
            confirmButton = {
                TextButton(
                    onClick = {
                        val wasSuccess = dialogSuccess
                        dialogMessage = null
                        if (wasSuccess) onBack()
                    }
                ) {
                    Text("Done")
                }
            }
        )
    }
}

@Composable
private fun GiftCategoryChip(label: String, selected: Boolean, onClick: () -> Unit) {
    FilterChip(
        selected = selected,
        onClick = onClick,
        label = { Text(label) },
        shape = RoundedCornerShape(12.dp),
        colors = FilterChipDefaults.filterChipColors(
            selectedContainerColor = WalletNavyDeep,
            selectedLabelColor = Color.White
        )
    )
}
