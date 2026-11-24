package com.arafat.mygp.ui.history

import androidx.compose.foundation.horizontalScroll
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
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.AccountBalanceWallet
import androidx.compose.material.icons.rounded.CardGiftcard
import androidx.compose.material.icons.rounded.History
import androidx.compose.material.icons.rounded.Language
import androidx.compose.material.icons.rounded.Star
import androidx.compose.material.icons.rounded.SwapHoriz
import androidx.compose.material.icons.rounded.Tune
import androidx.compose.material3.FilterChip
import androidx.compose.material3.FilterChipDefaults
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.arafat.mygp.data.model.TransactionItem
import com.arafat.mygp.data.model.TransactionType
import com.arafat.mygp.ui.components.WalletIconBadge
import com.arafat.mygp.ui.components.WalletSurfaceCard
import com.arafat.mygp.ui.components.WalletTopBar
import com.arafat.mygp.ui.theme.GpCyanPrimary
import com.arafat.mygp.ui.theme.GpGreenAccent
import com.arafat.mygp.ui.theme.GpOrangeAccent
import com.arafat.mygp.ui.theme.WalletGoldAccent
import com.arafat.mygp.ui.theme.WalletNavyDeep
import com.arafat.mygp.ui.theme.WalletPurpleAccent
import java.util.Locale

@Composable
fun HistoryScreen(
    transactions: List<TransactionItem>,
    onBack: () -> Unit,
    modifier: Modifier = Modifier
) {
    var selectedFilter by remember { mutableStateOf<TransactionType?>(null) }

    val filtered = remember(transactions, selectedFilter) {
        if (selectedFilter == null) transactions else transactions.filter { it.type == selectedFilter }
    }

    Scaffold(
        modifier = modifier.fillMaxSize(),
        containerColor = MaterialTheme.colorScheme.background,
        topBar = {
            WalletTopBar(
                title = "Wallet Activity",
                subtitle = "${transactions.size} recorded transactions",
                onBack = onBack
            )
        }
    ) { innerPadding ->
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(innerPadding)
                .navigationBarsPadding()
                .padding(horizontal = 16.dp)
        ) {
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .horizontalScroll(rememberScrollState())
                    .padding(vertical = 8.dp),
                horizontalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                HistoryFilterChip("All", selectedFilter == null) { selectedFilter = null }
                HistoryFilterChip("Recharge", selectedFilter == TransactionType.RECHARGE) {
                    selectedFilter = TransactionType.RECHARGE
                }
                HistoryFilterChip("Packs", selectedFilter == TransactionType.PACK_PURCHASE) {
                    selectedFilter = TransactionType.PACK_PURCHASE
                }
                HistoryFilterChip("Gifts", selectedFilter == TransactionType.GIFT_SENT) {
                    selectedFilter = TransactionType.GIFT_SENT
                }
                HistoryFilterChip("Transfers", selectedFilter == TransactionType.BALANCE_TRANSFER) {
                    selectedFilter = TransactionType.BALANCE_TRANSFER
                }
                HistoryFilterChip("Flexiplan", selectedFilter == TransactionType.FLEXIPLAN) {
                    selectedFilter = TransactionType.FLEXIPLAN
                }
            }

            if (filtered.isEmpty()) {
                Box(
                    modifier = Modifier.fillMaxSize(),
                    contentAlignment = Alignment.Center
                ) {
                    Column(horizontalAlignment = Alignment.CenterHorizontally) {
                        Icon(
                            imageVector = Icons.Rounded.History,
                            contentDescription = null,
                            tint = MaterialTheme.colorScheme.onSurfaceVariant,
                            modifier = Modifier.size(48.dp)
                        )
                        Spacer(modifier = Modifier.height(8.dp))
                        Text(
                            text = "No transactions in this category",
                            style = MaterialTheme.typography.bodyMedium,
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                    }
                }
            } else {
                LazyColumn(
                    modifier = Modifier.fillMaxSize(),
                    verticalArrangement = Arrangement.spacedBy(10.dp)
                ) {
                    items(filtered, key = { it.id }) { tx ->
                        TransactionCard(tx = tx)
                    }
                    item { Spacer(modifier = Modifier.height(16.dp)) }
                }
            }
        }
    }
}

@Composable
private fun HistoryFilterChip(label: String, selected: Boolean, onClick: () -> Unit) {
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

@Composable
private fun TransactionCard(tx: TransactionItem) {
    val icon = when (tx.type) {
        TransactionType.RECHARGE -> Icons.Rounded.AccountBalanceWallet
        TransactionType.PACK_PURCHASE -> Icons.Rounded.Language
        TransactionType.GIFT_SENT -> Icons.Rounded.CardGiftcard
        TransactionType.BALANCE_TRANSFER -> Icons.Rounded.SwapHoriz
        TransactionType.POINTS_REDEEM -> Icons.Rounded.Star
        TransactionType.EMERGENCY_LOAN -> Icons.Rounded.AccountBalanceWallet
        TransactionType.FLEXIPLAN -> Icons.Rounded.Tune
    }

    val amountPrefix = when (tx.type) {
        TransactionType.RECHARGE, TransactionType.EMERGENCY_LOAN -> "+"
        TransactionType.POINTS_REDEEM -> ""
        else -> "-"
    }

    val accentColor = when (tx.type) {
        TransactionType.RECHARGE -> GpGreenAccent
        TransactionType.GIFT_SENT -> GpOrangeAccent
        TransactionType.POINTS_REDEEM -> WalletGoldAccent
        TransactionType.FLEXIPLAN -> WalletPurpleAccent
        else -> GpCyanPrimary
    }

    WalletSurfaceCard {
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(14.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            WalletIconBadge(
                icon = icon,
                tint = accentColor,
                sizeDp = 44
            )

            Spacer(modifier = Modifier.width(12.dp))

            Column(modifier = Modifier.weight(1f)) {
                Text(
                    text = tx.title,
                    style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold)
                )
                Text(
                    text = tx.subtitle,
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )
                Spacer(modifier = Modifier.height(3.dp))
                Text(
                    text = "${tx.dateText}  |  ${tx.status}",
                    style = MaterialTheme.typography.labelSmall,
                    color = MaterialTheme.colorScheme.primary
                )
            }

            if (tx.amountBdt > 0.0) {
                Text(
                    text = String.format(Locale.US, "%sTk %.0f", amountPrefix, tx.amountBdt),
                    style = MaterialTheme.typography.titleMedium.copy(fontWeight = FontWeight.ExtraBold),
                    color = accentColor
                )
            } else {
                Surface(
                    shape = RoundedCornerShape(10.dp),
                    color = MaterialTheme.colorScheme.primaryContainer
                ) {
                    Text(
                        text = tx.status,
                        style = MaterialTheme.typography.labelSmall.copy(fontWeight = FontWeight.Bold),
                        color = MaterialTheme.colorScheme.primary,
                        modifier = Modifier.padding(horizontal = 8.dp, vertical = 4.dp)
                    )
                }
            }
        }
    }
}
