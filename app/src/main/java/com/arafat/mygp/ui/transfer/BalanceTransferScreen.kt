package com.arafat.mygp.ui.transfer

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
import androidx.compose.material.icons.rounded.CheckCircle
import androidx.compose.material.icons.rounded.Lock
import androidx.compose.material.icons.rounded.Person
import androidx.compose.material.icons.rounded.SwapHoriz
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
import androidx.compose.ui.text.input.PasswordVisualTransformation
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

@Composable
fun BalanceTransferScreen(
    mainBalanceBdt: Double,
    fnfNumbers: List<String>,
    onTransferBalance: (String, Double) -> Result<String>,
    onBack: () -> Unit,
    modifier: Modifier = Modifier
) {
    val quickAmounts = listOf(10, 20, 50, 100, 200, 500)
    var recipientNumber by remember { mutableStateOf("") }
    var amountText by remember { mutableStateOf("50") }
    var pinCode by remember { mutableStateOf("") }
    var dialogMessage by remember { mutableStateOf<String?>(null) }
    var dialogSuccess by remember { mutableStateOf(true) }

    Scaffold(
        modifier = modifier.fillMaxSize(),
        containerColor = MaterialTheme.colorScheme.background,
        topBar = {
            WalletTopBar(
                title = "Balance Share",
                subtitle = "Peer-to-peer wallet transfer",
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
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Column {
                        Text(
                            text = "AVAILABLE TO SHARE",
                            style = MaterialTheme.typography.labelSmall.copy(fontWeight = FontWeight.Bold),
                            color = Color.White.copy(alpha = 0.72f)
                        )
                        Spacer(modifier = Modifier.height(6.dp))
                        Text(
                            text = String.format(Locale.US, "Tk %.2f", mainBalanceBdt),
                            style = MaterialTheme.typography.headlineMedium.copy(fontWeight = FontWeight.ExtraBold),
                            color = Color.White
                        )
                        Text(
                            text = "Limit: Tk 10 - Tk 500 per transfer",
                            style = MaterialTheme.typography.bodySmall,
                            color = Color.White.copy(alpha = 0.85f)
                        )
                    }
                    Icon(
                        imageVector = Icons.Rounded.SwapHoriz,
                        contentDescription = null,
                        tint = Color.White,
                        modifier = Modifier.size(34.dp)
                    )
                }
            }

            Spacer(modifier = Modifier.height(18.dp))

            WalletSurfaceCard {
                Column(modifier = Modifier.padding(16.dp)) {
                    OutlinedTextField(
                        value = recipientNumber,
                        onValueChange = { input ->
                            recipientNumber = input.filter { it.isDigit() }.take(11)
                        },
                        label = { Text("Recipient GP Number") },
                        leadingIcon = { Icon(imageVector = Icons.Rounded.Person, contentDescription = null) },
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

                    Spacer(modifier = Modifier.height(14.dp))

                    OutlinedTextField(
                        value = amountText,
                        onValueChange = { input ->
                            amountText = input.filter { it.isDigit() }.take(4)
                        },
                        label = { Text("Share Amount (Tk 10 - Tk 500)") },
                        prefix = { Text("Tk ") },
                        singleLine = true,
                        shape = RoundedCornerShape(14.dp),
                        keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number),
                        modifier = Modifier.fillMaxWidth()
                    )

                    Spacer(modifier = Modifier.height(8.dp))
                    Row(
                        modifier = Modifier.horizontalScroll(rememberScrollState()),
                        horizontalArrangement = Arrangement.spacedBy(8.dp)
                    ) {
                        quickAmounts.forEach { amt ->
                            FilterChip(
                                selected = amountText == amt.toString(),
                                onClick = { amountText = amt.toString() },
                                label = { Text("Tk $amt") },
                                shape = RoundedCornerShape(12.dp),
                                colors = FilterChipDefaults.filterChipColors(
                                    selectedContainerColor = WalletNavyDeep,
                                    selectedLabelColor = Color.White
                                )
                            )
                        }
                    }

                    Spacer(modifier = Modifier.height(14.dp))

                    OutlinedTextField(
                        value = pinCode,
                        onValueChange = { input ->
                            pinCode = input.filter { it.isDigit() }.take(4)
                        },
                        label = { Text("4-Digit Transfer PIN (Demo: any 4 digits)") },
                        leadingIcon = { Icon(imageVector = Icons.Rounded.Lock, contentDescription = null) },
                        singleLine = true,
                        shape = RoundedCornerShape(14.dp),
                        visualTransformation = PasswordVisualTransformation(),
                        keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.NumberPassword),
                        modifier = Modifier.fillMaxWidth()
                    )
                }
            }

            Spacer(modifier = Modifier.height(20.dp))

            Button(
                onClick = {
                    if (pinCode.length < 4) {
                        dialogSuccess = false
                        dialogMessage = "Please enter your 4-digit transfer PIN"
                    } else {
                        val amount = amountText.toDoubleOrNull() ?: 0.0
                        onTransferBalance(recipientNumber, amount)
                            .onSuccess { msg ->
                                dialogSuccess = true
                                dialogMessage = msg
                            }
                            .onFailure { err ->
                                dialogSuccess = false
                                dialogMessage = err.message ?: "Transfer failed"
                            }
                    }
                },
                modifier = Modifier
                    .fillMaxWidth()
                    .height(54.dp),
                shape = RoundedCornerShape(16.dp),
                colors = ButtonDefaults.buttonColors(
                    containerColor = GpCyanPrimary,
                    contentColor = Color.White
                )
            ) {
                Icon(
                    imageVector = Icons.Rounded.SwapHoriz,
                    contentDescription = null,
                    modifier = Modifier.size(20.dp)
                )
                Spacer(modifier = Modifier.width(8.dp))
                Text(
                    text = "Share Balance Now",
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
            title = { Text(if (dialogSuccess) "Balance Shared" else "Transfer Error") },
            text = { Text(msg) },
            confirmButton = {
                TextButton(
                    onClick = {
                        val ok = dialogSuccess
                        dialogMessage = null
                        if (ok) onBack()
                    }
                ) {
                    Text("OK")
                }
            }
        )
    }
}
