package com.arafat.mygp.ui.navigation

import androidx.navigation3.runtime.NavKey
import kotlinx.serialization.Serializable

sealed interface NavRoute : NavKey {

    @Serializable
    data object Login : NavRoute

    @Serializable
    data object Home : NavRoute

    @Serializable
    data class PackDetail(val packId: String) : NavRoute

    @Serializable
    data class Recharge(val initialAmount: Double = 50.0) : NavRoute

    @Serializable
    data object Flexiplan : NavRoute

    @Serializable
    data object History : NavRoute

    @Serializable
    data class GiftPack(val preselectedPackId: String? = null) : NavRoute

    @Serializable
    data object BalanceTransfer : NavRoute

    @Serializable
    data object GpPoints : NavRoute

    @Serializable
    data object EmergencyBalance : NavRoute

    @Serializable
    data object VasServices : NavRoute

    @Serializable
    data object Notifications : NavRoute

    @Serializable
    data object Profile : NavRoute

    @Serializable
    data object AiAgent : NavRoute
}

enum class BottomNavTab(val route: NavRoute, val label: String, val iconName: String) {
    HOME(NavRoute.Home, "Home", "Home"),
    OFFERS(NavRoute.Home, "Offers", "LocalOffer"),
    FLEXIPLAN(NavRoute.Flexiplan, "Flexiplan", "Tune"),
    LIFESTYLE(NavRoute.Home, "Lifestyle", "Explore"),
    MENU(NavRoute.Home, "Menu", "Menu")
}
