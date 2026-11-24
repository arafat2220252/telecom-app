package com.arafat.mygp.ui.home

import com.arafat.mygp.data.model.BalanceInfo
import com.arafat.mygp.data.model.LifestyleItem
import com.arafat.mygp.data.model.NotificationItem
import com.arafat.mygp.data.model.OfferItem
import com.arafat.mygp.data.model.PackCategory
import com.arafat.mygp.data.model.PackItem
import com.arafat.mygp.data.model.QuickAction
import com.arafat.mygp.data.model.RewardOffer
import com.arafat.mygp.data.model.TransactionItem
import com.arafat.mygp.data.model.User
import com.arafat.mygp.data.model.VasService

data class HomeUiState(
    val isLoading: Boolean = false,
    val user: User = User(
        phoneNumber = "01700000000",
        name = "Arafat Hossain",
        userType = "Prepaid",
        starStatus = "Platinum Star",
        gpPoints = 2450
    ),
    val balanceInfo: BalanceInfo = BalanceInfo(
        mainBalanceBdt = 184.50,
        mainBalanceExpiry = "Valid till 28 Nov 2025",
        internetVolumeMb = 4608.0,
        internetVolumeFormatted = "4.5 GB / 10 GB",
        internetExpiry = "7 Days left",
        minutesRemaining = 180,
        minutesExpiry = "10 Days left",
        smsRemaining = 450,
        smsExpiry = "30 Days left",
        emergencyBalanceBdt = 20.0,
        totalInternetMb = 10240.0,
        totalMinutes = 300,
        totalSms = 500
    ),
    val quickActions: List<QuickAction> = emptyList(),
    val featuredPacks: List<PackItem> = emptyList(),
    val allPacks: List<PackItem> = emptyList(),
    val specialOffers: List<OfferItem> = emptyList(),
    val transactions: List<TransactionItem> = emptyList(),
    val notifications: List<NotificationItem> = emptyList(),
    val vasServices: List<VasService> = emptyList(),
    val rewardOffers: List<RewardOffer> = emptyList(),
    val lifestyleItems: List<LifestyleItem> = emptyList(),
    val fnfNumbers: List<String> = listOf("01711223344", "01755667788"),
    val selectedTab: Int = 0,
    val selectedOfferCategory: PackCategory? = null,
    val dailySpinClaimed: Boolean = false,
    val errorMessage: String? = null
)
