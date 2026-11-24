package com.arafat.mygp.ui.home

import android.content.res.Configuration
import androidx.compose.animation.AnimatedContent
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
import androidx.compose.animation.togetherWith
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.interaction.collectIsPressedAsState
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
import androidx.compose.foundation.lazy.grid.GridCells
import androidx.compose.foundation.lazy.grid.LazyVerticalGrid
import androidx.compose.foundation.lazy.grid.items
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.rounded.ArrowForward
import androidx.compose.material.icons.automirrored.rounded.ReceiptLong
import androidx.compose.material.icons.rounded.AccountBalanceWallet
import androidx.compose.material.icons.rounded.Add
import androidx.compose.material.icons.rounded.AutoAwesome
import androidx.compose.material.icons.rounded.Bolt
import androidx.compose.material.icons.rounded.Call
import androidx.compose.material.icons.rounded.CardGiftcard
import androidx.compose.material.icons.rounded.Casino
import androidx.compose.material.icons.rounded.CheckCircle
import androidx.compose.material.icons.rounded.Explore
import androidx.compose.material.icons.rounded.GridOn
import androidx.compose.material.icons.rounded.History
import androidx.compose.material.icons.rounded.Home
import androidx.compose.material.icons.rounded.Language
import androidx.compose.material.icons.rounded.LocalOffer
import androidx.compose.material.icons.rounded.ManageAccounts
import androidx.compose.material.icons.rounded.Menu
import androidx.compose.material.icons.rounded.Notifications
import androidx.compose.material.icons.rounded.Public
import androidx.compose.material.icons.rounded.Refresh
import androidx.compose.material.icons.rounded.Share
import androidx.compose.material.icons.rounded.Star
import androidx.compose.material.icons.rounded.SwapHoriz
import androidx.compose.material.icons.rounded.Tune
import androidx.compose.material.icons.rounded.Visibility
import androidx.compose.material.icons.rounded.VisibilityOff
import androidx.compose.material.icons.rounded.Widgets
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Badge
import androidx.compose.material3.BadgedBox
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.LinearProgressIndicator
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
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.arafat.mygp.data.model.BalanceInfo
import com.arafat.mygp.data.model.LifestyleItem
import com.arafat.mygp.data.model.OfferItem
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
import com.arafat.mygp.ui.theme.GpCyanPrimary
import com.arafat.mygp.ui.theme.GpGreenAccent
import com.arafat.mygp.ui.theme.GpOrangeAccent
import com.arafat.mygp.ui.theme.MYGPTheme
import com.arafat.mygp.ui.theme.WalletBlueElectric
import com.arafat.mygp.ui.theme.WalletGoldAccent
import com.arafat.mygp.ui.theme.WalletNavyDeep
import com.arafat.mygp.ui.theme.WalletNavyMid
import com.arafat.mygp.ui.theme.WalletPurpleAccent
import com.arafat.mygp.ui.theme.WalletSkyAccent
import kotlinx.coroutines.delay
import java.util.Calendar
import java.util.Locale
import kotlin.math.PI
import kotlin.math.cos
import kotlin.math.sin
import kotlin.time.Duration.Companion.seconds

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
    onNavigateToAiAgent: () -> Unit = {},
    onLogout: () -> Unit = {},
    modifier: Modifier = Modifier,
) {
    val uiState by viewModel.uiState.collectAsStateWithLifecycle()

    HomeScreen(
        uiState = uiState,
        onActionClick = { actionId ->
            when (actionId) {
                "flexiplan" -> onNavigateToFlexiplan()
                "gift" -> onNavigateToGiftPack(null)
                "transfer" -> onNavigateToBalanceTransfer()
                "internet" -> viewModel.selectOfferCategory(PackCategory.INTERNET)
                "minute" -> viewModel.selectOfferCategory(PackCategory.MINUTE)
                "offers" -> viewModel.selectOfferCategory(null)
                "roaming" -> viewModel.selectOfferCategory(PackCategory.SPECIAL_OFFER)
                "bills" -> viewModel.selectTab(3)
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
        onNavigateToAiAgent = onNavigateToAiAgent,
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
    onNavigateToAiAgent: () -> Unit = {},
    onLogout: () -> Unit = {},
) {
    val scrollState = rememberScrollState()
    var homeEntered by remember { mutableStateOf(false) }

    LaunchedEffect(Unit) {
        homeEntered = true
    }

    val entryAlpha by animateFloatAsState(
        targetValue = if (homeEntered) 1f else 0f,
        animationSpec = tween(durationMillis = 480),
        label = "homeEntryAlpha"
    )
    val entryTranslateY by animateFloatAsState(
        targetValue = if (homeEntered) 0f else 28f,
        animationSpec = spring(dampingRatio = 0.78f, stiffness = Spring.StiffnessLow),
        label = "homeEntrySlide"
    )

    Scaffold(
        modifier = modifier.fillMaxSize(),
        floatingActionButton = {
            MyGpAiAgentFab(onClick = onNavigateToAiAgent)
        },
        bottomBar = {
            MyGpBottomNavBar(
                selectedTab = uiState.selectedTab,
                onTabSelected = onTabSelected,
            )
        }
    ) { innerPadding ->
        AnimatedContent(
            targetState = uiState.selectedTab,
            transitionSpec = {
                fadeIn(tween(220)) togetherWith fadeOut(tween(180))
            },
            label = "homeTabTransition"
        ) { tab ->
            when (tab) {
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
                            .graphicsLayer {
                                alpha = entryAlpha
                                translationY = entryTranslateY
                            }
                    ) {
                        HomeHeader(
                            user = uiState.user,
                            unreadNotificationCount = uiState.notifications.count { !it.isRead },
                            onProfileClick = onNavigateToProfile,
                            onNotificationClick = onNavigateToNotifications,
                            onAiClick = onNavigateToAiAgent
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

                        Spacer(modifier = Modifier.height(16.dp))

                        ProfileSetupBanner(
                            user = uiState.user,
                            onSetupClick = onNavigateToProfile,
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

                        Spacer(modifier = Modifier.height(20.dp))

                        FlashDealBanner(
                            onGrabDealClick = { onPackClick("p9") },
                            modifier = Modifier.padding(horizontal = 16.dp)
                        )

                        if (uiState.specialOffers.isNotEmpty()) {
                            Spacer(modifier = Modifier.height(22.dp))
                            PromoOffersCarousel(
                                offers = uiState.specialOffers,
                                onOfferClick = { offer ->
                                    val targetPack = offer.packId
                                    if (targetPack != null) {
                                        onPackClick(targetPack)
                                    } else {
                                        onTabSelected(1)
                                    }
                                },
                                onSeeAllClick = { onTabSelected(1) }
                            )
                        }

                        Spacer(modifier = Modifier.height(22.dp))

                        DailyBonusAndRewardsCard(
                            gpPoints = uiState.user.gpPoints,
                            starStatus = uiState.user.starStatus,
                            dailySpinClaimed = uiState.dailySpinClaimed,
                            onClaimDailyBonus = onClaimDailySpin,
                            onRedeemClick = onNavigateToGpPoints,
                            modifier = Modifier.padding(horizontal = 16.dp)
                        )

                        if (uiState.lifestyleItems.isNotEmpty()) {
                            Spacer(modifier = Modifier.height(22.dp))
                            LifestyleSpotlightSection(
                                items = uiState.lifestyleItems,
                                onOpenHubClick = { onTabSelected(3) }
                            )
                        }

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
                                onGiftPackClick = { packId -> onGiftPackClick(packId) },
                                onSeeAllClick = { onTabSelected(1) },
                                modifier = Modifier.padding(horizontal = 16.dp)
                            )
                        }

                        Spacer(modifier = Modifier.height(22.dp))

                        ReferAndEarnCard(
                            onGiftFriendClick = { onGiftPackClick(null) },
                            modifier = Modifier.padding(horizontal = 16.dp)
                        )

                        Spacer(modifier = Modifier.height(84.dp))
                    }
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
    modifier: Modifier = Modifier,
    onAiClick: () -> Unit = {}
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
                    .size(50.dp)
                    .clickable(onClick = onProfileClick)
            ) {
                Surface(
                    shape = CircleShape,
                    color = Color.Transparent,
                    border = BorderStroke(
                        1.5.dp,
                        Brush.linearGradient(
                            colors = listOf(Color.White.copy(alpha = 0.85f), WalletSkyAccent)
                        )
                    ),
                    shadowElevation = 6.dp,
                    modifier = Modifier.fillMaxSize()
                ) {
                    Box(
                        modifier = Modifier
                            .fillMaxSize()
                            .background(
                                Brush.linearGradient(
                                    colors = listOf(WalletBlueElectric, WalletSkyAccent, WalletPurpleAccent)
                                )
                            ),
                        contentAlignment = Alignment.Center
                    ) {
                        Text(
                            text = getUserInitials(user.name),
                            style = MaterialTheme.typography.titleMedium.copy(
                                fontWeight = FontWeight.ExtraBold,
                                color = Color.White
                            )
                        )
                    }
                }
                Box(
                    modifier = Modifier
                        .size(13.dp)
                        .align(Alignment.BottomEnd)
                        .clip(CircleShape)
                        .background(MaterialTheme.colorScheme.background)
                        .padding(2.dp)
                        .clip(CircleShape)
                        .background(GpGreenAccent)
                )
            }

            Spacer(modifier = Modifier.width(12.dp))

            Column {
                Text(
                    text = "$greeting, $firstName",
                    style = MaterialTheme.typography.titleMedium.copy(
                        fontWeight = FontWeight.ExtraBold
                    ),
                    color = MaterialTheme.colorScheme.onBackground
                )

                Spacer(modifier = Modifier.height(3.dp))

                Surface(
                    shape = RoundedCornerShape(12.dp),
                    color = WalletGoldAccent.copy(alpha = 0.16f),
                    border = BorderStroke(0.8.dp, WalletGoldAccent.copy(alpha = 0.45f)),
                    modifier = Modifier.clip(RoundedCornerShape(12.dp))
                ) {
                    Row(
                        modifier = Modifier.padding(horizontal = 8.dp, vertical = 2.dp),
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
                            text = user.starStatus,
                            style = MaterialTheme.typography.labelSmall.copy(
                                fontWeight = FontWeight.Bold
                            ),
                            color = MaterialTheme.colorScheme.onBackground
                        )
                    }
                }
            }
        }

        Row(
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(8.dp)
        ) {
            Surface(
                shape = CircleShape,
                color = WalletPurpleAccent.copy(alpha = 0.14f),
                border = BorderStroke(1.dp, WalletPurpleAccent.copy(alpha = 0.45f)),
                shadowElevation = 3.dp,
                modifier = Modifier
                    .size(44.dp)
                    .clip(CircleShape)
                    .clickable(onClick = onAiClick)
            ) {
                Box(contentAlignment = Alignment.Center) {
                    Icon(
                        imageVector = Icons.Rounded.AutoAwesome,
                        contentDescription = "AI Agent",
                        tint = WalletPurpleAccent,
                        modifier = Modifier.size(20.dp)
                    )
                }
            }

            Surface(
                shape = CircleShape,
                color = MaterialTheme.colorScheme.surface,
                border = BorderStroke(1.dp, MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.7f)),
                shadowElevation = 3.dp,
                modifier = Modifier
                    .size(44.dp)
                    .clip(CircleShape)
                    .clickable(onClick = onNotificationClick)
            ) {
                Box(contentAlignment = Alignment.Center) {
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
                            tint = MaterialTheme.colorScheme.onSurface
                        )
                    }
                }
            }
        }
    }
}

@Composable
fun ProfileSetupBanner(
    user: User,
    onSetupClick: () -> Unit,
    modifier: Modifier = Modifier
) {
    val completedSteps = listOf(
        user.name.trim().length >= 2,
        user.phoneNumber.isNotBlank(),
        user.email.trim().contains("@"),
        user.autoPayEnabled || user.profileCompleted
    ).count { it }
    val progressTarget = (completedSteps / 4f).coerceIn(0.25f, 1f)
    val animatedProgress by animateFloatAsState(
        targetValue = progressTarget,
        animationSpec = tween(durationMillis = 600),
        label = "homeProfileProgress"
    )
    val percent = (progressTarget * 100).toInt()
    val accent = if (user.profileCompleted) GpGreenAccent else WalletBlueElectric

    WalletSurfaceCard(
        onClick = onSetupClick,
        modifier = modifier,
        borderColor = accent.copy(alpha = 0.35f)
    ) {
        Column(modifier = Modifier.padding(14.dp)) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Row(
                    modifier = Modifier.weight(1f),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    WalletIconBadge(
                        icon = Icons.Rounded.ManageAccounts,
                        tint = accent,
                        sizeDp = 40
                    )
                    Spacer(modifier = Modifier.width(10.dp))
                    Column {
                        Text(
                            text = if (user.profileCompleted) "Profile Setup Complete ($percent%)" else "Profile Setup ($percent%)",
                            style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold)
                        )
                        Text(
                            text = if (user.profileCompleted) {
                                "Email & Auto-Pay verified"
                            } else {
                                "Add email & Auto-Pay for +100 GP Points"
                            },
                            style = MaterialTheme.typography.labelSmall,
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                    }
                }
                Surface(
                    shape = RoundedCornerShape(10.dp),
                    color = accent.copy(alpha = 0.14f)
                ) {
                    Text(
                        text = if (user.profileCompleted) "Edit" else "Setup",
                        style = MaterialTheme.typography.labelMedium.copy(fontWeight = FontWeight.Bold),
                        color = accent,
                        modifier = Modifier.padding(horizontal = 10.dp, vertical = 5.dp)
                    )
                }
            }

            Spacer(modifier = Modifier.height(10.dp))

            LinearProgressIndicator(
                progress = { animatedProgress },
                modifier = Modifier
                    .fillMaxWidth()
                    .height(6.dp)
                    .clip(RoundedCornerShape(4.dp)),
                color = accent,
                trackColor = accent.copy(alpha = 0.14f),
                strokeCap = StrokeCap.Round
            )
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
    val floatTransition = rememberInfiniteTransition(label = "heroCardFloat")
    val cardFloatPhase by floatTransition.animateFloat(
        initialValue = 0f,
        targetValue = (2f * PI).toFloat(),
        animationSpec = infiniteRepeatable(
            animation = tween(durationMillis = 5200, easing = LinearEasing),
            repeatMode = RepeatMode.Restart
        ),
        label = "cardFloatPhase"
    )

    WalletGradientCard(
        modifier = modifier.graphicsLayer {
            rotationX = sin(cardFloatPhase) * 2.2f
            rotationY = sin(cardFloatPhase * 0.7f) * 3.0f
            cameraDistance = 14f * density
        },
        colors = listOf(WalletNavyDeep, WalletNavyMid, WalletBlueElectric)
    ) {
        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.CenterVertically
        ) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                // Metallic EMV Wallet Chip Graphic
                Canvas(
                    modifier = Modifier
                        .size(width = 30.dp, height = 22.dp)
                        .clip(RoundedCornerShape(5.dp))
                ) {
                    drawRoundRect(
                        brush = Brush.linearGradient(
                            colors = listOf(Color(0xFFFFDF8E), WalletGoldAccent, Color(0xFFC98212))
                        ),
                        cornerRadius = CornerRadius(5.dp.toPx(), 5.dp.toPx())
                    )
                    drawLine(
                        color = Color(0xFF7D4E00).copy(alpha = 0.45f),
                        start = Offset(0f, size.height * 0.5f),
                        end = Offset(size.width, size.height * 0.5f),
                        strokeWidth = 1.dp.toPx()
                    )
                    drawLine(
                        color = Color(0xFF7D4E00).copy(alpha = 0.45f),
                        start = Offset(size.width * 0.5f, 0f),
                        end = Offset(size.width * 0.5f, size.height),
                        strokeWidth = 1.dp.toPx()
                    )
                }
                Spacer(modifier = Modifier.width(8.dp))
                Text(
                    text = "MYGP WALLET",
                    style = MaterialTheme.typography.labelSmall.copy(
                        fontWeight = FontWeight.Bold,
                        letterSpacing = 1.sp
                    ),
                    color = Color.White.copy(alpha = 0.78f)
                )
                Spacer(modifier = Modifier.width(6.dp))
                IconButton(
                    onClick = onRefreshClick,
                    modifier = Modifier.size(24.dp)
                ) {
                    Icon(
                        imageVector = Icons.Rounded.Refresh,
                        contentDescription = "Refresh Balance",
                        tint = Color.White.copy(alpha = 0.88f),
                        modifier = Modifier.size(16.dp)
                    )
                }
            }

            Surface(
                shape = RoundedCornerShape(12.dp),
                color = Color.White.copy(alpha = 0.16f),
                border = BorderStroke(0.8.dp, Color.White.copy(alpha = 0.25f))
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
            AnimatedContent(
                targetState = balanceVisible,
                transitionSpec = { fadeIn(tween(200)) togetherWith fadeOut(tween(150)) },
                label = "balanceRevealAnim"
            ) { visible ->
                Text(
                    text = if (visible) {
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
            }
            Spacer(modifier = Modifier.width(8.dp))
            IconButton(
                onClick = { balanceVisible = !balanceVisible },
                modifier = Modifier.size(28.dp)
            ) {
                Icon(
                    imageVector = if (balanceVisible) Icons.Rounded.Visibility else Icons.Rounded.VisibilityOff,
                    contentDescription = "Toggle Balance",
                    tint = Color.White.copy(alpha = 0.85f),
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
                modifier = Modifier.size(68.dp),
                contentAlignment = Alignment.Center
            ) {
                val trackColor = progressColor.copy(alpha = 0.14f)

                Canvas(modifier = Modifier.fillMaxSize()) {
                    val strokeWidth = 6.5.dp.toPx()
                    drawCircle(
                        brush = Brush.radialGradient(
                            colors = listOf(progressColor.copy(alpha = 0.14f), Color.Transparent)
                        ),
                        radius = size.minDimension * 0.48f
                    )
                    drawCircle(
                        color = trackColor,
                        style = Stroke(width = strokeWidth)
                    )
                }

                CircularProgressIndicator(
                    progress = { currentProgress },
                    modifier = Modifier.fillMaxSize(),
                    color = progressColor,
                    strokeWidth = 6.5.dp,
                    trackColor = Color.Transparent,
                    strokeCap = StrokeCap.Round
                )

                Surface(
                    shape = CircleShape,
                    color = progressColor.copy(alpha = 0.14f),
                    border = BorderStroke(0.8.dp, Color.White.copy(alpha = 0.65f)),
                    modifier = Modifier.size(38.dp)
                ) {
                    Box(contentAlignment = Alignment.Center) {
                        Icon(
                            imageVector = icon,
                            contentDescription = null,
                            tint = progressColor,
                            modifier = Modifier.size(20.dp)
                        )
                    }
                }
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
                    QuickAction("gift", "Send Gift", "CardGiftcard", badgeText = "New"),
                    QuickAction("transfer", "Balance Share", "SwapHoriz", badgeText = null),
                    QuickAction("internet", "Internet Packs", "Language", badgeText = "Packs"),
                    QuickAction("offers", "Offers / Packs", "LocalOffer", badgeText = "Hot"),
                    QuickAction("minute", "Voice Packs", "Call", badgeText = null),
                    QuickAction("points", "GP Points", "Stars", badgeText = "2.4K"),
                    QuickAction("emergency", "Emergency Bal", "AccountBalanceWallet", badgeText = "Tk 20"),
                    QuickAction("history", "History", "History", badgeText = null),
                    QuickAction("services", "VAS", "GridOn", badgeText = null),
                    QuickAction("bills", "Pay Bills", "Receipt", badgeText = "0 Fee"),
                    QuickAction("roaming", "Roaming", "Public", badgeText = "5G")
                )
            }
        }

        val rows = (displayActions.size + 3) / 4
        val gridHeight = (rows * 112).dp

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
    val accentTint = remember(action.id) {
        getQuickActionTint(action.id)
    }
    val interactionSource = remember { MutableInteractionSource() }
    val isPressed by interactionSource.collectIsPressedAsState()
    val pressScale by animateFloatAsState(
        targetValue = if (isPressed) 0.93f else 1f,
        animationSpec = spring(dampingRatio = 0.55f, stiffness = Spring.StiffnessMedium),
        label = "quickActionPressScale"
    )

    Surface(
        modifier = modifier
            .fillMaxWidth()
            .graphicsLayer {
                scaleX = pressScale
                scaleY = pressScale
            }
            .clip(RoundedCornerShape(20.dp))
            .clickable(
                interactionSource = interactionSource,
                indication = null,
                onClick = onClick
            ),
        shape = RoundedCornerShape(20.dp),
        color = MaterialTheme.colorScheme.surface,
        border = BorderStroke(
            1.dp,
            Brush.linearGradient(
                colors = listOf(
                    Color.White.copy(alpha = 0.65f),
                    accentTint.copy(alpha = 0.24f),
                    MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.55f)
                )
            )
        ),
        shadowElevation = 2.dp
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
                    tint = accentTint,
                    sizeDp = 46
                )

                Spacer(modifier = Modifier.height(7.dp))

                Text(
                    text = action.title,
                    style = MaterialTheme.typography.labelSmall.copy(
                        fontWeight = FontWeight.Bold,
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
                    color = accentTint,
                    shadowElevation = 2.dp,
                    modifier = Modifier.align(Alignment.TopEnd)
                ) {
                    Text(
                        text = action.badgeText,
                        style = MaterialTheme.typography.labelSmall.copy(
                            fontSize = 9.sp,
                            fontWeight = FontWeight.ExtraBold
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
fun MyGpAiAgentFab(
    onClick: () -> Unit,
    modifier: Modifier = Modifier
) {
    val transition = rememberInfiniteTransition(label = "aiFabTransition")
    val orbitPhase by transition.animateFloat(
        initialValue = 0f,
        targetValue = (2f * PI).toFloat(),
        animationSpec = infiniteRepeatable(
            animation = tween(durationMillis = 3600, easing = LinearEasing),
            repeatMode = RepeatMode.Restart
        ),
        label = "aiFabOrbit"
    )
    val pulse by transition.animateFloat(
        initialValue = 0.96f,
        targetValue = 1.05f,
        animationSpec = infiniteRepeatable(
            animation = tween(durationMillis = 1200, easing = LinearEasing),
            repeatMode = RepeatMode.Reverse
        ),
        label = "aiFabPulse"
    )

    Surface(
        shape = RoundedCornerShape(28.dp),
        color = Color.Transparent,
        shadowElevation = 10.dp,
        border = BorderStroke(
            1.4.dp,
            Brush.linearGradient(
                colors = listOf(
                    Color.White.copy(alpha = 0.75f),
                    WalletSkyAccent,
                    WalletPurpleAccent
                )
            )
        ),
        modifier = modifier
            .graphicsLayer {
                translationY = sin(orbitPhase) * 4.dp.toPx()
                scaleX = pulse
                scaleY = pulse
            }
            .clip(RoundedCornerShape(28.dp))
            .clickable(onClick = onClick)
    ) {
        Box(
            modifier = Modifier
                .background(
                    Brush.linearGradient(
                        colors = listOf(WalletNavyDeep, WalletPurpleAccent, WalletBlueElectric)
                    )
                )
                .padding(horizontal = 16.dp, vertical = 12.dp)
        ) {
            Row(
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                Box(
                    modifier = Modifier.size(26.dp),
                    contentAlignment = Alignment.Center
                ) {
                    Canvas(modifier = Modifier.fillMaxSize()) {
                        val radius = size.minDimension / 2f
                        drawCircle(
                            color = Color.White.copy(alpha = 0.35f),
                            radius = radius,
                            style = Stroke(width = 1.2.dp.toPx())
                        )
                        val dotX = center.x + cos(orbitPhase) * radius
                        val dotY = center.y + sin(orbitPhase) * radius
                        drawCircle(
                            color = GpGreenAccent,
                            radius = 2.8.dp.toPx(),
                            center = Offset(dotX, dotY)
                        )
                    }
                    Icon(
                        imageVector = Icons.Rounded.AutoAwesome,
                        contentDescription = null,
                        tint = Color.White,
                        modifier = Modifier.size(16.dp)
                    )
                }
                Text(
                    text = "Ask AI",
                    style = MaterialTheme.typography.labelLarge.copy(fontWeight = FontWeight.ExtraBold),
                    color = Color.White
                )
            }
        }
    }
}

@Composable
fun FlashDealBanner(
    onGrabDealClick: () -> Unit,
    modifier: Modifier = Modifier
) {
    var secondsLeft by remember { mutableIntStateOf(4 * 3600 + 29 * 60 + 45) }

    LaunchedEffect(Unit) {
        while (secondsLeft > 0) {
            delay(1.seconds)
            secondsLeft--
        }
    }

    val hrs = secondsLeft / 3600
    val mins = (secondsLeft % 3600) / 60
    val secs = secondsLeft % 60
    val timerLabel = String.format(Locale.US, "%02d:%02d:%02d", hrs, mins, secs)

    WalletGradientCard(
        modifier = modifier.clickable(onClick = onGrabDealClick),
        colors = listOf(WalletNavyDeep, WalletPurpleAccent, GpOrangeAccent)
    ) {
        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.CenterVertically
        ) {
            Surface(
                shape = RoundedCornerShape(10.dp),
                color = Color.White.copy(alpha = 0.2f)
            ) {
                Row(
                    modifier = Modifier.padding(horizontal = 10.dp, vertical = 4.dp),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Icon(
                        imageVector = Icons.Rounded.Bolt,
                        contentDescription = null,
                        tint = WalletGoldAccent,
                        modifier = Modifier.size(15.dp)
                    )
                    Spacer(modifier = Modifier.width(4.dp))
                    Text(
                        text = "FLASH DEAL  |  40% OFF",
                        style = MaterialTheme.typography.labelSmall.copy(fontWeight = FontWeight.Bold),
                        color = Color.White
                    )
                }
            }
            Text(
                text = "Ends $timerLabel",
                style = MaterialTheme.typography.labelMedium.copy(fontWeight = FontWeight.Bold),
                color = Color.White
            )
        }

        Spacer(modifier = Modifier.height(10.dp))

        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.CenterVertically
        ) {
            Column(modifier = Modifier.weight(1f)) {
                Text(
                    text = "50 GB Flash Deal Pack",
                    style = MaterialTheme.typography.titleMedium.copy(fontWeight = FontWeight.ExtraBold),
                    color = Color.White
                )
                Text(
                    text = "15 Days Validity  |  Now Tk 299 (Reg Tk 499)",
                    style = MaterialTheme.typography.bodySmall,
                    color = Color.White.copy(alpha = 0.88f)
                )
            }
            Spacer(modifier = Modifier.width(8.dp))
            Button(
                onClick = onGrabDealClick,
                shape = RoundedCornerShape(12.dp),
                colors = ButtonDefaults.buttonColors(
                    containerColor = Color.White,
                    contentColor = WalletNavyDeep
                ),
                contentPadding = PaddingValues(horizontal = 14.dp, vertical = 8.dp)
            ) {
                Text(
                    text = "Grab",
                    style = MaterialTheme.typography.labelLarge.copy(fontWeight = FontWeight.Bold)
                )
            }
        }
    }
}

@Composable
fun PromoOffersCarousel(
    offers: List<OfferItem>,
    onOfferClick: (OfferItem) -> Unit,
    onSeeAllClick: () -> Unit,
    modifier: Modifier = Modifier
) {
    val gradients = listOf(
        listOf(WalletNavyDeep, WalletNavyMid, WalletBlueElectric),
        listOf(Color(0xFF0A3D62), Color(0xFF0088FF)),
        listOf(Color(0xFF1B1464), Color(0xFF6C5CE7)),
        listOf(Color(0xFF0D3B36), Color(0xFF00A884)),
        listOf(Color(0xFF4A1942), Color(0xFFFF6B4A))
    )

    Column(modifier = modifier.fillMaxWidth()) {
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(horizontal = 16.dp),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.CenterVertically
        ) {
            Text(
                text = "Hot Promos & Deals",
                style = MaterialTheme.typography.titleMedium.copy(fontWeight = FontWeight.Bold),
                color = MaterialTheme.colorScheme.onBackground
            )
            TextButton(onClick = onSeeAllClick) {
                Text(
                    text = "All Offers",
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

        Row(
            modifier = Modifier
                .fillMaxWidth()
                .horizontalScroll(rememberScrollState())
                .padding(horizontal = 16.dp),
            horizontalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            offers.forEachIndexed { index, offer ->
                val palette = gradients[index % gradients.size]
                Card(
                    modifier = Modifier
                        .width(256.dp)
                        .clickable { onOfferClick(offer) },
                    shape = RoundedCornerShape(22.dp),
                    colors = CardDefaults.cardColors(containerColor = Color.Transparent),
                    border = BorderStroke(
                        1.dp,
                        Brush.linearGradient(
                            colors = listOf(Color.White.copy(alpha = 0.36f), Color.White.copy(alpha = 0.08f))
                        )
                    ),
                    elevation = CardDefaults.cardElevation(defaultElevation = 6.dp)
                ) {
                    Box(
                        modifier = Modifier
                            .fillMaxWidth()
                            .background(Brush.linearGradient(palette))
                            .padding(16.dp)
                    ) {
                        Column {
                            Row(
                                modifier = Modifier.fillMaxWidth(),
                                horizontalArrangement = Arrangement.SpaceBetween,
                                verticalAlignment = Alignment.CenterVertically
                            ) {
                                Surface(
                                    shape = RoundedCornerShape(8.dp),
                                    color = Color.White.copy(alpha = 0.22f)
                                ) {
                                    Text(
                                        text = offer.discountTag,
                                        style = MaterialTheme.typography.labelSmall.copy(fontWeight = FontWeight.Bold),
                                        color = Color.White,
                                        modifier = Modifier.padding(horizontal = 8.dp, vertical = 3.dp)
                                    )
                                }
                                Icon(
                                    imageVector = Icons.AutoMirrored.Rounded.ArrowForward,
                                    contentDescription = null,
                                    tint = Color.White.copy(alpha = 0.85f),
                                    modifier = Modifier.size(16.dp)
                                )
                            }
                            Spacer(modifier = Modifier.height(10.dp))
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
}

@Composable
fun DailyBonusAndRewardsCard(
    gpPoints: Int,
    starStatus: String,
    dailySpinClaimed: Boolean,
    onClaimDailyBonus: () -> Result<String>,
    onRedeemClick: () -> Unit,
    modifier: Modifier = Modifier
) {
    var claimMessage by remember { mutableStateOf<String?>(null) }

    WalletSurfaceCard(modifier = modifier) {
        Column(modifier = Modifier.padding(16.dp)) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Row(verticalAlignment = Alignment.CenterVertically) {
                    WalletIconBadge(
                        icon = Icons.Rounded.Casino,
                        tint = GpGreenAccent,
                        sizeDp = 42
                    )
                    Spacer(modifier = Modifier.width(12.dp))
                    Column {
                        Text(
                            text = "Daily Check-in & Star Rewards",
                            style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold)
                        )
                        Text(
                            text = "$starStatus  |  $gpPoints GP Points",
                            style = MaterialTheme.typography.bodySmall,
                            color = WalletGoldAccent
                        )
                    }
                }
            }

            Spacer(modifier = Modifier.height(14.dp))

            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.spacedBy(10.dp)
            ) {
                Button(
                    onClick = {
                        onClaimDailyBonus()
                            .onSuccess { claimMessage = it }
                            .onFailure { claimMessage = it.message }
                    },
                    enabled = !dailySpinClaimed,
                    modifier = Modifier.weight(1f),
                    shape = RoundedCornerShape(12.dp),
                    colors = ButtonDefaults.buttonColors(
                        containerColor = GpGreenAccent,
                        contentColor = Color.White
                    )
                ) {
                    Text(
                        text = if (dailySpinClaimed) "100 MB Claimed" else "Claim 100 MB",
                        style = MaterialTheme.typography.labelLarge.copy(fontWeight = FontWeight.Bold)
                    )
                }

                Button(
                    onClick = onRedeemClick,
                    modifier = Modifier.weight(1f),
                    shape = RoundedCornerShape(12.dp),
                    colors = ButtonDefaults.buttonColors(
                        containerColor = MaterialTheme.colorScheme.primaryContainer,
                        contentColor = MaterialTheme.colorScheme.primary
                    )
                ) {
                    Text(
                        text = "Redeem Points",
                        style = MaterialTheme.typography.labelLarge.copy(fontWeight = FontWeight.Bold)
                    )
                }
            }
        }
    }

    claimMessage?.let { msg ->
        AlertDialog(
            onDismissRequest = { claimMessage = null },
            icon = {
                Icon(
                    imageVector = Icons.Rounded.CheckCircle,
                    contentDescription = null,
                    tint = GpGreenAccent
                )
            },
            title = { Text("Daily Wallet Bonus") },
            text = { Text(msg) },
            confirmButton = {
                TextButton(onClick = { claimMessage = null }) {
                    Text("OK")
                }
            }
        )
    }
}

@Composable
fun LifestyleSpotlightSection(
    items: List<LifestyleItem>,
    onOpenHubClick: () -> Unit,
    modifier: Modifier = Modifier
) {
    Column(modifier = modifier.fillMaxWidth()) {
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(horizontal = 16.dp),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.CenterVertically
        ) {
            Text(
                text = "Entertainment & Lifestyle",
                style = MaterialTheme.typography.titleMedium.copy(fontWeight = FontWeight.Bold),
                color = MaterialTheme.colorScheme.onBackground
            )
            TextButton(onClick = onOpenHubClick) {
                Text(
                    text = "Explore",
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

        Row(
            modifier = Modifier
                .fillMaxWidth()
                .horizontalScroll(rememberScrollState())
                .padding(horizontal = 16.dp),
            horizontalArrangement = Arrangement.spacedBy(10.dp)
        ) {
            val spotlightColors = listOf(
                WalletBlueElectric,
                GpOrangeAccent,
                GpGreenAccent,
                WalletPurpleAccent,
                WalletSkyAccent
            )
            items.take(5).forEachIndexed { index, item ->
                val itemColor = spotlightColors[index % spotlightColors.size]
                WalletSurfaceCard(
                    onClick = onOpenHubClick,
                    modifier = Modifier.width(172.dp),
                    borderColor = itemColor.copy(alpha = 0.30f)
                ) {
                    Column(modifier = Modifier.padding(14.dp)) {
                        Row(
                            modifier = Modifier.fillMaxWidth(),
                            horizontalArrangement = Arrangement.SpaceBetween,
                            verticalAlignment = Alignment.CenterVertically
                        ) {
                            WalletIconBadge(
                                icon = Icons.Rounded.Explore,
                                tint = itemColor,
                                sizeDp = 40
                            )
                            item.badgeText?.let { badge ->
                                Surface(
                                    shape = RoundedCornerShape(8.dp),
                                    color = itemColor
                                ) {
                                    Text(
                                        text = badge,
                                        style = MaterialTheme.typography.labelSmall.copy(
                                            fontSize = 9.sp,
                                            fontWeight = FontWeight.Bold
                                        ),
                                        color = Color.White,
                                        modifier = Modifier.padding(horizontal = 6.dp, vertical = 2.dp)
                                    )
                                }
                            }
                        }
                        Spacer(modifier = Modifier.height(10.dp))
                        Text(
                            text = item.title,
                            style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold),
                            maxLines = 1,
                            overflow = TextOverflow.Ellipsis
                        )
                        Text(
                            text = "${item.category} | ${item.priceText}",
                            style = MaterialTheme.typography.labelSmall,
                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                            maxLines = 1,
                            overflow = TextOverflow.Ellipsis
                        )
                    }
                }
            }
        }
    }
}

@Composable
fun ReferAndEarnCard(
    onGiftFriendClick: () -> Unit,
    modifier: Modifier = Modifier
) {
    var showInviteDialog by remember { mutableStateOf(false) }

    WalletSurfaceCard(
        modifier = modifier,
        borderColor = GpCyanPrimary.copy(alpha = 0.35f)
    ) {
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(16.dp),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.CenterVertically
        ) {
            Row(
                modifier = Modifier.weight(1f),
                verticalAlignment = Alignment.CenterVertically
            ) {
                WalletIconBadge(
                    icon = Icons.Rounded.Share,
                    tint = WalletPurpleAccent,
                    sizeDp = 44
                )
                Spacer(modifier = Modifier.width(12.dp))
                Column {
                    Text(
                        text = "Invite & Earn 500 MB",
                        style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold)
                    )
                    Text(
                        text = "Code: MYGP-ARAFAT | Gift or invite friends",
                        style = MaterialTheme.typography.bodySmall,
                        color = MaterialTheme.colorScheme.onSurfaceVariant
                    )
                }
            }
            Spacer(modifier = Modifier.width(8.dp))
            TextButton(onClick = { showInviteDialog = true }) {
                Text(
                    text = "Invite",
                    style = MaterialTheme.typography.labelLarge.copy(fontWeight = FontWeight.Bold),
                    color = GpCyanPrimary
                )
            }
        }
    }

    if (showInviteDialog) {
        AlertDialog(
            onDismissRequest = { showInviteDialog = false },
            title = { Text("Refer a Friend") },
            text = {
                Text(
                    "Share referral code MYGP-ARAFAT with any friend. When they join MyGP Wallet, both of you receive 500 MB bonus data!"
                )
            },
            confirmButton = {
                TextButton(
                    onClick = {
                        showInviteDialog = false
                        onGiftFriendClick()
                    }
                ) {
                    Text("Send Gift Instead")
                }
            },
            dismissButton = {
                TextButton(onClick = { showInviteDialog = false }) {
                    Text("Close")
                }
            }
        )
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
            transactions.take(3).forEachIndexed { index, tx ->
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
                if (index < minOf(2, transactions.lastIndex)) {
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
    onGiftPackClick: (String) -> Unit = {},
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

        packs.take(3).forEach { pack ->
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

                    Row(verticalAlignment = Alignment.CenterVertically) {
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
                        Spacer(modifier = Modifier.width(4.dp))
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

    Surface(
        modifier = modifier.fillMaxWidth(),
        shape = RoundedCornerShape(topStart = 22.dp, topEnd = 22.dp),
        color = MaterialTheme.colorScheme.surface,
        shadowElevation = 10.dp,
        border = BorderStroke(0.8.dp, MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.55f))
    ) {
        NavigationBar(
            containerColor = Color.Transparent,
            tonalElevation = 0.dp
        ) {
            items.forEach { item ->
                val isSelected = selectedTab == item.index
                val iconScale by animateFloatAsState(
                    targetValue = if (isSelected) 1.15f else 1f,
                    animationSpec = spring(dampingRatio = 0.55f, stiffness = Spring.StiffnessMedium),
                    label = "navIconScale"
                )
                NavigationBarItem(
                    selected = isSelected,
                    onClick = { onTabSelected(item.index) },
                    icon = {
                        Icon(
                            imageVector = item.icon,
                            contentDescription = item.label,
                            modifier = Modifier.graphicsLayer {
                                scaleX = iconScale
                                scaleY = iconScale
                            }
                        )
                    },
                    label = {
                        Text(
                            text = item.label,
                            style = MaterialTheme.typography.labelSmall.copy(
                                fontWeight = if (isSelected) FontWeight.Bold else FontWeight.Medium
                            )
                        )
                    },
                    colors = NavigationBarItemDefaults.colors(
                        selectedIconColor = MaterialTheme.colorScheme.primary,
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
        "cardgiftcard", "gift" -> Icons.Rounded.CardGiftcard
        "swaphoriz", "swap_horiz", "transfer" -> Icons.Rounded.SwapHoriz
        "language", "internet", "wifi" -> Icons.Rounded.Language
        "history" -> Icons.Rounded.History
        "stars", "star", "points" -> Icons.Rounded.Star
        "accountbalancewallet", "wallet", "emergency", "creditcard" -> Icons.Rounded.AccountBalanceWallet
        "localoffer", "offers" -> Icons.Rounded.LocalOffer
        "call", "minute" -> Icons.Rounded.Call
        "gridon", "services", "vas" -> Icons.Rounded.GridOn
        "receipt", "bills" -> Icons.AutoMirrored.Rounded.ReceiptLong
        "public", "roaming" -> Icons.Rounded.Public
        else -> Icons.Rounded.Widgets
    }
}

fun getQuickActionTint(actionId: String): Color {
    return when (actionId.lowercase(Locale.US)) {
        "flexiplan" -> WalletBlueElectric
        "gift" -> GpOrangeAccent
        "transfer" -> GpGreenAccent
        "internet" -> WalletSkyAccent
        "offers" -> WalletPurpleAccent
        "minute" -> Color(0xFF0EA5E9)
        "points" -> WalletGoldAccent
        "emergency" -> Color(0xFFEF4444)
        "history" -> Color(0xFF6366F1)
        "services" -> Color(0xFF14B8A6)
        "bills" -> Color(0xFF10B981)
        "roaming" -> Color(0xFF3B82F6)
        else -> GpCyanPrimary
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
