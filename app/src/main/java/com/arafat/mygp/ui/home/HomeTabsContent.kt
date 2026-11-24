package com.arafat.mygp.ui.home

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
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.rounded.HelpOutline
import androidx.compose.material.icons.automirrored.rounded.Logout
import androidx.compose.material.icons.rounded.AccountBalanceWallet
import androidx.compose.material.icons.rounded.Add
import androidx.compose.material.icons.rounded.CardGiftcard
import androidx.compose.material.icons.rounded.Casino
import androidx.compose.material.icons.rounded.CheckCircle
import androidx.compose.material.icons.rounded.ChevronRight
import androidx.compose.material.icons.rounded.Explore
import androidx.compose.material.icons.rounded.GridOn
import androidx.compose.material.icons.rounded.History
import androidx.compose.material.icons.rounded.LocalOffer
import androidx.compose.material.icons.rounded.Notifications
import androidx.compose.material.icons.rounded.Person
import androidx.compose.material.icons.rounded.Search
import androidx.compose.material.icons.rounded.Star
import androidx.compose.material.icons.rounded.SwapHoriz
import androidx.compose.material.icons.rounded.Tune
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.FilterChip
import androidx.compose.material3.FilterChipDefaults
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedCard
import androidx.compose.material3.OutlinedTextField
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
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import com.arafat.mygp.data.model.LifestyleItem
import com.arafat.mygp.data.model.OfferItem
import com.arafat.mygp.data.model.PackCategory
import com.arafat.mygp.data.model.PackItem
import com.arafat.mygp.ui.theme.GpCyanDark
import com.arafat.mygp.ui.theme.GpCyanLight
import com.arafat.mygp.ui.theme.GpCyanPrimary
import com.arafat.mygp.ui.theme.GpGreenAccent
import com.arafat.mygp.ui.theme.GpOrangeAccent
import java.util.Locale

@Composable
fun OffersTabContent(
    packs: List<PackItem>,
    specialOffers: List<OfferItem>,
    selectedCategory: PackCategory?,
    onCategorySelected: (PackCategory?) -> Unit,
    onPackClick: (String) -> Unit,
    onGiftPackClick: (String) -> Unit,
    modifier: Modifier = Modifier
) {
    var searchQuery by remember { mutableStateOf("") }

    val filteredPacks = remember(packs, selectedCategory, searchQuery) {
        packs.filter { pack ->
            val categoryMatch = selectedCategory == null || pack.category == selectedCategory
            val queryMatch = searchQuery.isBlank() ||
                pack.title.contains(searchQuery, ignoreCase = true) ||
                pack.volumeText.contains(searchQuery, ignoreCase = true)
            categoryMatch && queryMatch
        }
    }

    Column(
        modifier = modifier
            .fillMaxSize()
            .verticalScroll(rememberScrollState())
            .padding(16.dp)
    ) {
        Text(
            text = "MyGP Offers & Packs",
            style = MaterialTheme.typography.headlineSmall.copy(fontWeight = FontWeight.Bold)
        )
        Text(
            text = "Buy for yourself or gift any pack to a friend",
            style = MaterialTheme.typography.bodySmall,
            color = MaterialTheme.colorScheme.onSurfaceVariant
        )

        Spacer(modifier = Modifier.height(12.dp))

        OutlinedTextField(
            value = searchQuery,
            onValueChange = { searchQuery = it },
            placeholder = { Text("Search GB, minutes, validity...") },
            leadingIcon = { Icon(imageVector = Icons.Rounded.Search, contentDescription = null) },
            singleLine = true,
            shape = RoundedCornerShape(14.dp),
            modifier = Modifier.fillMaxWidth()
        )

        Spacer(modifier = Modifier.height(12.dp))

        Row(
            modifier = Modifier
                .fillMaxWidth()
                .horizontalScroll(rememberScrollState()),
            horizontalArrangement = Arrangement.spacedBy(8.dp)
        ) {
            OfferFilterChip("All", selectedCategory == null) { onCategorySelected(null) }
            OfferFilterChip("Internet", selectedCategory == PackCategory.INTERNET) {
                onCategorySelected(PackCategory.INTERNET)
            }
            OfferFilterChip("Voice", selectedCategory == PackCategory.MINUTE) {
                onCategorySelected(PackCategory.MINUTE)
            }
            OfferFilterChip("Bundles", selectedCategory == PackCategory.BUNDLE) {
                onCategorySelected(PackCategory.BUNDLE)
            }
            OfferFilterChip("Special", selectedCategory == PackCategory.SPECIAL_OFFER) {
                onCategorySelected(PackCategory.SPECIAL_OFFER)
            }
        }

        if (specialOffers.isNotEmpty() && searchQuery.isBlank() && selectedCategory == null) {
            Spacer(modifier = Modifier.height(16.dp))
            Text(
                text = "Exclusive My Offers",
                style = MaterialTheme.typography.titleMedium.copy(fontWeight = FontWeight.Bold)
            )
            Spacer(modifier = Modifier.height(8.dp))
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .horizontalScroll(rememberScrollState()),
                horizontalArrangement = Arrangement.spacedBy(12.dp)
            ) {
                specialOffers.forEach { offer ->
                    Card(
                        modifier = Modifier
                            .width(250.dp)
                            .clickable { offer.packId?.let(onPackClick) },
                        shape = RoundedCornerShape(18.dp),
                        colors = CardDefaults.cardColors(containerColor = Color.Transparent)
                    ) {
                        Box(
                            modifier = Modifier
                                .fillMaxWidth()
                                .background(
                                    Brush.linearGradient(listOf(GpCyanDark, GpCyanPrimary))
                                )
                                .padding(16.dp)
                        ) {
                            Column {
                                Surface(
                                    shape = RoundedCornerShape(8.dp),
                                    color = GpOrangeAccent
                                ) {
                                    Text(
                                        text = offer.discountTag,
                                        style = MaterialTheme.typography.labelSmall.copy(fontWeight = FontWeight.Bold),
                                        color = Color.White,
                                        modifier = Modifier.padding(horizontal = 8.dp, vertical = 2.dp)
                                    )
                                }
                                Spacer(modifier = Modifier.height(8.dp))
                                Text(
                                    text = offer.title,
                                    style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold),
                                    color = Color.White,
                                    maxLines = 2,
                                    overflow = TextOverflow.Ellipsis
                                )
                                Spacer(modifier = Modifier.height(4.dp))
                                Text(
                                    text = offer.description,
                                    style = MaterialTheme.typography.bodySmall,
                                    color = Color.White.copy(alpha = 0.85f),
                                    maxLines = 2,
                                    overflow = TextOverflow.Ellipsis
                                )
                            }
                        }
                    }
                }
            }
        }

        Spacer(modifier = Modifier.height(18.dp))
        Text(
            text = "Available Packs (${filteredPacks.size})",
            style = MaterialTheme.typography.titleMedium.copy(fontWeight = FontWeight.Bold)
        )
        Spacer(modifier = Modifier.height(8.dp))

        filteredPacks.forEach { pack ->
            Card(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(vertical = 5.dp)
                    .clickable { onPackClick(pack.id) },
                shape = RoundedCornerShape(16.dp),
                colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surface),
                elevation = CardDefaults.cardElevation(defaultElevation = 2.dp)
            ) {
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(14.dp),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Column(modifier = Modifier.weight(1f)) {
                        Row(
                            horizontalArrangement = Arrangement.spacedBy(6.dp),
                            verticalAlignment = Alignment.CenterVertically
                        ) {
                            pack.tagText?.let { tag ->
                                Surface(
                                    shape = RoundedCornerShape(8.dp),
                                    color = MaterialTheme.colorScheme.primaryContainer
                                ) {
                                    Text(
                                        text = tag,
                                        style = MaterialTheme.typography.labelSmall.copy(fontWeight = FontWeight.Bold),
                                        color = MaterialTheme.colorScheme.onPrimaryContainer,
                                        modifier = Modifier.padding(horizontal = 8.dp, vertical = 2.dp)
                                    )
                                }
                            }
                            Text(
                                text = "+${pack.gpPointsEarned} pts",
                                style = MaterialTheme.typography.labelSmall,
                                color = GpOrangeAccent
                            )
                        }

                        Spacer(modifier = Modifier.height(6.dp))
                        Text(
                            text = pack.title,
                            style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold)
                        )
                        Text(
                            text = "${pack.volumeText}  |  ${pack.validityText}",
                            style = MaterialTheme.typography.bodySmall,
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                    }

                    Column(horizontalAlignment = Alignment.End) {
                        Text(
                            text = String.format(Locale.US, "Tk %.0f", pack.priceBdt),
                            style = MaterialTheme.typography.titleMedium.copy(fontWeight = FontWeight.ExtraBold),
                            color = GpCyanPrimary
                        )
                        IconButton(onClick = { onGiftPackClick(pack.id) }) {
                            Icon(
                                imageVector = Icons.Rounded.CardGiftcard,
                                contentDescription = "Gift Pack",
                                tint = GpOrangeAccent
                            )
                        }
                    }
                }
            }
        }

        Spacer(modifier = Modifier.height(24.dp))
    }
}

@Composable
private fun OfferFilterChip(label: String, selected: Boolean, onClick: () -> Unit) {
    FilterChip(
        selected = selected,
        onClick = onClick,
        label = { Text(label) },
        colors = FilterChipDefaults.filterChipColors(
            selectedContainerColor = GpCyanPrimary,
            selectedLabelColor = Color.White
        )
    )
}

@Composable
fun LifestyleTabContent(
    lifestyleItems: List<LifestyleItem>,
    dailySpinClaimed: Boolean,
    onClaimDailySpin: () -> Result<String>,
    onToggleLifestyle: (String) -> Unit,
    modifier: Modifier = Modifier
) {
    var selectedItem by remember { mutableStateOf<LifestyleItem?>(null) }
    var spinMessage by remember { mutableStateOf<String?>(null) }

    Column(
        modifier = modifier
            .fillMaxSize()
            .verticalScroll(rememberScrollState())
            .padding(16.dp)
    ) {
        Text(
            text = "Lifestyle & Entertainment",
            style = MaterialTheme.typography.headlineSmall.copy(fontWeight = FontWeight.Bold)
        )
        Text(
            text = "Streaming, sports, payments and daily rewards",
            style = MaterialTheme.typography.bodySmall,
            color = MaterialTheme.colorScheme.onSurfaceVariant
        )

        Spacer(modifier = Modifier.height(14.dp))

        Card(
            modifier = Modifier.fillMaxWidth(),
            shape = RoundedCornerShape(20.dp),
            colors = CardDefaults.cardColors(containerColor = Color.Transparent)
        ) {
            Box(
                modifier = Modifier
                    .fillMaxWidth()
                    .background(
                        Brush.horizontalGradient(
                            colors = listOf(GpCyanDark, GpCyanPrimary, GpCyanLight)
                        )
                    )
                    .padding(18.dp)
            ) {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Column(modifier = Modifier.weight(1f)) {
                        Text(
                            text = "Daily Check-in Bonus",
                            style = MaterialTheme.typography.titleMedium.copy(fontWeight = FontWeight.Bold),
                            color = Color.White
                        )
                        Spacer(modifier = Modifier.height(4.dp))
                        Text(
                            text = if (dailySpinClaimed) {
                                "Today's 100 MB + 25 pts claimed!"
                            } else {
                                "Claim free 100 MB Data + 25 GP Points"
                            },
                            style = MaterialTheme.typography.bodySmall,
                            color = Color.White.copy(alpha = 0.9f)
                        )
                    }
                    Spacer(modifier = Modifier.width(10.dp))
                    Button(
                        onClick = {
                            onClaimDailySpin()
                                .onSuccess { spinMessage = it }
                                .onFailure { spinMessage = it.message }
                        },
                        enabled = !dailySpinClaimed,
                        colors = ButtonDefaults.buttonColors(
                            containerColor = GpOrangeAccent,
                            contentColor = Color.White
                        ),
                        shape = RoundedCornerShape(12.dp),
                        contentPadding = PaddingValues(horizontal = 14.dp, vertical = 8.dp)
                    ) {
                        Icon(
                            imageVector = Icons.Rounded.Casino,
                            contentDescription = null,
                            modifier = Modifier.size(18.dp)
                        )
                        Spacer(modifier = Modifier.width(6.dp))
                        Text(if (dailySpinClaimed) "Claimed" else "Claim")
                    }
                }
            }
        }

        Spacer(modifier = Modifier.height(18.dp))

        lifestyleItems.forEach { item ->
            Card(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(vertical = 5.dp)
                    .clickable { selectedItem = item },
                shape = RoundedCornerShape(16.dp),
                colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surface),
                elevation = CardDefaults.cardElevation(defaultElevation = 2.dp)
            ) {
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(14.dp),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Surface(
                        shape = RoundedCornerShape(14.dp),
                        color = MaterialTheme.colorScheme.primaryContainer,
                        modifier = Modifier.size(46.dp)
                    ) {
                        Box(contentAlignment = Alignment.Center) {
                            Icon(
                                imageVector = Icons.Rounded.Explore,
                                contentDescription = null,
                                tint = MaterialTheme.colorScheme.onPrimaryContainer
                            )
                        }
                    }

                    Spacer(modifier = Modifier.width(12.dp))

                    Column(modifier = Modifier.weight(1f)) {
                        Row(
                            horizontalArrangement = Arrangement.spacedBy(6.dp),
                            verticalAlignment = Alignment.CenterVertically
                        ) {
                            Text(
                                text = item.title,
                                style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold)
                            )
                            item.badgeText?.let { badge ->
                                Surface(
                                    shape = RoundedCornerShape(8.dp),
                                    color = GpOrangeAccent
                                ) {
                                    Text(
                                        text = badge,
                                        style = MaterialTheme.typography.labelSmall.copy(fontWeight = FontWeight.Bold),
                                        color = Color.White,
                                        modifier = Modifier.padding(horizontal = 6.dp, vertical = 1.dp)
                                    )
                                }
                            }
                        }
                        Text(
                            text = item.subtitle,
                            style = MaterialTheme.typography.bodySmall,
                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                            maxLines = 2,
                            overflow = TextOverflow.Ellipsis
                        )
                        Spacer(modifier = Modifier.height(4.dp))
                        Text(
                            text = "${item.category}  |  ${item.priceText}",
                            style = MaterialTheme.typography.labelSmall,
                            color = GpCyanPrimary
                        )
                    }

                    Spacer(modifier = Modifier.width(8.dp))

                    Surface(
                        shape = RoundedCornerShape(10.dp),
                        color = if (item.isSubscribed) {
                            GpGreenAccent.copy(alpha = 0.15f)
                        } else {
                            MaterialTheme.colorScheme.surfaceVariant
                        }
                    ) {
                        Text(
                            text = if (item.isSubscribed) "Active" else "Open",
                            style = MaterialTheme.typography.labelSmall.copy(fontWeight = FontWeight.Bold),
                            color = if (item.isSubscribed) GpGreenAccent else MaterialTheme.colorScheme.onSurfaceVariant,
                            modifier = Modifier.padding(horizontal = 10.dp, vertical = 6.dp)
                        )
                    }
                }
            }
        }

        Spacer(modifier = Modifier.height(24.dp))
    }

    selectedItem?.let { item ->
        AlertDialog(
            onDismissRequest = { selectedItem = null },
            title = { Text(item.title) },
            text = {
                Column {
                    Text(item.subtitle)
                    Spacer(modifier = Modifier.height(8.dp))
                    Text(
                        text = "Category: ${item.category}  |  Plan: ${item.priceText}",
                        style = MaterialTheme.typography.labelMedium,
                        color = GpCyanPrimary
                    )
                }
            },
            confirmButton = {
                TextButton(
                    onClick = {
                        onToggleLifestyle(item.id)
                        selectedItem = null
                    }
                ) {
                    Text(if (item.isSubscribed) "Unsubscribe" else "Activate")
                }
            },
            dismissButton = {
                TextButton(onClick = { selectedItem = null }) {
                    Text("Close")
                }
            }
        )
    }

    spinMessage?.let { msg ->
        AlertDialog(
            onDismissRequest = { spinMessage = null },
            icon = {
                Icon(
                    imageVector = Icons.Rounded.CheckCircle,
                    contentDescription = null,
                    tint = GpGreenAccent
                )
            },
            title = { Text("Daily Check-in") },
            text = { Text(msg) },
            confirmButton = {
                TextButton(onClick = { spinMessage = null }) {
                    Text("OK")
                }
            }
        )
    }
}

@Composable
fun MenuTabContent(
    uiState: HomeUiState,
    onNavigateToGiftPack: () -> Unit,
    onNavigateToBalanceTransfer: () -> Unit,
    onNavigateToFlexiplan: () -> Unit,
    onNavigateToRecharge: () -> Unit,
    onNavigateToEmergency: () -> Unit,
    onNavigateToGpPoints: () -> Unit,
    onNavigateToHistory: () -> Unit,
    onNavigateToVas: () -> Unit,
    onNavigateToNotifications: () -> Unit,
    onNavigateToProfile: () -> Unit,
    onLogout: () -> Unit,
    modifier: Modifier = Modifier
) {
    var showSupportDialog by remember { mutableStateOf(false) }
    val unreadNotifs = uiState.notifications.count { !it.isRead }

    Column(
        modifier = modifier
            .fillMaxSize()
            .verticalScroll(rememberScrollState())
            .padding(16.dp)
    ) {
        Text(
            text = "MyGP Menu",
            style = MaterialTheme.typography.headlineSmall.copy(fontWeight = FontWeight.Bold)
        )
        Spacer(modifier = Modifier.height(12.dp))

        Card(
            modifier = Modifier
                .fillMaxWidth()
                .clickable(onClick = onNavigateToProfile),
            shape = RoundedCornerShape(20.dp),
            colors = CardDefaults.cardColors(containerColor = Color.Transparent)
        ) {
            Box(
                modifier = Modifier
                    .fillMaxWidth()
                    .background(
                        Brush.horizontalGradient(listOf(GpCyanDark, GpCyanPrimary))
                    )
                    .padding(16.dp)
            ) {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Box(
                        modifier = Modifier
                            .size(50.dp)
                            .clip(CircleShape)
                            .background(Color.White.copy(alpha = 0.22f)),
                        contentAlignment = Alignment.Center
                    ) {
                        Text(
                            text = getUserInitials(uiState.user.name),
                            style = MaterialTheme.typography.titleMedium.copy(fontWeight = FontWeight.Bold),
                            color = Color.White
                        )
                    }

                    Spacer(modifier = Modifier.width(12.dp))

                    Column(modifier = Modifier.weight(1f)) {
                        Text(
                            text = uiState.user.name,
                            style = MaterialTheme.typography.titleMedium.copy(fontWeight = FontWeight.Bold),
                            color = Color.White
                        )
                        Text(
                            text = "${uiState.user.phoneNumber}  |  ${uiState.user.starStatus}",
                            style = MaterialTheme.typography.bodySmall,
                            color = Color.White.copy(alpha = 0.9f)
                        )
                    }

                    Surface(
                        shape = RoundedCornerShape(12.dp),
                        color = GpOrangeAccent,
                        modifier = Modifier.clickable(onClick = onNavigateToGpPoints)
                    ) {
                        Text(
                            text = "${uiState.user.gpPoints} pts",
                            style = MaterialTheme.typography.labelMedium.copy(fontWeight = FontWeight.Bold),
                            color = Color.White,
                            modifier = Modifier.padding(horizontal = 10.dp, vertical = 6.dp)
                        )
                    }
                }
            }
        }

        Spacer(modifier = Modifier.height(20.dp))

        MenuSectionTitle("Send Gifts & Share")
        Spacer(modifier = Modifier.height(8.dp))
        OutlinedCard(
            modifier = Modifier.fillMaxWidth(),
            shape = RoundedCornerShape(16.dp)
        ) {
            Column {
                MenuRowItem(
                    icon = Icons.Rounded.CardGiftcard,
                    iconTint = GpOrangeAccent,
                    title = "Send a Gift Pack",
                    subtitle = "Gift internet, minutes or combo packs to friends",
                    badgeText = "Popular",
                    onClick = onNavigateToGiftPack
                )
                HorizontalDivider()
                MenuRowItem(
                    icon = Icons.Rounded.SwapHoriz,
                    iconTint = GpCyanPrimary,
                    title = "Balance Share",
                    subtitle = "Transfer Tk 10 - Tk 500 to another GP number",
                    onClick = onNavigateToBalanceTransfer
                )
                HorizontalDivider()
                MenuRowItem(
                    icon = Icons.Rounded.Tune,
                    iconTint = GpGreenAccent,
                    title = "Custom Flexiplan Gift",
                    subtitle = "Create a custom data & voice plan for someone",
                    onClick = onNavigateToFlexiplan
                )
            }
        }

        Spacer(modifier = Modifier.height(18.dp))

        MenuSectionTitle("Account & Balance")
        Spacer(modifier = Modifier.height(8.dp))
        OutlinedCard(
            modifier = Modifier.fillMaxWidth(),
            shape = RoundedCornerShape(16.dp)
        ) {
            Column {
                MenuRowItem(
                    icon = Icons.Rounded.Add,
                    iconTint = GpOrangeAccent,
                    title = "Mobile Recharge",
                    subtitle = String.format(Locale.US, "Current balance: Tk %.2f", uiState.balanceInfo.mainBalanceBdt),
                    onClick = onNavigateToRecharge
                )
                HorizontalDivider()
                MenuRowItem(
                    icon = Icons.Rounded.AccountBalanceWallet,
                    iconTint = GpCyanPrimary,
                    title = "Emergency Balance",
                    subtitle = String.format(Locale.US, "Current due: Tk %.0f", uiState.balanceInfo.emergencyBalanceBdt),
                    onClick = onNavigateToEmergency
                )
                HorizontalDivider()
                MenuRowItem(
                    icon = Icons.Rounded.Star,
                    iconTint = GpOrangeAccent,
                    title = "GP Points & Star Rewards",
                    subtitle = "Redeem ${uiState.user.gpPoints} points for free GB & deals",
                    onClick = onNavigateToGpPoints
                )
                HorizontalDivider()
                MenuRowItem(
                    icon = Icons.Rounded.History,
                    iconTint = GpCyanPrimary,
                    title = "Usage & Recharge History",
                    subtitle = "${uiState.transactions.size} recent transactions",
                    onClick = onNavigateToHistory
                )
            }
        }

        Spacer(modifier = Modifier.height(18.dp))

        MenuSectionTitle("SIM, Services & Support")
        Spacer(modifier = Modifier.height(8.dp))
        OutlinedCard(
            modifier = Modifier.fillMaxWidth(),
            shape = RoundedCornerShape(16.dp)
        ) {
            Column {
                MenuRowItem(
                    icon = Icons.Rounded.GridOn,
                    iconTint = GpCyanPrimary,
                    title = "Welcome Tune & VAS",
                    subtitle = "${uiState.vasServices.count { it.isActive }} active services",
                    onClick = onNavigateToVas
                )
                HorizontalDivider()
                MenuRowItem(
                    icon = Icons.Rounded.Person,
                    iconTint = GpGreenAccent,
                    title = "My Account & F&F Numbers",
                    subtitle = "${uiState.fnfNumbers.size} saved F&F contacts",
                    onClick = onNavigateToProfile
                )
                HorizontalDivider()
                MenuRowItem(
                    icon = Icons.Rounded.Notifications,
                    iconTint = GpOrangeAccent,
                    title = "Notifications",
                    subtitle = if (unreadNotifs > 0) "$unreadNotifs unread alerts" else "All caught up",
                    badgeText = if (unreadNotifs > 0) "$unreadNotifs" else null,
                    onClick = onNavigateToNotifications
                )
                HorizontalDivider()
                MenuRowItem(
                    icon = Icons.AutoMirrored.Rounded.HelpOutline,
                    iconTint = GpCyanPrimary,
                    title = "Help & Support (121)",
                    subtitle = "24/7 digital assistant and FAQs",
                    onClick = { showSupportDialog = true }
                )
                HorizontalDivider()
                MenuRowItem(
                    icon = Icons.AutoMirrored.Rounded.Logout,
                    iconTint = MaterialTheme.colorScheme.error,
                    title = "Log Out",
                    subtitle = "Sign out of ${uiState.user.phoneNumber}",
                    onClick = onLogout
                )
            }
        }

        Spacer(modifier = Modifier.height(24.dp))
    }

    if (showSupportDialog) {
        AlertDialog(
            onDismissRequest = { showSupportDialog = false },
            title = { Text("MyGP Help & Support") },
            text = {
                Text(
                    "Helpline: Dial 121 (24/7)\n" +
                        "Balance Check: *566#\n" +
                        "Internet Balance: *121*1*4#\n" +
                        "Emergency Loan: *121*1*3#\n\n" +
                        "Tip: Use Send a Gift Pack or Balance Share from the Menu tab anytime."
                )
            },
            confirmButton = {
                TextButton(onClick = { showSupportDialog = false }) {
                    Text("Close")
                }
            }
        )
    }
}

@Composable
private fun MenuSectionTitle(title: String) {
    Text(
        text = title,
        style = MaterialTheme.typography.titleMedium.copy(fontWeight = FontWeight.Bold),
        color = MaterialTheme.colorScheme.onBackground
    )
}

@Composable
private fun MenuRowItem(
    icon: ImageVector,
    iconTint: Color,
    title: String,
    subtitle: String,
    onClick: () -> Unit,
    badgeText: String? = null
) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .clickable(onClick = onClick)
            .padding(horizontal = 14.dp, vertical = 14.dp),
        verticalAlignment = Alignment.CenterVertically
    ) {
        Surface(
            shape = CircleShape,
            color = iconTint.copy(alpha = 0.14f),
            modifier = Modifier.size(40.dp)
        ) {
            Box(contentAlignment = Alignment.Center) {
                Icon(
                    imageVector = icon,
                    contentDescription = null,
                    tint = iconTint,
                    modifier = Modifier.size(20.dp)
                )
            }
        }

        Spacer(modifier = Modifier.width(12.dp))

        Column(modifier = Modifier.weight(1f)) {
            Text(
                text = title,
                style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.SemiBold)
            )
            Text(
                text = subtitle,
                style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis
            )
        }

        if (badgeText != null) {
            Surface(
                shape = RoundedCornerShape(10.dp),
                color = GpOrangeAccent,
                modifier = Modifier.padding(end = 6.dp)
            ) {
                Text(
                    text = badgeText,
                    style = MaterialTheme.typography.labelSmall.copy(fontWeight = FontWeight.Bold),
                    color = Color.White,
                    modifier = Modifier.padding(horizontal = 8.dp, vertical = 2.dp)
                )
            }
        }

        Icon(
            imageVector = Icons.Rounded.ChevronRight,
            contentDescription = null,
            tint = MaterialTheme.colorScheme.onSurfaceVariant
        )
    }
}
