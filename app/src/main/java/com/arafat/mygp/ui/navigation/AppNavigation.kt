package com.arafat.mygp.ui.navigation

import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.slideInHorizontally
import androidx.compose.animation.slideOutHorizontally
import androidx.compose.animation.togetherWith
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Modifier
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.navigation3.runtime.NavEntry
import androidx.navigation3.runtime.rememberNavBackStack
import androidx.navigation3.ui.NavDisplay
import com.arafat.mygp.ui.agent.AiAgentScreen
import com.arafat.mygp.ui.agent.AiQuickActionType
import com.arafat.mygp.ui.emergency.EmergencyBalanceScreen
import com.arafat.mygp.ui.flexiplan.FlexiplanScreen
import com.arafat.mygp.ui.gift.GiftPackScreen
import com.arafat.mygp.ui.history.HistoryScreen
import com.arafat.mygp.ui.home.HomeRoute
import com.arafat.mygp.ui.home.HomeViewModel
import com.arafat.mygp.ui.login.LoginRoute
import com.arafat.mygp.ui.login.LoginViewModel
import com.arafat.mygp.ui.notifications.NotificationsScreen
import com.arafat.mygp.ui.packdetail.PackDetailScreen
import com.arafat.mygp.ui.profile.ProfileScreen
import com.arafat.mygp.ui.recharge.RechargeScreen
import com.arafat.mygp.ui.rewards.GpPointsScreen
import com.arafat.mygp.ui.transfer.BalanceTransferScreen
import com.arafat.mygp.ui.vas.VasServicesScreen

@Composable
fun AppNavigation(
    modifier: Modifier = Modifier,
    loginViewModel: LoginViewModel = viewModel(),
    homeViewModel: HomeViewModel = viewModel()
) {
    val backStack = rememberNavBackStack(NavRoute.Login)
    val homeState by homeViewModel.uiState.collectAsStateWithLifecycle()

    fun popBack() {
        if (backStack.size > 1) {
            backStack.removeAt(backStack.lastIndex)
        }
    }

    NavDisplay(
        backStack = backStack,
        modifier = modifier,
        transitionSpec = {
            (slideInHorizontally { it / 4 } + fadeIn()) togetherWith
                (slideOutHorizontally { -it / 6 } + fadeOut())
        },
        popTransitionSpec = {
            (slideInHorizontally { -it / 4 } + fadeIn()) togetherWith
                (slideOutHorizontally { it / 4 } + fadeOut())
        }
    ) { key ->
        when (key) {
            is NavRoute.Login -> NavEntry(key) {
                LoginRoute(
                    viewModel = loginViewModel,
                    onLoginSuccess = {
                        val loggedInPhone = loginViewModel.uiState.value.phoneNumber
                        if (loggedInPhone.length == 11) {
                            homeViewModel.updateUser(
                                homeState.user.copy(phoneNumber = loggedInPhone)
                            )
                        }
                        homeViewModel.selectTab(0)
                        backStack.clear()
                        backStack.add(NavRoute.Home)
                    }
                )
            }
            is NavRoute.Home -> NavEntry(key) {
                HomeRoute(
                    viewModel = homeViewModel,
                    onNavigateToRecharge = { backStack.add(NavRoute.Recharge()) },
                    onNavigateToFlexiplan = { backStack.add(NavRoute.Flexiplan) },
                    onNavigateToHistory = { backStack.add(NavRoute.History) },
                    onNavigateToPackDetail = { packId -> backStack.add(NavRoute.PackDetail(packId)) },
                    onNavigateToGiftPack = { packId -> backStack.add(NavRoute.GiftPack(packId)) },
                    onNavigateToBalanceTransfer = { backStack.add(NavRoute.BalanceTransfer) },
                    onNavigateToGpPoints = { backStack.add(NavRoute.GpPoints) },
                    onNavigateToEmergency = { backStack.add(NavRoute.EmergencyBalance) },
                    onNavigateToVas = { backStack.add(NavRoute.VasServices) },
                    onNavigateToNotifications = { backStack.add(NavRoute.Notifications) },
                    onNavigateToProfile = { backStack.add(NavRoute.Profile) },
                    onNavigateToAiAgent = { backStack.add(NavRoute.AiAgent) },
                    onLogout = {
                        loginViewModel.logout()
                        backStack.clear()
                        backStack.add(NavRoute.Login)
                    }
                )
            }
            is NavRoute.Recharge -> NavEntry(key) {
                RechargeScreen(
                    userPhoneNumber = homeState.user.phoneNumber,
                    currentBalanceBdt = homeState.balanceInfo.mainBalanceBdt,
                    initialAmount = key.initialAmount,
                    onRecharge = homeViewModel::rechargeBalance,
                    onBack = ::popBack
                )
            }
            is NavRoute.Flexiplan -> NavEntry(key) {
                FlexiplanScreen(
                    mainBalanceBdt = homeState.balanceInfo.mainBalanceBdt,
                    fnfNumbers = homeState.fnfNumbers,
                    onPurchaseFlexiplan = homeViewModel::purchaseFlexiplan,
                    onBack = ::popBack
                )
            }
            is NavRoute.History -> NavEntry(key) {
                HistoryScreen(
                    transactions = homeState.transactions,
                    onBack = ::popBack
                )
            }
            is NavRoute.PackDetail -> NavEntry(key) {
                val pack = homeState.allPacks.find { it.id == key.packId }
                    ?: homeState.featuredPacks.find { it.id == key.packId }
                PackDetailScreen(
                    pack = pack,
                    mainBalanceBdt = homeState.balanceInfo.mainBalanceBdt,
                    onBuyPack = homeViewModel::purchasePack,
                    onSendAsGift = { packId -> backStack.add(NavRoute.GiftPack(packId)) },
                    onBack = ::popBack
                )
            }
            is NavRoute.GiftPack -> NavEntry(key) {
                val packs = homeState.allPacks.ifEmpty { homeState.featuredPacks }
                GiftPackScreen(
                    packs = packs,
                    fnfNumbers = homeState.fnfNumbers,
                    mainBalanceBdt = homeState.balanceInfo.mainBalanceBdt,
                    preselectedPackId = key.preselectedPackId,
                    onSendGift = homeViewModel::sendGiftPack,
                    onBack = ::popBack
                )
            }
            is NavRoute.BalanceTransfer -> NavEntry(key) {
                BalanceTransferScreen(
                    mainBalanceBdt = homeState.balanceInfo.mainBalanceBdt,
                    fnfNumbers = homeState.fnfNumbers,
                    onTransferBalance = homeViewModel::transferBalance,
                    onBack = ::popBack
                )
            }
            is NavRoute.GpPoints -> NavEntry(key) {
                GpPointsScreen(
                    gpPoints = homeState.user.gpPoints,
                    starStatus = homeState.user.starStatus,
                    rewards = homeState.rewardOffers,
                    onRedeemReward = homeViewModel::redeemGpPoints,
                    onBack = ::popBack
                )
            }
            is NavRoute.EmergencyBalance -> NavEntry(key) {
                EmergencyBalanceScreen(
                    mainBalanceBdt = homeState.balanceInfo.mainBalanceBdt,
                    emergencyDueBdt = homeState.balanceInfo.emergencyBalanceBdt,
                    onClaimLoan = homeViewModel::claimEmergencyBalance,
                    onRepayLoan = homeViewModel::repayEmergencyBalance,
                    onBack = ::popBack
                )
            }
            is NavRoute.VasServices -> NavEntry(key) {
                VasServicesScreen(
                    services = homeState.vasServices,
                    onToggleService = homeViewModel::toggleVasService,
                    onBack = ::popBack
                )
            }
            is NavRoute.Notifications -> NavEntry(key) {
                NotificationsScreen(
                    notifications = homeState.notifications,
                    onMarkRead = homeViewModel::markNotificationRead,
                    onMarkAllRead = homeViewModel::markAllNotificationsRead,
                    onBack = ::popBack
                )
            }
            is NavRoute.Profile -> NavEntry(key) {
                ProfileScreen(
                    user = homeState.user,
                    fnfNumbers = homeState.fnfNumbers,
                    onAddFnf = homeViewModel::addFnfNumber,
                    onRemoveFnf = homeViewModel::removeFnfNumber,
                    onSaveProfileSetup = homeViewModel::updateProfileSetup,
                    onLogout = {
                        loginViewModel.logout()
                        backStack.clear()
                        backStack.add(NavRoute.Login)
                    },
                    onBack = ::popBack
                )
            }
            is NavRoute.AiAgent -> NavEntry(key) {
                AiAgentScreen(
                    uiState = homeState,
                    onNavigateAction = { actionType ->
                        when (actionType) {
                            AiQuickActionType.RECHARGE -> backStack.add(NavRoute.Recharge())
                            AiQuickActionType.FLASH_DEAL -> backStack.add(NavRoute.PackDetail("p9"))
                            AiQuickActionType.GIFT_PACK -> backStack.add(NavRoute.GiftPack(null))
                            AiQuickActionType.FLEXIPLAN -> backStack.add(NavRoute.Flexiplan)
                            AiQuickActionType.GP_POINTS -> backStack.add(NavRoute.GpPoints)
                            AiQuickActionType.EMERGENCY -> backStack.add(NavRoute.EmergencyBalance)
                            AiQuickActionType.PROFILE_SETUP -> backStack.add(NavRoute.Profile)
                        }
                    },
                    onBack = ::popBack
                )
            }
            else -> NavEntry(key) {
                HomeRoute(
                    viewModel = homeViewModel,
                    onNavigateToRecharge = { backStack.add(NavRoute.Recharge()) },
                    onNavigateToFlexiplan = { backStack.add(NavRoute.Flexiplan) },
                    onNavigateToHistory = { backStack.add(NavRoute.History) },
                    onNavigateToPackDetail = { packId -> backStack.add(NavRoute.PackDetail(packId)) }
                )
            }
        }
    }
}
