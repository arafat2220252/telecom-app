package com.arafat.mygp.ui.home

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.arafat.mygp.data.model.LifestyleItem
import com.arafat.mygp.data.model.NotificationItem
import com.arafat.mygp.data.model.OfferItem
import com.arafat.mygp.data.model.PackCategory
import com.arafat.mygp.data.model.PackItem
import com.arafat.mygp.data.model.QuickAction
import com.arafat.mygp.data.model.RewardOffer
import com.arafat.mygp.data.model.TransactionItem
import com.arafat.mygp.data.model.TransactionType
import com.arafat.mygp.data.model.User
import com.arafat.mygp.data.model.VasService
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import java.util.Locale

class HomeViewModel : ViewModel() {

    private val _uiState = MutableStateFlow(HomeUiState())
    val uiState: StateFlow<HomeUiState> = _uiState.asStateFlow()

    init {
        loadHomeData()
    }

    fun loadHomeData() {
        viewModelScope.launch {
            _uiState.update { it.copy(isLoading = true) }
            delay(500)

            val actions = listOf(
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

            val packs = listOf(
                PackItem(
                    id = "p1",
                    title = "15 GB Regular Pack",
                    volumeText = "15 GB",
                    validityText = "7 Days",
                    priceBdt = 199.0,
                    originalPriceBdt = 249.0,
                    category = PackCategory.INTERNET,
                    tagText = "Best Value",
                    gpPointsEarned = 50
                ),
                PackItem(
                    id = "p2",
                    title = "30 GB Mega Pack",
                    volumeText = "30 GB",
                    validityText = "30 Days",
                    priceBdt = 499.0,
                    originalPriceBdt = 599.0,
                    category = PackCategory.INTERNET,
                    tagText = "Popular",
                    gpPointsEarned = 120
                ),
                PackItem(
                    id = "p3",
                    title = "300 Mins Voice Pack",
                    volumeText = "300 Mins",
                    validityText = "30 Days",
                    priceBdt = 197.0,
                    category = PackCategory.MINUTE,
                    tagText = "Hot Deal",
                    gpPointsEarned = 40
                ),
                PackItem(
                    id = "p4",
                    title = "Combo Super Bundle",
                    volumeText = "10 GB + 200 Mins",
                    validityText = "15 Days",
                    priceBdt = 349.0,
                    category = PackCategory.BUNDLE,
                    tagText = "Recommended",
                    gpPointsEarned = 80
                )
            )

            val extendedPacks = packs + listOf(
                PackItem(
                    id = "p5",
                    title = "5 GB Social & Browsing",
                    volumeText = "5 GB",
                    validityText = "7 Days",
                    priceBdt = 98.0,
                    originalPriceBdt = 119.0,
                    category = PackCategory.INTERNET,
                    tagText = "Weekly",
                    gpPointsEarned = 25
                ),
                PackItem(
                    id = "p6",
                    title = "100 Mins Quick Talk",
                    volumeText = "100 Mins",
                    validityText = "7 Days",
                    priceBdt = 67.0,
                    category = PackCategory.MINUTE,
                    tagText = "Value",
                    gpPointsEarned = 15
                ),
                PackItem(
                    id = "p7",
                    title = "Friday Super Saver",
                    volumeText = "8 GB + 100 Mins",
                    validityText = "7 Days",
                    priceBdt = 229.0,
                    originalPriceBdt = 279.0,
                    category = PackCategory.SPECIAL_OFFER,
                    tagText = "My Offer",
                    gpPointsEarned = 65
                ),
                PackItem(
                    id = "p8",
                    title = "1.5 GB Night Stream",
                    volumeText = "1.5 GB",
                    validityText = "3 Days",
                    priceBdt = 39.0,
                    category = PackCategory.INTERNET,
                    tagText = "Gift Choice",
                    gpPointsEarned = 10
                ),
                PackItem(
                    id = "p9",
                    title = "50 GB Flash Deal Pack",
                    volumeText = "50 GB",
                    validityText = "15 Days",
                    priceBdt = 299.0,
                    originalPriceBdt = 499.0,
                    category = PackCategory.SPECIAL_OFFER,
                    tagText = "Flash 40% Off",
                    gpPointsEarned = 100
                )
            )

            val offers = listOf(
                OfferItem(
                    id = "o1",
                    title = "50% Bonus Data on Recharge",
                    description = "Recharge 100 BDT or more and get 50% extra internet volume",
                    discountTag = "50% Extra",
                    packId = "p1"
                ),
                OfferItem(
                    id = "o2",
                    title = "Friday Special Unlimited Bundle",
                    description = "Unlimited minutes and 5 GB internet valid for 3 days",
                    discountTag = "Special",
                    packId = "p4"
                ),
                OfferItem(
                    id = "o3",
                    title = "Platinum Star Cashback Offer",
                    description = "Get 15% cashback on 30 GB Mega Pack via MyGP Wallet",
                    discountTag = "15% Back",
                    packId = "p2"
                ),
                OfferItem(
                    id = "o4",
                    title = "Weekend 2x Gift Points",
                    description = "Send any gift pack to friends and earn double GP Points",
                    discountTag = "2x Points",
                    packId = "p5"
                ),
                OfferItem(
                    id = "o5",
                    title = "40% Off Flash 50 GB Pack",
                    description = "Limited time wallet offer: 50 GB valid for 15 days at Tk 299",
                    discountTag = "Flash Deal",
                    packId = "p9"
                )
            )

            val demoTransactions = listOf(
                TransactionItem(
                    id = "tx1",
                    title = "bKash Recharge",
                    subtitle = "Self Recharge - 01700000000",
                    amountBdt = 200.0,
                    dateText = "Today, 10:15 AM",
                    type = TransactionType.RECHARGE,
                    status = "Success"
                ),
                TransactionItem(
                    id = "tx2",
                    title = "Gift Sent: 5 GB Social",
                    subtitle = "Sent to 01711223344",
                    amountBdt = 98.0,
                    dateText = "Yesterday, 06:40 PM",
                    type = TransactionType.GIFT_SENT,
                    status = "Delivered",
                    recipientNumber = "01711223344"
                ),
                TransactionItem(
                    id = "tx3",
                    title = "15 GB Regular Pack",
                    subtitle = "7 Days Validity - Main Balance",
                    amountBdt = 199.0,
                    dateText = "18 Nov, 02:10 PM",
                    type = TransactionType.PACK_PURCHASE,
                    status = "Active"
                ),
                TransactionItem(
                    id = "tx4",
                    title = "Flexiplan Custom Bundle",
                    subtitle = "3 GB + 100 Mins + 50 SMS (7 Days)",
                    amountBdt = 148.0,
                    dateText = "14 Nov, 09:05 AM",
                    type = TransactionType.FLEXIPLAN,
                    status = "Completed"
                ),
                TransactionItem(
                    id = "tx5",
                    title = "Balance Share",
                    subtitle = "Transferred to 01755667788",
                    amountBdt = 50.0,
                    dateText = "10 Nov, 04:22 PM",
                    type = TransactionType.BALANCE_TRANSFER,
                    status = "Success",
                    recipientNumber = "01755667788"
                )
            )

            val demoNotifications = listOf(
                NotificationItem(
                    id = "n1",
                    title = "Gift Pack Available",
                    message = "Surprise your friends and family with instant Data or Voice gift packs.",
                    timeText = "10m ago",
                    category = "Offer",
                    isRead = false
                ),
                NotificationItem(
                    id = "n2",
                    title = "Platinum Star Reward",
                    message = "You have 2,450 GP Points ready to redeem for free GB and partner deals.",
                    timeText = "2h ago",
                    category = "Rewards",
                    isRead = false
                ),
                NotificationItem(
                    id = "n3",
                    title = "Recharge Successful",
                    message = "Tk 200.00 added to your prepaid balance via bKash.",
                    timeText = "1d ago",
                    category = "Account",
                    isRead = true
                )
            )

            val demoVas = listOf(
                VasService(
                    id = "vas1",
                    title = "Welcome Tune",
                    description = "Play music for your callers while they wait for you to answer.",
                    priceText = "Tk 35 / month",
                    category = "Caller Tune",
                    isActive = true
                ),
                VasService(
                    id = "vas2",
                    title = "Missed Call Alert",
                    description = "Get instant SMS alerts for calls missed when unreachable.",
                    priceText = "Tk 15 / month",
                    category = "Utility",
                    isActive = true
                ),
                VasService(
                    id = "vas3",
                    title = "Cricket Live SMS Alert",
                    description = "Ball-by-ball score updates for international matches.",
                    priceText = "Tk 10 / week",
                    category = "Sports",
                    isActive = false
                ),
                VasService(
                    id = "vas4",
                    title = "Breaking News Digest",
                    description = "Daily top national and business headlines via SMS.",
                    priceText = "Tk 20 / month",
                    category = "News",
                    isActive = false
                )
            )

            val demoRewards = listOf(
                RewardOffer(
                    id = "r1",
                    title = "1 GB Bonus Internet",
                    description = "Valid for 3 days on all 4G/5G networks.",
                    pointsCost = 450,
                    benefitText = "+1 GB Data",
                    category = "Internet",
                    bonusDataMb = 1024.0
                ),
                RewardOffer(
                    id = "r2",
                    title = "50 Any-Net Minutes",
                    description = "Talk to any local operator for 7 days.",
                    pointsCost = 600,
                    benefitText = "+50 Mins",
                    category = "Voice",
                    bonusMinutes = 50
                ),
                RewardOffer(
                    id = "r3",
                    title = "Bioscope 7-Day Pass",
                    description = "Ad-free live TV, dramas, and movies on Bioscope.",
                    pointsCost = 800,
                    benefitText = "7 Days VIP",
                    category = "Entertainment"
                ),
                RewardOffer(
                    id = "r4",
                    title = "Coffee & Cafe Tk 150 Voucher",
                    description = "Platinum Star partner discount coupon at select cafes.",
                    pointsCost = 1200,
                    benefitText = "Tk 150 Off",
                    category = "Partner"
                )
            )

            val demoLifestyle = listOf(
                LifestyleItem(
                    id = "l1",
                    title = "Bioscope Live TV",
                    subtitle = "Watch 80+ live TV channels, dramas and movies on the go.",
                    category = "Streaming",
                    badgeText = "Popular",
                    priceText = "Tk 25 / week",
                    isSubscribed = true
                ),
                LifestyleItem(
                    id = "l2",
                    title = "Chorki Originals",
                    subtitle = "Stream exclusive Bangla series and cinema packs.",
                    category = "Streaming",
                    badgeText = "New",
                    priceText = "Tk 49 / month",
                    isSubscribed = false
                ),
                LifestyleItem(
                    id = "l3",
                    title = "GPAY Utility Bills",
                    subtitle = "Pay electricity, gas, water and internet bills instantly.",
                    category = "Payments",
                    badgeText = "0 Fee",
                    priceText = "Instant",
                    isSubscribed = false
                ),
                LifestyleItem(
                    id = "l4",
                    title = "CricLive Match Hub",
                    subtitle = "Live match scorecard, highlights and fantasy trivia.",
                    category = "Sports",
                    badgeText = "Live",
                    priceText = "Free",
                    isSubscribed = true
                ),
                LifestyleItem(
                    id = "l5",
                    title = "GP Tonic Health",
                    subtitle = "24/7 video doctor consultation and pharmacy discounts.",
                    category = "Health",
                    badgeText = "Care",
                    priceText = "Tk 30 / month",
                    isSubscribed = false
                ),
                LifestyleItem(
                    id = "l6",
                    title = "Islamic Life",
                    subtitle = "Prayer times, Qibla compass and daily verses.",
                    category = "Community",
                    badgeText = null,
                    priceText = "Free",
                    isSubscribed = false
                )
            )

            _uiState.update {
                it.copy(
                    isLoading = false,
                    quickActions = actions,
                    featuredPacks = packs,
                    allPacks = extendedPacks,
                    specialOffers = offers,
                    transactions = demoTransactions,
                    notifications = demoNotifications,
                    vasServices = demoVas,
                    rewardOffers = demoRewards,
                    lifestyleItems = demoLifestyle
                )
            }
        }
    }

    fun selectTab(tabIndex: Int) {
        _uiState.update { it.copy(selectedTab = tabIndex) }
    }

    fun selectOfferCategory(category: PackCategory?) {
        _uiState.update { it.copy(selectedOfferCategory = category, selectedTab = 1) }
    }

    fun updateUser(user: User) {
        _uiState.update { it.copy(user = user) }
    }

    fun updateProfileSetup(
        name: String,
        email: String,
        userType: String,
        avatarColorIndex: Int,
        autoPayEnabled: Boolean
    ): Result<String> {
        val cleanName = name.trim()
        val cleanEmail = email.trim()
        if (cleanName.length < 2) {
            return Result.failure(IllegalArgumentException("Please enter your full name (at least 2 characters)"))
        }
        if (cleanEmail.isNotEmpty() && (!cleanEmail.contains("@") || !cleanEmail.contains("."))) {
            return Result.failure(IllegalArgumentException("Please enter a valid email address"))
        }

        val completed = cleanName.isNotEmpty() && cleanEmail.isNotEmpty()
        val bonusPoints = if (completed && !_uiState.value.user.profileCompleted) 100 else 0

        _uiState.update { state ->
            state.copy(
                user = state.user.copy(
                    name = cleanName,
                    email = cleanEmail,
                    userType = userType,
                    avatarColorIndex = avatarColorIndex.coerceIn(0, 3),
                    autoPayEnabled = autoPayEnabled,
                    profileCompleted = completed,
                    gpPoints = state.user.gpPoints + bonusPoints
                )
            )
        }
        return if (bonusPoints > 0) {
            Result.success("Profile setup completed! +100 bonus GP Points added.")
        } else {
            Result.success("Profile settings updated successfully.")
        }
    }

    fun refreshBalance() {
        viewModelScope.launch {
            _uiState.update { it.copy(isLoading = true) }
            delay(500)
            _uiState.update { current ->
                current.copy(
                    isLoading = false,
                    balanceInfo = current.balanceInfo.copy(
                        mainBalanceBdt = current.balanceInfo.mainBalanceBdt + 50.0
                    )
                )
            }
        }
    }

    fun rechargeBalance(amountBdt: Double, targetNumber: String, method: String): Result<String> {
        val cleanPhone = targetNumber.filter { it.isDigit() }
        if (cleanPhone.length != 11 || !cleanPhone.startsWith("01")) {
            return Result.failure(IllegalArgumentException("Enter a valid 11-digit mobile number starting with 01"))
        }
        if (amountBdt < 10.0) {
            return Result.failure(IllegalArgumentException("Minimum recharge amount is Tk 10"))
        }

        val isSelf = cleanPhone == _uiState.value.user.phoneNumber
        val earnedPoints = (amountBdt / 10.0).toInt().coerceAtLeast(1)

        _uiState.update { current ->
            val newBalance = if (isSelf) {
                current.balanceInfo.mainBalanceBdt + amountBdt
            } else {
                current.balanceInfo.mainBalanceBdt
            }
            val newTx = TransactionItem(
                id = "tx_${System.currentTimeMillis()}",
                title = "$method Recharge",
                subtitle = if (isSelf) "Self Recharge - $cleanPhone" else "Recharge to $cleanPhone",
                amountBdt = amountBdt,
                dateText = "Just now",
                type = TransactionType.RECHARGE,
                status = "Success",
                recipientNumber = cleanPhone
            )
            val newNotif = NotificationItem(
                id = "n_${System.currentTimeMillis()}",
                title = "Recharge Successful",
                message = String.format(Locale.US, "Tk %.2f recharged to %s via %s.", amountBdt, cleanPhone, method),
                timeText = "Just now",
                category = "Account",
                isRead = false
            )
            current.copy(
                balanceInfo = current.balanceInfo.copy(mainBalanceBdt = newBalance),
                user = current.user.copy(gpPoints = current.user.gpPoints + earnedPoints),
                transactions = listOf(newTx) + current.transactions,
                notifications = listOf(newNotif) + current.notifications
            )
        }
        return Result.success(String.format(Locale.US, "Tk %.0f recharged to %s (+%d GP Points)", amountBdt, cleanPhone, earnedPoints))
    }

    fun purchasePack(packId: String): Result<String> {
        val current = _uiState.value
        val pack = current.allPacks.find { it.id == packId }
            ?: current.featuredPacks.find { it.id == packId }
            ?: return Result.failure(IllegalArgumentException("Pack not found"))

        if (current.balanceInfo.mainBalanceBdt < pack.priceBdt) {
            return Result.failure(IllegalArgumentException("Insufficient balance. Please recharge first."))
        }

        val addedDataMb = parseDataMb(pack.volumeText)
        val addedMinutes = parseMinutes(pack.volumeText)

        _uiState.update { state ->
            val updatedDataMb = state.balanceInfo.internetVolumeMb + addedDataMb
            val updatedTotalDataMb = maxOf(state.balanceInfo.totalInternetMb, updatedDataMb)
            val updatedMinutes = state.balanceInfo.minutesRemaining + addedMinutes
            val updatedTotalMinutes = maxOf(state.balanceInfo.totalMinutes, updatedMinutes)

            val newTx = TransactionItem(
                id = "tx_${System.currentTimeMillis()}",
                title = pack.title,
                subtitle = "${pack.validityText} Validity - Main Balance",
                amountBdt = pack.priceBdt,
                dateText = "Just now",
                type = TransactionType.PACK_PURCHASE,
                status = "Active"
            )

            state.copy(
                balanceInfo = state.balanceInfo.copy(
                    mainBalanceBdt = state.balanceInfo.mainBalanceBdt - pack.priceBdt,
                    internetVolumeMb = updatedDataMb,
                    totalInternetMb = updatedTotalDataMb,
                    minutesRemaining = updatedMinutes,
                    totalMinutes = updatedTotalMinutes
                ),
                user = state.user.copy(gpPoints = state.user.gpPoints + pack.gpPointsEarned),
                transactions = listOf(newTx) + state.transactions
            )
        }
        return Result.success("${pack.title} activated! (+${pack.gpPointsEarned} GP Points)")
    }

    fun sendGiftPack(packId: String, recipientNumber: String, giftNote: String): Result<String> {
        val cleanPhone = recipientNumber.filter { it.isDigit() }
        if (cleanPhone.length != 11 || !cleanPhone.startsWith("01")) {
            return Result.failure(IllegalArgumentException("Enter a valid 11-digit GP number starting with 01"))
        }
        val current = _uiState.value
        if (cleanPhone == current.user.phoneNumber) {
            return Result.failure(IllegalArgumentException("Cannot send a gift to your own number"))
        }
        val pack = current.allPacks.find { it.id == packId }
            ?: current.featuredPacks.find { it.id == packId }
            ?: return Result.failure(IllegalArgumentException("Selected gift pack not found"))

        if (current.balanceInfo.mainBalanceBdt < pack.priceBdt) {
            return Result.failure(IllegalArgumentException("Insufficient balance to send this gift"))
        }

        val noteText = giftNote.trim().ifEmpty { "Enjoy your MyGP gift!" }
        _uiState.update { state ->
            val newTx = TransactionItem(
                id = "tx_${System.currentTimeMillis()}",
                title = "Gift Sent: ${pack.title}",
                subtitle = "To $cleanPhone - \"$noteText\"",
                amountBdt = pack.priceBdt,
                dateText = "Just now",
                type = TransactionType.GIFT_SENT,
                status = "Delivered",
                recipientNumber = cleanPhone
            )
            val newNotif = NotificationItem(
                id = "n_${System.currentTimeMillis()}",
                title = "Gift Delivered",
                message = "Your gift (${pack.title}) was sent to $cleanPhone.",
                timeText = "Just now",
                category = "Gift",
                isRead = false
            )
            state.copy(
                balanceInfo = state.balanceInfo.copy(
                    mainBalanceBdt = state.balanceInfo.mainBalanceBdt - pack.priceBdt
                ),
                user = state.user.copy(gpPoints = state.user.gpPoints + pack.gpPointsEarned),
                transactions = listOf(newTx) + state.transactions,
                notifications = listOf(newNotif) + state.notifications
            )
        }
        return Result.success("Gift (${pack.title}) delivered to $cleanPhone!")
    }

    fun transferBalance(recipientNumber: String, amountBdt: Double): Result<String> {
        val cleanPhone = recipientNumber.filter { it.isDigit() }
        if (cleanPhone.length != 11 || !cleanPhone.startsWith("01")) {
            return Result.failure(IllegalArgumentException("Enter a valid 11-digit recipient number"))
        }
        val current = _uiState.value
        if (cleanPhone == current.user.phoneNumber) {
            return Result.failure(IllegalArgumentException("Cannot transfer balance to your own number"))
        }
        if (amountBdt < 10.0 || amountBdt > 500.0) {
            return Result.failure(IllegalArgumentException("Transfer limit is Tk 10 to Tk 500"))
        }
        if (current.balanceInfo.mainBalanceBdt < amountBdt) {
            return Result.failure(IllegalArgumentException("Insufficient balance for transfer"))
        }

        _uiState.update { state ->
            val newTx = TransactionItem(
                id = "tx_${System.currentTimeMillis()}",
                title = "Balance Share",
                subtitle = "Transferred to $cleanPhone",
                amountBdt = amountBdt,
                dateText = "Just now",
                type = TransactionType.BALANCE_TRANSFER,
                status = "Success",
                recipientNumber = cleanPhone
            )
            state.copy(
                balanceInfo = state.balanceInfo.copy(
                    mainBalanceBdt = state.balanceInfo.mainBalanceBdt - amountBdt
                ),
                transactions = listOf(newTx) + state.transactions
            )
        }
        return Result.success(String.format(Locale.US, "Tk %.0f shared with %s", amountBdt, cleanPhone))
    }

    fun purchaseFlexiplan(
        dataMb: Int,
        minutes: Int,
        sms: Int,
        validityDays: Int,
        priceBdt: Double,
        recipientNumber: String?
    ): Result<String> {
        val current = _uiState.value
        if (dataMb == 0 && minutes == 0 && sms == 0) {
            return Result.failure(IllegalArgumentException("Select at least one resource (Data, Minutes, or SMS)"))
        }
        val cleanRecipient = recipientNumber?.filter { it.isDigit() }?.takeIf { it.isNotEmpty() }
        if (cleanRecipient != null && (cleanRecipient.length != 11 || !cleanRecipient.startsWith("01"))) {
            return Result.failure(IllegalArgumentException("Enter a valid 11-digit gift number"))
        }
        if (current.balanceInfo.mainBalanceBdt < priceBdt) {
            return Result.failure(IllegalArgumentException("Insufficient balance for this Flexiplan"))
        }

        val earnedPoints = (priceBdt / 5.0).toInt().coerceAtLeast(5)
        val dataLabel = if (dataMb >= 1024) "${dataMb / 1024} GB" else "$dataMb MB"
        val summary = "$dataLabel + $minutes Mins + $sms SMS ($validityDays Days)"

        _uiState.update { state ->
            val isGift = cleanRecipient != null
            val newBalanceInfo = if (isGift) {
                state.balanceInfo.copy(
                    mainBalanceBdt = state.balanceInfo.mainBalanceBdt - priceBdt
                )
            } else {
                val updatedData = state.balanceInfo.internetVolumeMb + dataMb
                val updatedMins = state.balanceInfo.minutesRemaining + minutes
                val updatedSms = state.balanceInfo.smsRemaining + sms
                state.balanceInfo.copy(
                    mainBalanceBdt = state.balanceInfo.mainBalanceBdt - priceBdt,
                    internetVolumeMb = updatedData,
                    totalInternetMb = maxOf(state.balanceInfo.totalInternetMb, updatedData),
                    minutesRemaining = updatedMins,
                    totalMinutes = maxOf(state.balanceInfo.totalMinutes, updatedMins),
                    smsRemaining = updatedSms,
                    totalSms = maxOf(state.balanceInfo.totalSms, updatedSms)
                )
            }
            val newTx = TransactionItem(
                id = "tx_${System.currentTimeMillis()}",
                title = if (isGift) "Flexiplan Gift" else "Flexiplan Custom Bundle",
                subtitle = if (isGift) "To $cleanRecipient - $summary" else summary,
                amountBdt = priceBdt,
                dateText = "Just now",
                type = if (isGift) TransactionType.GIFT_SENT else TransactionType.FLEXIPLAN,
                status = if (isGift) "Delivered" else "Active",
                recipientNumber = cleanRecipient
            )
            state.copy(
                balanceInfo = newBalanceInfo,
                user = state.user.copy(gpPoints = state.user.gpPoints + earnedPoints),
                transactions = listOf(newTx) + state.transactions
            )
        }
        return if (cleanRecipient != null) {
            Result.success("Flexiplan gift sent to $cleanRecipient! (+$earnedPoints GP Points)")
        } else {
            Result.success("Flexiplan activated: $summary (+$earnedPoints GP Points)")
        }
    }

    fun redeemGpPoints(rewardId: String): Result<String> {
        val current = _uiState.value
        val reward = current.rewardOffers.find { it.id == rewardId }
            ?: return Result.failure(IllegalArgumentException("Reward not found"))
        if (current.user.gpPoints < reward.pointsCost) {
            return Result.failure(IllegalArgumentException("Not enough GP Points for this reward"))
        }

        _uiState.update { state ->
            val updatedData = state.balanceInfo.internetVolumeMb + reward.bonusDataMb
            val updatedMins = state.balanceInfo.minutesRemaining + reward.bonusMinutes
            val newTx = TransactionItem(
                id = "tx_${System.currentTimeMillis()}",
                title = "Points Redeemed: ${reward.title}",
                subtitle = "${reward.pointsCost} GP Points - ${reward.benefitText}",
                amountBdt = 0.0,
                dateText = "Just now",
                type = TransactionType.POINTS_REDEEM,
                status = "Claimed"
            )
            state.copy(
                user = state.user.copy(gpPoints = state.user.gpPoints - reward.pointsCost),
                balanceInfo = state.balanceInfo.copy(
                    internetVolumeMb = updatedData,
                    totalInternetMb = maxOf(state.balanceInfo.totalInternetMb, updatedData),
                    minutesRemaining = updatedMins,
                    totalMinutes = maxOf(state.balanceInfo.totalMinutes, updatedMins)
                ),
                transactions = listOf(newTx) + state.transactions
            )
        }
        return Result.success("Redeemed ${reward.title} (${reward.benefitText})!")
    }

    fun claimEmergencyBalance(amountBdt: Double): Result<String> {
        val current = _uiState.value
        if (current.balanceInfo.emergencyBalanceBdt >= 100.0) {
            return Result.failure(IllegalArgumentException("Emergency loan limit (Tk 100) reached. Please repay first."))
        }
        _uiState.update { state ->
            val newTx = TransactionItem(
                id = "tx_${System.currentTimeMillis()}",
                title = "Emergency Balance Loan",
                subtitle = "Added to main balance",
                amountBdt = amountBdt,
                dateText = "Just now",
                type = TransactionType.EMERGENCY_LOAN,
                status = "Credited"
            )
            state.copy(
                balanceInfo = state.balanceInfo.copy(
                    mainBalanceBdt = state.balanceInfo.mainBalanceBdt + amountBdt,
                    emergencyBalanceBdt = state.balanceInfo.emergencyBalanceBdt + amountBdt
                ),
                transactions = listOf(newTx) + state.transactions
            )
        }
        return Result.success(String.format(Locale.US, "Tk %.0f Emergency Balance added!", amountBdt))
    }

    fun repayEmergencyBalance(): Result<String> {
        val current = _uiState.value
        val due = current.balanceInfo.emergencyBalanceBdt
        if (due <= 0.0) {
            return Result.failure(IllegalArgumentException("No emergency balance due"))
        }
        if (current.balanceInfo.mainBalanceBdt < due) {
            return Result.failure(IllegalArgumentException("Insufficient main balance to repay Tk ${due.toInt()}"))
        }
        _uiState.update { state ->
            val newTx = TransactionItem(
                id = "tx_${System.currentTimeMillis()}",
                title = "Emergency Loan Repaid",
                subtitle = "Cleared from main balance",
                amountBdt = due,
                dateText = "Just now",
                type = TransactionType.EMERGENCY_LOAN,
                status = "Cleared"
            )
            state.copy(
                balanceInfo = state.balanceInfo.copy(
                    mainBalanceBdt = state.balanceInfo.mainBalanceBdt - due,
                    emergencyBalanceBdt = 0.0
                ),
                transactions = listOf(newTx) + state.transactions
            )
        }
        return Result.success(String.format(Locale.US, "Emergency due Tk %.0f cleared!", due))
    }

    fun toggleVasService(serviceId: String) {
        _uiState.update { state ->
            state.copy(
                vasServices = state.vasServices.map { vas ->
                    if (vas.id == serviceId) vas.copy(isActive = !vas.isActive) else vas
                }
            )
        }
    }

    fun toggleLifestyleSubscription(itemId: String) {
        _uiState.update { state ->
            state.copy(
                lifestyleItems = state.lifestyleItems.map { item ->
                    if (item.id == itemId) item.copy(isSubscribed = !item.isSubscribed) else item
                }
            )
        }
    }

    fun claimDailySpinBonus(): Result<String> {
        if (_uiState.value.dailySpinClaimed) {
            return Result.failure(IllegalArgumentException("Daily bonus already claimed today"))
        }
        _uiState.update { state ->
            val updatedData = state.balanceInfo.internetVolumeMb + 100.0
            state.copy(
                dailySpinClaimed = true,
                balanceInfo = state.balanceInfo.copy(
                    internetVolumeMb = updatedData,
                    totalInternetMb = maxOf(state.balanceInfo.totalInternetMb, updatedData)
                ),
                user = state.user.copy(gpPoints = state.user.gpPoints + 25)
            )
        }
        return Result.success("You won 100 MB Bonus Data + 25 GP Points!")
    }

    fun markNotificationRead(id: String) {
        _uiState.update { state ->
            state.copy(
                notifications = state.notifications.map { notif ->
                    if (notif.id == id) notif.copy(isRead = true) else notif
                }
            )
        }
    }

    fun markAllNotificationsRead() {
        _uiState.update { state ->
            state.copy(
                notifications = state.notifications.map { it.copy(isRead = true) }
            )
        }
    }

    fun addFnfNumber(number: String): Result<String> {
        val clean = number.filter { it.isDigit() }
        if (clean.length != 11 || !clean.startsWith("01")) {
            return Result.failure(IllegalArgumentException("Enter a valid 11-digit number"))
        }
        val current = _uiState.value
        if (current.fnfNumbers.contains(clean)) {
            return Result.failure(IllegalArgumentException("Number already in F&F list"))
        }
        if (current.fnfNumbers.size >= 5) {
            return Result.failure(IllegalArgumentException("Maximum 5 F&F numbers allowed"))
        }
        _uiState.update { it.copy(fnfNumbers = it.fnfNumbers + clean) }
        return Result.success("$clean added to F&F list")
    }

    fun removeFnfNumber(number: String) {
        _uiState.update { state ->
            state.copy(fnfNumbers = state.fnfNumbers.filterNot { it == number })
        }
    }

    private fun parseDataMb(volumeText: String): Double {
        val gbRegex = Regex("(\\d+(?:\\.\\d+)?)\\s*GB", RegexOption.IGNORE_CASE)
        val mbRegex = Regex("(\\d+(?:\\.\\d+)?)\\s*MB", RegexOption.IGNORE_CASE)
        gbRegex.find(volumeText)?.let {
            return (it.groupValues[1].toDoubleOrNull() ?: 0.0) * 1024.0
        }
        mbRegex.find(volumeText)?.let {
            return it.groupValues[1].toDoubleOrNull() ?: 0.0
        }
        return 0.0
    }

    private fun parseMinutes(volumeText: String): Int {
        val minRegex = Regex("(\\d+)\\s*Mins?", RegexOption.IGNORE_CASE)
        return minRegex.find(volumeText)?.groupValues?.get(1)?.toIntOrNull() ?: 0
    }
}
