package com.arafat.mygp.ui.home

import android.content.res.Configuration
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.tween
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.Canvas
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
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.grid.GridCells
import androidx.compose.foundation.lazy.grid.LazyVerticalGrid
import androidx.compose.foundation.lazy.grid.items
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.rounded.ArrowForward
import androidx.compose.material.icons.rounded.AccountBalanceWallet
import androidx.compose.material.icons.rounded.Add
import androidx.compose.material.icons.rounded.Call
import androidx.compose.material.icons.rounded.CardGiftcard
import androidx.compose.material.icons.rounded.Explore
import androidx.compose.material.icons.rounded.GridOn
import androidx.compose.material.icons.rounded.History
import androidx.compose.material.icons.rounded.Home
import androidx.compose.material.icons.rounded.Language
import androidx.compose.material.icons.rounded.LocalOffer
import androidx.compose.material.icons.rounded.Menu
import androidx.compose.material.icons.rounded.Notifications
import androidx.compose.material.icons.rounded.Refresh
import androidx.compose.material.icons.rounded.Star
import androidx.compose.material.icons.rounded.SwapHoriz
import androidx.compose.material.icons.rounded.Tune
import androidx.compose.material.icons.rounded.Visibility
import androidx.compose.material.icons.rounded.VisibilityOff
import androidx.compose.material.icons.rounded.Widgets
import androidx.compose.material3.Badge
import androidx.compose.material3.BadgedBox
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.NavigationBar
import androidx.compose.material3.NavigationBarItem
import androidx.compose.material3.NavigationBarItemDefaults
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.arafat.mygp.data.model.BalanceInfo
import com.arafat.mygp.data.model.PackCategory
import com.arafat.mygp.data.model.PackItem
import com.arafat.mygp.data.model.QuickAction
import com.arafat.mygp.data.model.TransactionItem
import com.arafat.mygp.data.model.TransactionType
import com.arafat.mygp.data.model.User
import com.arafat.mygp.ui.components.WalletGradientCard
import com.arafat.mygp.ui.components.WalletIconBadge
import com.arafat.mygp.ui.components.WalletPillAction
import com.arafat.mygp.ui.components.WalletSurfaceCard
import com.arafat.mygp.ui.flexiplan.FlexiplanContent
import com.arafat.mygp.ui.theme.GpCyanDark
import com.arafat.mygp.ui.theme.GpCyanPrimary
import com.arafat.mygp.ui.theme.GpGreenAccent
import com.arafat.mygp.ui.theme.GpOrangeAccent
import com.arafat.mygp.ui.theme.MYGPTheme
import com.arafat.mygp.ui.theme.WalletBlueElectric
import com.arafat.mygp.ui.theme.WalletNavyDeep
import com.arafat.mygp.ui.theme.WalletNavyMid
import java.util.Calendar
import java.util.Locale

@Composable
fun HomeRoute(
    viewModel: HomeViewModel,
    onNavigateToRecharge: () -> Unit,
    onNavigateToFlexiplan: () -> Unit,
    onNavigateToHistory: () -> Unit,
    onNavigateToPackDetail: (String) -> Unit,
    onNavigateToGiftPack: (String?) -> Unit = {},
    onNavigateToBalanceTransfer: () -> Unit = {},
    onNavigateToGpPoints: () -> Unit = {},
    onNavigateToEmergency: () -> Unit = {},
    onNavigateToVas: () -> Unit = {},
    onNavigateToNotifications: () -> Unit = {},
    onNavigateToProfile: () -> Unit = {},
    onLogout: () -> Unit = {},
    modifier: Modifier = Modifier,
) {
    val uiState by viewModel.uiState.collectAsStateWithLifecycle()

    HomeScreen(
        uiState = uiState,
        onActionClick = { actionId ->
            when (actionId) {
                "flexiplan" -> onNavigateToFlexiplan()
                "internet" -> viewModel.selectOfferCategory(PackCategory.INTERNET)
                "minute" -> viewModel.selectOfferCategory(PackCategory.MINUTE)
                "offers" -> viewModel.selectOfferCategory(null)
                "history" -> onNavigateToHistory()
                "points" -> onNavigateToGpPoints()
                "emergency" -> onNavigateToEmergency()
                "services" -> onNavigateToVas()
                else -> viewModel.selectTab(4)
            }
        },
        onTabSelected = viewModel::selectTab,
        onRefreshBalance = viewModel::refreshBalance,
        onRechargeClick = onNavigateToRecharge,
        onPackClick = onNavigateToPackDetail,
        onGiftPackClick = onNavigateToGiftPack,
        onSelectOfferCategory = viewModel::selectOfferCategory,
        onPurchaseFlexiplan = viewModel::purchaseFlexiplan,
        onClaimDailySpin = viewModel::claimDailySpinBonus,
        onToggleLifestyle = viewModel::toggleLifestyleSubscription,
        onNavigateToBalanceTransfer = onNavigateToBalanceTransfer,
        onNavigateToFlexiplan = onNavigateToFlexiplan,
        onNavigateToEmergency = onNavigateToEmergency,
        onNavigateToGpPoints = onNavigateToGpPoints,
        onNavigateToHistory = onNavigateToHistory,
        onNavigateToVas = onNavigateToVas,
        onNavigateToNotifications = onNavigateToNotifications,
        onNavigateToProfile = onNavigateToProfile,
        onLogout = onLogout,
        modifier = modifier,
    )
}

@Composable
fun HomeScreen(
    uiState: HomeUiState,
    onActionClick: (String) -> Unit,
    onTabSelected: (Int) -> Unit,
    onRefreshBalance: () -> Unit,
    onRechargeClick: () -> Unit,
    modifier: Modifier = Modifier,
    onPackClick: (String) -> Unit = {},
    onGiftPackClick: (String?) -> Unit = {},
    onSelectOfferCategory: (PackCategory?) -> Unit = {},
    onPurchaseFlexiplan: (Int, Int, Int, Int, Double, String?) -> Result<String> = { _, _, _, _, _, _ -> Result.success("") },
    onClaimDailySpin: () -> Result<String> = { Result.success("") },
    onToggleLifestyle: (String) -> Unit = {},
    onNavigateToBalanceTransfer: () -> Unit = {},
    onNavigateToFlexiplan: () -> Unit = {},
    onNavigateToEmergency: () -> Unit = {},
    onNavigateToGpPoints: () -> Unit = {},
    onNavigateToHistory: () -> Unit = {},
    onNavigateToVas: () -> Unit = {},
    onNavigateToNotifications: () -> Unit = {},
    onNavigateToProfile: () -> Unit = {},
    onLogout: () -> Unit = {},
) {
    val scrollState = rememberScrollState()

    Scaffold(
        modifier = modifier.fillMaxSize(),
        bottomBar = {
            MyGpBottomNavBar(
                selectedTab = uiState.selectedTab,
                onTabSelected = onTabSelected,
            )
        }
    ) { innerPadding ->
        when (uiState.selectedTab) {
            1 -> {
                val displayPacks = uiState.allPacks.ifEmpty { uiState.featuredPacks }
                OffersTabContent(
                    packs = displayPacks,
                    specialOffers = uiState.specialOffers,
                    selectedCategory = uiState.selectedOfferCategory,
                    onCategorySelected = onSelectOfferCategory,
                    onPackClick = onPackClick,
                    onGiftPackClick = { packId -> onGiftPackClick(packId) },
                    modifier = Modifier.padding(innerPadding)
                )
            }
            2 -> {
                FlexiplanContent(
                    mainBalanceBdt = uiState.balanceInfo.mainBalanceBdt,
                    fnfNumbers = uiState.fnfNumbers,
                    onPurchaseFlexiplan = onPurchaseFlexiplan,
                    modifier = Modifier.padding(innerPadding)
                )
            }
            3 -> {
                LifestyleTabContent(
                    lifestyleItems = uiState.lifestyleItems,
                    dailySpinClaimed = uiState.dailySpinClaimed,
                    onClaimDailySpin = onClaimDailySpin,
                    onToggleLifestyle = onToggleLifestyle,
                    modifier = Modifier.padding(innerPadding)
                )
            }
            4 -> {
                MenuTabContent(
                    uiState = uiState,
                    onNavigateToGiftPack = { onGiftPackClick(null) },
                    onNavigateToBalanceTransfer = onNavigateToBalanceTransfer,
                    onNavigateToFlexiplan = onNavigateToFlexiplan,
                    onNavigateToRecharge = onRechargeClick,
                    onNavigateToEmergency = onNavigateToEmergency,
                    onNavigateToGpPoints = onNavigateToGpPoints,
                    onNavigateToHistory = onNavigateToHistory,
                    onNavigateToVas = onNavigateToVas,
                    onNavigateToNotifications = onNavigateToNotifications,
                    onNavigateToProfile = onNavigateToProfile,
                    onLogout = onLogout,
                    modifier = Modifier.padding(innerPadding)
                )
            }
            else -> {
                Column(
                    modifier = Modifier
                        .fillMaxSize()
                        .padding(innerPadding)
                        .verticalScroll(scrollState)
                ) {
                    HomeHeader(
                        user = uiState.user,
                        unreadNotificationCount = uiState.notifications.count { !it.isRead },
                        onProfileClick = onNavigateToProfile,
                        onNotificationClick = onNavigateToNotifications
                    )

                    Spacer(modifier = Modifier.height(16.dp))

                    HeroCard(
                        balanceInfo = uiState.balanceInfo,
                        phoneNumber = uiState.user.phoneNumber,
                        onRechargeClick = onRechargeClick,
                        onRefreshClick = onRefreshBalance,
                        onGiftClick = { onGiftPackClick(null) },
                        onShareClick = onNavigateToBalanceTransfer,
                        modifier = Modifier.padding(horizontal = 16.dp)
                    )

                    Spacer(modifier = Modifier.height(20.dp))

                    UsageDashboard(
                        balanceInfo = uiState.balanceInfo,
                        modifier = Modifier.padding(horizontal = 16.dp)
                    )

                    Spacer(modifier = Modifier.height(22.dp))

                    QuickServices(
                        quickActions = uiState.quickActions,
                        onActionClick = onActionClick,
                        modifier = Modifier.padding(horizontal = 16.dp)
                    )

                    if (uiState.transactions.isNotEmpty()) {
                        Spacer(modifier = Modifier.height(22.dp))
                        RecentActivityPreview(
                            transactions = uiState.transactions,
                            onSeeAllClick = onNavigateToHistory,
                            modifier = Modifier.padding(horizontal = 16.dp)
                        )
                    }

                    if (uiState.featuredPacks.isNotEmpty()) {
                        Spacer(modifier = Modifier.height(22.dp))
                        FeaturedPacksSection(
                            packs = uiState.featuredPacks,
                            onPackClick = onPackClick,
                            onSeeAllClick = { onTabSelected(1) },
                            modifier = Modifier.padding(horizontal = 16.dp)
                        )
                    }

                    Spacer(modifier = Modifier.height(24.dp))
                }
            }
        }
    }
}

@Composable
fun HomeHeader(
    user: User,
    unreadNotificationCount: Int = 1,
    onProfileClick: () -> Unit,
    onNotificationClick: () -> Unit,
    modifier: Modifier = Modifier
) {
    val greeting = remember {
        when (Calendar.getInstance()[Calendar.HOUR_OF_DAY]) {
            in 4..11 -> "Good morning"
            in 12..16 -> "Good afternoon"
            else -> "Good evening"
        }
    }

    val firstName = remember(user.name) {
        user.name.substringBefore(" ")
    }

    Row(
        modifier = modifier
            .fillMaxWidth()
            .padding(top = 16.dp, start = 16.dp, end = 16.dp),
        horizontalArrangement = Arrangement.SpaceBetween,
        verticalAlignment = Alignment.CenterVertically
    ) {
        Row(
            verticalAlignment = Alignment.CenterVertically
        ) {
            Box(
                modifier = Modifier
                    .size(48.dp)
                    .clip(CircleShape)
                    .background(
                        Brush.linearGradient(
                            colors = listOf(GpCyanPrimary, GpCyanDark)
                        )
                    )
                    .clickable(onClick = onProfileClick),
                contentAlignment = Alignment.Center
            ) {
                Text(
                    text = getUserInitials(user.name),
                    style = MaterialTheme.typography.titleMedium.copy(
                        fontWeight = FontWeight.Bold,
                        color = Color.White
                    )
                )
            }

            Spacer(modifier = Modifier.width(12.dp))

            Column {
                Text(
                    text = "$greeting, $firstName",
                    style = MaterialTheme.typography.titleMedium.copy(
                        fontWeight = FontWeight.Bold
                    ),
                    color = MaterialTheme.colorScheme.onBackground
                )

                Spacer(modifier = Modifier.height(2.dp))

                Surface(
                    shape = RoundedCornerShape(12.dp),
                    color = MaterialTheme.colorScheme.tertiaryContainer,
                    modifier = Modifier.clip(RoundedCornerShape(12.dp))
                ) {
                    Row(
                        modifier = Modifier.padding(horizontal = 8.dp, vertical = 2.dp),
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Icon(
                            imageVector = Icons.Rounded.Star,
                            contentDescription = null,
                            tint = GpOrangeAccent,
                            modifier = Modifier.size(14.dp)
                        )
                        Spacer(modifier = Modifier.width(4.dp))
                        Text(
                            text = user.starStatus,
                            style = MaterialTheme.typography.labelSmall.copy(
                                fontWeight = FontWeight.SemiBold
                            ),
                            color = MaterialTheme.colorScheme.onTertiaryContainer
                        )
                    }
                }
            }
        }

        IconButton(onClick = onNotificationClick) {
            BadgedBox(
                badge = {
                    if (unreadNotificationCount > 0) {
                        Badge(containerColor = GpOrangeAccent) {
                            Text(text = unreadNotificationCount.toString())
                        }
                    }
                }
            ) {
                Icon(
                    imageVector = Icons.Rounded.Notifications,
                    contentDescription = "Notifications",
                    tint = MaterialTheme.colorScheme.onBackground
                )
            }
        }
    }
}

@Composable
fun HeroCard(
    balanceInfo: BalanceInfo,
    onRechargeClick: () -> Unit,
    onRefreshClick: () -> Unit,
    modifier: Modifier = Modifier,
    phoneNumber: String = "01700000000",
    onGiftClick: () -> Unit = {},
    onShareClick: () -> Unit = {},
) {
    var balanceVisible by remember { mutableStateOf(true) }

    WalletGradientCard(
        modifier = modifier,
        colors = listOf(WalletNavyDeep, WalletNavyMid, WalletBlueElectric)
    ) {
        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.CenterVertically
        ) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                Text(
                    text = "MYGP WALLET",
                    style = MaterialTheme.typography.labelSmall.copy(
                        fontWeight = FontWeight.Bold,
                        letterSpacing = 1.sp
                    ),
                    color = Color.White.copy(alpha = 0.72f)
                )
                Spacer(modifier = Modifier.width(6.dp))
                IconButton(
                    onClick = onRefreshClick,
                    modifier = Modifier.size(24.dp)
                ) {
                    Icon(
                        imageVector = Icons.Rounded.Refresh,
                        contentDescription = "Refresh Balance",
                        tint = Color.White.copy(alpha = 0.85f),
                        modifier = Modifier.size(16.dp)
                    )
                }
            }

            Surface(
                shape = RoundedCornerShape(12.dp),
                color = Color.White.copy(alpha = 0.16f)
            ) {
                Text(
                    text = "PREPAID  |  $phoneNumber",
                    style = MaterialTheme.typography.labelSmall.copy(fontWeight = FontWeight.SemiBold),
                    color = Color.White,
                    modifier = Modifier.padding(horizontal = 10.dp, vertical = 4.dp)
                )
            }
        }

        Spacer(modifier = Modifier.height(14.dp))

        Row(
            verticalAlignment = Alignment.CenterVertically
        ) {
            Text(
                text = if (balanceVisible) {
                    String.format(Locale.US, "Tk %.2f", balanceInfo.mainBalanceBdt)
                } else {
                    "Tk ****.**"
                },
                style = MaterialTheme.typography.headlineLarge.copy(
                    fontWeight = FontWeight.ExtraBold,
                    fontSize = 34.sp
                ),
                color = Color.White
            )
            Spacer(modifier = Modifier.width(8.dp))
            IconButton(
                onClick = { balanceVisible = !balanceVisible },
                modifier = Modifier.size(28.dp)
            ) {
                Icon(
                    imageVector = if (balanceVisible) Icons.Rounded.Visibility else Icons.Rounded.VisibilityOff,
                    contentDescription = "Toggle Balance",
                    tint = Color.White.copy(alpha = 0.8f),
                    modifier = Modifier.size(18.dp)
                )
            }
        }

        Spacer(modifier = Modifier.height(4.dp))

        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.CenterVertically
        ) {
            Text(
                text = balanceInfo.mainBalanceExpiry,
                style = MaterialTheme.typography.bodySmall,
                color = Color.White.copy(alpha = 0.78f)
            )
            if (balanceInfo.emergencyBalanceBdt > 0) {
                Text(
                    text = String.format(Locale.US, "Due: Tk %.0f", balanceInfo.emergencyBalanceBdt),
                    style = MaterialTheme.typography.labelSmall.copy(fontWeight = FontWeight.Bold),
                    color = GpOrangeAccent
                )
            }
        }

        Spacer(modifier = Modifier.height(18.dp))

        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.spacedBy(10.dp)
        ) {
            WalletPillAction(
                label = "Top Up",
                icon = Icons.Rounded.Add,
                onClick = onRechargeClick,
                containerColor = GpOrangeAccent,
                contentColor = Color.White,
                modifier = Modifier.weight(1f)
            )
            WalletPillAction(
                label = "Gift",
                icon = Icons.Rounded.CardGiftcard,
                onClick = onGiftClick,
                containerColor = Color.White.copy(alpha = 0.18f),
                contentColor = Color.White,
                modifier = Modifier.weight(1f)
            )
            WalletPillAction(
                label = "Share",
                icon = Icons.Rounded.SwapHoriz,
                onClick = onShareClick,
                containerColor = Color.White.copy(alpha = 0.18f),
                contentColor = Color.White,
                modifier = Modifier.weight(1f)
            )
        }
    }
}

@Composable
fun UsageDashboard(
    balanceInfo: BalanceInfo,
    modifier: Modifier = Modifier
) {
    Column(modifier = modifier.fillMaxWidth()) {
        Text(
            text = "Usage Dashboard",
            style = MaterialTheme.typography.titleMedium.copy(
                fontWeight = FontWeight.Bold
            ),
            color = MaterialTheme.colorScheme.onBackground
        )

        Spacer(modifier = Modifier.height(12.dp))

        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.spacedBy(10.dp)
        ) {
            val internetRatio = remember(balanceInfo.internetVolumeMb, balanceInfo.totalInternetMb) {
                if (balanceInfo.totalInternetMb > 0) {
                    (balanceInfo.internetVolumeMb / balanceInfo.totalInternetMb).toFloat().coerceIn(0f, 1f)
                } else 0.45f
            }

            val minuteRatio = remember(balanceInfo.minutesRemaining, balanceInfo.totalMinutes) {
                if (balanceInfo.totalMinutes > 0) {
                    (balanceInfo.minutesRemaining.toFloat() / balanceInfo.totalMinutes.toFloat()).coerceIn(0f, 1f)
                } else 0.60f
            }

            val smsRatio = remember(balanceInfo.smsRemaining, balanceInfo.totalSms) {
                if (balanceInfo.totalSms > 0) {
                    (balanceInfo.smsRemaining.toFloat() / balanceInfo.totalSms.toFloat()).coerceIn(0f, 1f)
                } else 0.90f
            }

            UsageMetricCard(
                title = "Data",
                valueText = "${String.format(Locale.US, "%.1f", balanceInfo.internetVolumeMb / 1024.0)} GB",
                totalText = "/ 10 GB",
                expiryText = balanceInfo.internetExpiry,
                progress = internetRatio,
                progressColor = GpCyanPrimary,
                icon = Icons.Rounded.Language,
                modifier = Modifier.weight(1f)
            )

            UsageMetricCard(
                title = "Voice",
                valueText = balanceInfo.minutesRemaining.toString(),
                totalText = "/ ${balanceInfo.totalMinutes} Mins",
                expiryText = balanceInfo.minutesExpiry,
                progress = minuteRatio,
                progressColor = GpGreenAccent,
                icon = Icons.Rounded.Call,
                modifier = Modifier.weight(1f)
            )

            UsageMetricCard(
                title = "SMS",
                valueText = balanceInfo.smsRemaining.toString(),
                totalText = "/ ${balanceInfo.totalSms} SMS",
                expiryText = balanceInfo.smsExpiry,
                progress = smsRatio,
                progressColor = GpOrangeAccent,
                icon = Icons.Rounded.LocalOffer,
                modifier = Modifier.weight(1f)
            )
        }
    }
}

@Composable
fun UsageMetricCard(
    title: String,
    valueText: String,
    totalText: String,
    expiryText: String,
    progress: Float,
    progressColor: Color,
    icon: ImageVector,
    modifier: Modifier = Modifier
) {
    var animatedProgress by remember { mutableFloatStateOf(0f) }

    val currentProgress by animateFloatAsState(
        targetValue = animatedProgress,
        animationSpec = tween(durationMillis = 800),
        label = "progressAnimation"
    )

    LaunchedEffect(progress) {
        animatedProgress = progress
    }

    WalletSurfaceCard(modifier = modifier) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(12.dp),
            horizontalAlignment = Alignment.CenterHorizontally
        ) {
            Text(
                text = title,
                style = MaterialTheme.typography.labelMedium.copy(
                    fontWeight = FontWeight.SemiBold
                ),
                color = MaterialTheme.colorScheme.onSurfaceVariant
            )

            Spacer(modifier = Modifier.height(10.dp))

            Box(
                modifier = Modifier.size(64.dp),
                contentAlignment = Alignment.Center
            ) {
                val trackColor = progressColor.copy(alpha = 0.15f)

                Canvas(modifier = Modifier.fillMaxSize()) {
                    val strokeWidth = 6.dp.toPx()
                    drawCircle(
                        color = trackColor,
                        style = Stroke(width = strokeWidth)
                    )
                }

                CircularProgressIndicator(
                    progress = { currentProgress },
                    modifier = Modifier.fillMaxSize(),
                    color = progressColor,
                    strokeWidth = 6.dp,
                    trackColor = Color.Transparent,
                    strokeCap = StrokeCap.Round
                )

                Icon(
                    imageVector = icon,
                    contentDescription = null,
                    tint = progressColor,
                    modifier = Modifier.size(24.dp)
                )
            }

            Spacer(modifier = Modifier.height(10.dp))

            Text(
                text = valueText,
                style = MaterialTheme.typography.titleSmall.copy(
                    fontWeight = FontWeight.Bold
                ),
                color = MaterialTheme.colorScheme.onSurface,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis
            )

            Text(
                text = totalText,
                style = MaterialTheme.typography.labelSmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis
            )

            Spacer(modifier = Modifier.height(4.dp))

            Text(
                text = expiryText,
                style = MaterialTheme.typography.labelSmall.copy(
                    fontSize = 10.sp
                ),
                color = MaterialTheme.colorScheme.primary,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis
            )
        }
    }
}

@Composable
fun QuickServices(
    quickActions: List<QuickAction>,
    onActionClick: (String) -> Unit,
    modifier: Modifier = Modifier
) {
    Column(modifier = modifier.fillMaxWidth()) {
        Text(
            text = "Quick Services",
            style = MaterialTheme.typography.titleMedium.copy(
                fontWeight = FontWeight.Bold
            ),
            color = MaterialTheme.colorScheme.onBackground
        )

        Spacer(modifier = Modifier.height(12.dp))

        val displayActions = remember(quickActions) {
            quickActions.ifEmpty {
                listOf(
                    QuickAction("flexiplan", "Flexiplan", "Tune", badgeText = "Custom"),
                    QuickAction("internet", "Internet Packs", "Language", badgeText = "Packs"),
                    QuickAction("history", "History", "History", badgeText = null),
                    QuickAction("points", "GP Points", "Stars", badgeText = "2.4K"),
                    QuickAction("emergency", "Emergency Bal", "AccountBalanceWallet", badgeText = "Tk 20"),
                    QuickAction("offers", "Offers / Packs", "LocalOffer", badgeText = "Hot"),
                    QuickAction("minute", "Voice Packs", "Call", badgeText = null),
                    QuickAction("services", "VAS", "GridOn", badgeText = null)
                )
            }
        }

        val rows = (displayActions.size + 3) / 4
        val gridHeight = (rows * 105).dp

        LazyVerticalGrid(
            columns = GridCells.Fixed(4),
            modifier = Modifier
                .fillMaxWidth()
                .height(gridHeight),
            horizontalArrangement = Arrangement.spacedBy(10.dp),
            verticalArrangement = Arrangement.spacedBy(10.dp),
            userScrollEnabled = false
        ) {
            items(displayActions, key = { it.id }) { action ->
                QuickServiceItem(
                    action = action,
                    onClick = { onActionClick(action.id) }
                )
            }
        }
    }
}

@Composable
fun QuickServiceItem(
    action: QuickAction,
    onClick: () -> Unit,
    modifier: Modifier = Modifier
) {
    val icon = remember(action.iconName) {
        getQuickActionIcon(action.iconName)
    }

    Surface(
        modifier = modifier
            .fillMaxWidth()
            .clip(RoundedCornerShape(18.dp))
            .clickable(onClick = onClick),
        shape = RoundedCornerShape(18.dp),
        color = MaterialTheme.colorScheme.surface,
        border = BorderStroke(1.dp, MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.6f))
    ) {
        Box(modifier = Modifier.padding(8.dp)) {
            Column(
                horizontalAlignment = Alignment.CenterHorizontally,
                verticalArrangement = Arrangement.Center,
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(vertical = 4.dp)
            ) {
                WalletIconBadge(
                    icon = icon,
                    tint = GpCyanPrimary,
                    sizeDp = 42
                )

                Spacer(modifier = Modifier.height(6.dp))

                Text(
                    text = action.title,
                    style = MaterialTheme.typography.labelSmall.copy(
                        fontWeight = FontWeight.SemiBold,
                        fontSize = 11.sp
                    ),
                    color = MaterialTheme.colorScheme.onSurface,
                    textAlign = TextAlign.Center,
                    maxLines = 2,
                    overflow = TextOverflow.Ellipsis
                )
            }

            if (action.badgeText != null) {
                Surface(
                    shape = RoundedCornerShape(8.dp),
                    color = GpOrangeAccent,
                    modifier = Modifier.align(Alignment.TopEnd)
                ) {
                    Text(
                        text = action.badgeText,
                        style = MaterialTheme.typography.labelSmall.copy(
                            fontSize = 9.sp,
                            fontWeight = FontWeight.Bold
                        ),
                        color = Color.White,
                        modifier = Modifier.padding(horizontal = 5.dp, vertical = 1.dp)
                    )
                }
            }
        }
    }
}

@Composable
fun RecentActivityPreview(
    transactions: List<TransactionItem>,
    onSeeAllClick: () -> Unit,
    modifier: Modifier = Modifier
) {
    Column(modifier = modifier.fillMaxWidth()) {
        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.CenterVertically
        ) {
            Text(
                text = "Recent Activity",
                style = MaterialTheme.typography.titleMedium.copy(fontWeight = FontWeight.Bold),
                color = MaterialTheme.colorScheme.onBackground
            )
            TextButton(onClick = onSeeAllClick) {
                Text(
                    text = "See All",
                    style = MaterialTheme.typography.labelMedium.copy(fontWeight = FontWeight.SemiBold),
                    color = MaterialTheme.colorScheme.primary
                )
                Spacer(modifier = Modifier.width(2.dp))
                Icon(
                    imageVector = Icons.AutoMirrored.Rounded.ArrowForward,
                    contentDescription = null,
                    modifier = Modifier.size(16.dp)
                )
            }
        }

        Spacer(modifier = Modifier.height(6.dp))

        WalletSurfaceCard {
            transactions.take(2).forEachIndexed { index, tx ->
                val isCredit = tx.type == TransactionType.RECHARGE || tx.type == TransactionType.EMERGENCY_LOAN
                val amountColor = if (isCredit) GpGreenAccent else MaterialTheme.colorScheme.onSurface
                val prefix = if (isCredit) "+" else "-"
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .clickable(onClick = onSeeAllClick)
                        .padding(horizontal = 16.dp, vertical = 14.dp),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Row(
                        modifier = Modifier.weight(1f),
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        WalletIconBadge(
                            icon = if (tx.type == TransactionType.GIFT_SENT) Icons.Rounded.CardGiftcard else Icons.Rounded.History,
                            tint = if (isCredit) GpGreenAccent else GpCyanPrimary,
                            sizeDp = 40
                        )
                        Spacer(modifier = Modifier.width(12.dp))
                        Column {
                            Text(
                                text = tx.title,
                                style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.SemiBold),
                                maxLines = 1,
                                overflow = TextOverflow.Ellipsis
                            )
                            Text(
                                text = tx.dateText,
                                style = MaterialTheme.typography.bodySmall,
                                color = MaterialTheme.colorScheme.onSurfaceVariant
                            )
                        }
                    }
                    if (tx.amountBdt > 0.0) {
                        Text(
                            text = String.format(Locale.US, "%sTk %.0f", prefix, tx.amountBdt),
                            style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold),
                            color = amountColor
                        )
                    }
                }
                if (index == 0 && transactions.size > 1) {
                    HorizontalDivider(
                        color = MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.5f),
                        modifier = Modifier.padding(horizontal = 16.dp)
                    )
                }
            }
        }
    }
}

@Composable
fun FeaturedPacksSection(
    packs: List<PackItem>,
    onPackClick: (String) -> Unit,
    onSeeAllClick: () -> Unit = {},
    modifier: Modifier = Modifier
) {
    Column(modifier = modifier.fillMaxWidth()) {
        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.CenterVertically
        ) {
            Text(
                text = "Featured Packs",
                style = MaterialTheme.typography.titleMedium.copy(
                    fontWeight = FontWeight.Bold
                ),
                color = MaterialTheme.colorScheme.onBackground
            )

            TextButton(onClick = onSeeAllClick) {
                Text(
                    text = "See All",
                    style = MaterialTheme.typography.labelMedium.copy(
                        fontWeight = FontWeight.SemiBold
                    ),
                    color = MaterialTheme.colorScheme.primary
                )
                Spacer(modifier = Modifier.width(2.dp))
                Icon(
                    imageVector = Icons.AutoMirrored.Rounded.ArrowForward,
                    contentDescription = null,
                    modifier = Modifier.size(16.dp)
                )
            }
        }

        Spacer(modifier = Modifier.height(6.dp))

        packs.take(2).forEach { pack ->
            WalletSurfaceCard(
                onClick = { onPackClick(pack.id) },
                modifier = Modifier.padding(vertical = 4.dp)
            ) {
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(16.dp),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Column(modifier = Modifier.weight(1f)) {
                        if (pack.tagText != null) {
                            Surface(
                                shape = RoundedCornerShape(8.dp),
                                color = MaterialTheme.colorScheme.primaryContainer,
                                modifier = Modifier.padding(bottom = 6.dp)
                            ) {
                                Text(
                                    text = pack.tagText,
                                    style = MaterialTheme.typography.labelSmall.copy(
                                        fontWeight = FontWeight.Bold
                                    ),
                                    color = MaterialTheme.colorScheme.primary,
                                    modifier = Modifier.padding(horizontal = 8.dp, vertical = 2.dp)
                                )
                            }
                        }

                        Text(
                            text = pack.title,
                            style = MaterialTheme.typography.titleSmall.copy(
                                fontWeight = FontWeight.Bold
                            ),
                            color = MaterialTheme.colorScheme.onSurface
                        )

                        Spacer(modifier = Modifier.height(2.dp))

                        Text(
                            text = "${pack.volumeText}  |  ${pack.validityText}",
                            style = MaterialTheme.typography.bodySmall,
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                    }

                    Column(horizontalAlignment = Alignment.End) {
                        Text(
                            text = String.format(Locale.US, "Tk %.0f", pack.priceBdt),
                            style = MaterialTheme.typography.titleMedium.copy(
                                fontWeight = FontWeight.ExtraBold
                            ),
                            color = GpCyanPrimary
                        )

                        pack.originalPriceBdt?.let { origPrice ->
                            Text(
                                text = String.format(Locale.US, "Reg Tk %.0f", origPrice),
                                style = MaterialTheme.typography.labelSmall,
                                color = MaterialTheme.colorScheme.onSurfaceVariant
                            )
                        }
                    }
                }
            }
        }
    }
}

@Composable
fun MyGpBottomNavBar(
    selectedTab: Int,
    onTabSelected: (Int) -> Unit,
    modifier: Modifier = Modifier
) {
    val items = listOf(
        BottomNavItem(0, "Home", Icons.Rounded.Home),
        BottomNavItem(1, "Offers", Icons.Rounded.LocalOffer),
        BottomNavItem(2, "Flexiplan", Icons.Rounded.Tune),
        BottomNavItem(3, "Lifestyle", Icons.Rounded.Explore),
        BottomNavItem(4, "Menu", Icons.Rounded.Menu)
    )

    Column(modifier = modifier.fillMaxWidth()) {
        HorizontalDivider(color = MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.6f))
        NavigationBar(
            containerColor = MaterialTheme.colorScheme.surface,
            tonalElevation = 0.dp
        ) {
        items.forEach { item ->
            NavigationBarItem(
                selected = selectedTab == item.index,
                onClick = { onTabSelected(item.index) },
                icon = {
                    Icon(
                        imageVector = item.icon,
                        contentDescription = item.label
                    )
                },
                label = {
                    Text(
                        text = item.label,
                        style = MaterialTheme.typography.labelSmall.copy(
                            fontWeight = if (selectedTab == item.index) FontWeight.Bold else FontWeight.Normal
                        )
                    )
                },
                colors = NavigationBarItemDefaults.colors(
                    selectedIconColor = MaterialTheme.colorScheme.onPrimaryContainer,
                    selectedTextColor = MaterialTheme.colorScheme.primary,
                    indicatorColor = MaterialTheme.colorScheme.primaryContainer,
                    unselectedIconColor = MaterialTheme.colorScheme.onSurfaceVariant,
                    unselectedTextColor = MaterialTheme.colorScheme.onSurfaceVariant
                )
            )
        }
        }
    }
}

data class BottomNavItem(
    val index: Int,
    val label: String,
    val icon: ImageVector
)

fun getQuickActionIcon(iconName: String): ImageVector {
    return when (iconName.lowercase(Locale.US)) {
        "tune", "flexiplan" -> Icons.Rounded.Tune
        "language", "internet", "wifi" -> Icons.Rounded.Language
        "history" -> Icons.Rounded.History
        "stars", "star", "points" -> Icons.Rounded.Star
        "accountbalancewallet", "wallet", "emergency", "creditcard" -> Icons.Rounded.AccountBalanceWallet
        "localoffer", "offers" -> Icons.Rounded.LocalOffer
        "call", "minute" -> Icons.Rounded.Call
        "gridon", "services", "vas" -> Icons.Rounded.GridOn
        else -> Icons.Rounded.Widgets
    }
}

internal fun getUserInitials(name: String): String {
    val parts = name.trim().split(" ")
    return when {
        parts.size >= 2 -> "${parts[0].take(1)}${parts[1].take(1)}".uppercase(Locale.US)
        parts.isNotEmpty() && parts[0].isNotEmpty() -> parts[0].take(2).uppercase(Locale.US)
        else -> "GP"
    }
}

// ---------------------------
// Compose Previews
// ---------------------------

@Preview(name = "HomeScreen Light", showBackground = true)
@Preview(name = "HomeScreen Dark", uiMode = Configuration.UI_MODE_NIGHT_YES, showBackground = true)
@Composable
fun HomeScreenPreview() {
    MYGPTheme {
        HomeScreen(
            uiState = HomeUiState(),
            onActionClick = {},
            onTabSelected = {},
            onRefreshBalance = {},
            onRechargeClick = {}
        )
    }
}

@Preview(name = "HeroCard Light", showBackground = true)
@Preview(name = "HeroCard Dark", uiMode = Configuration.UI_MODE_NIGHT_YES, showBackground = true)
@Composable
fun HeroCardPreview() {
    MYGPTheme {
        Surface {
            HeroCard(
                balanceInfo = BalanceInfo(
                    mainBalanceBdt = 184.50,
                    mainBalanceExpiry = "Valid till 28 Nov 2025",
                    internetVolumeMb = 4608.0,
                    internetVolumeFormatted = "4.5 GB / 10 GB",
                    internetExpiry = "7 Days left",
                    minutesRemaining = 180,
                    minutesExpiry = "10 Days left",
                    smsRemaining = 450,
                    smsExpiry = "30 Days left",
                    emergencyBalanceBdt = 20.0
                ),
                onRechargeClick = {},
                onRefreshClick = {},
                modifier = Modifier.padding(16.dp)
            )
        }
    }
}

@Preview(name = "UsageDashboard Light", showBackground = true)
@Preview(name = "UsageDashboard Dark", uiMode = Configuration.UI_MODE_NIGHT_YES, showBackground = true)
@Composable
fun UsageDashboardPreview() {
    MYGPTheme {
        Surface {
            UsageDashboard(
                balanceInfo = BalanceInfo(
                    mainBalanceBdt = 184.50,
                    mainBalanceExpiry = "Valid till 28 Nov 2025",
                    internetVolumeMb = 4608.0,
                    internetVolumeFormatted = "4.5 GB / 10 GB",
                    internetExpiry = "7 Days left",
                    minutesRemaining = 180,
                    minutesExpiry = "10 Days left",
                    smsRemaining = 450,
                    smsExpiry = "30 Days left",
                    emergencyBalanceBdt = 20.0
                ),
                modifier = Modifier.padding(16.dp)
            )
        }
    }
}

@Preview(name = "QuickServices Light", showBackground = true)
@Preview(name = "QuickServices Dark", uiMode = Configuration.UI_MODE_NIGHT_YES, showBackground = true)
@Composable
fun QuickServicesPreview() {
    MYGPTheme {
        Surface {
            QuickServices(
                quickActions = listOf(
                    QuickAction("flexiplan", "Flexiplan", "Tune", badgeText = "Custom"),
                    QuickAction("internet", "Internet Packs", "Language", badgeText = "Packs"),
                    QuickAction("history", "History", "History", badgeText = null),
                    QuickAction("points", "GP Points", "Stars", badgeText = "2.4K"),
                    QuickAction("emergency", "Emergency Bal", "AccountBalanceWallet", badgeText = "Tk 20"),
                    QuickAction("offers", "Offers / Packs", "LocalOffer", badgeText = "Hot"),
                    QuickAction("minute", "Voice Packs", "Call", badgeText = null),
                    QuickAction("services", "VAS", "GridOn", badgeText = null)
                ),
                onActionClick = {},
                modifier = Modifier.padding(16.dp)
            )
        }
    }
}

@Preview(name = "BottomNavBar Light", showBackground = true)
@Preview(name = "BottomNavBar Dark", uiMode = Configuration.UI_MODE_NIGHT_YES, showBackground = true)
@Composable
fun BottomNavBarPreview() {
    MYGPTheme {
        MyGpBottomNavBar(
            selectedTab = 0,
            onTabSelected = {}
        )
    }
}
