package com.arafat.mygp.ui.home

import com.arafat.mygp.data.model.TransactionType
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.test.StandardTestDispatcher
import kotlinx.coroutines.test.resetMain
import kotlinx.coroutines.test.runTest
import kotlinx.coroutines.test.setMain
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test

@OptIn(ExperimentalCoroutinesApi::class)
class HomeViewModelTest {

    private val testDispatcher = StandardTestDispatcher()
    private lateinit var viewModel: HomeViewModel

    @Before
    fun setUp() {
        Dispatchers.setMain(testDispatcher)
        viewModel = HomeViewModel()
    }

    @After
    fun tearDown() {
        Dispatchers.resetMain()
    }

    @Test
    fun testInitialUserAndBalanceState() {
        val state = viewModel.uiState.value
        assertEquals("Arafat Hossain", state.user.name)
        assertEquals("Platinum Star", state.user.starStatus)
        assertEquals(184.50, state.balanceInfo.mainBalanceBdt, 0.01)
        assertEquals("Valid till 28 Nov 2025", state.balanceInfo.mainBalanceExpiry)
        assertEquals(4608.0, state.balanceInfo.internetVolumeMb, 0.01)
        assertEquals(180, state.balanceInfo.minutesRemaining)
        assertEquals(450, state.balanceInfo.smsRemaining)
    }

    @Test
    fun testLoadHomeDataPopulatesQuickActionsAndPacks() = runTest {
        testDispatcher.scheduler.advanceUntilIdle()

        val state = viewModel.uiState.value
        assertFalse(state.isLoading)
        assertTrue(state.quickActions.isNotEmpty())
        assertTrue(state.featuredPacks.isNotEmpty())
        assertTrue(state.allPacks.size >= state.featuredPacks.size)
        assertTrue(state.specialOffers.isNotEmpty())
        assertTrue(state.transactions.isNotEmpty())
        assertTrue(state.vasServices.isNotEmpty())
        assertTrue(state.rewardOffers.isNotEmpty())
        assertTrue(state.lifestyleItems.isNotEmpty())

        val actionIds = state.quickActions.map { it.id }
        assertTrue(actionIds.contains("flexiplan"))
        assertTrue(actionIds.contains("internet"))
        assertTrue(actionIds.contains("history"))
        assertTrue(actionIds.contains("points"))
        assertTrue(actionIds.contains("emergency"))
        assertTrue(actionIds.contains("offers"))
    }

    @Test
    fun testSelectTabUpdatesTabState() {
        viewModel.selectTab(2)
        assertEquals(2, viewModel.uiState.value.selectedTab)

        viewModel.selectTab(4)
        assertEquals(4, viewModel.uiState.value.selectedTab)
    }

    @Test
    fun testRefreshBalanceIncreasesBalance() = runTest {
        testDispatcher.scheduler.advanceUntilIdle()
        val initialBalance = viewModel.uiState.value.balanceInfo.mainBalanceBdt

        viewModel.refreshBalance()
        testDispatcher.scheduler.advanceUntilIdle()

        val updatedBalance = viewModel.uiState.value.balanceInfo.mainBalanceBdt
        assertEquals(initialBalance + 50.0, updatedBalance, 0.01)
        assertFalse(viewModel.uiState.value.isLoading)
    }

    @Test
    fun testSendGiftPackDeductsBalanceAndAddsGiftTransaction() = runTest {
        testDispatcher.scheduler.advanceUntilIdle()
        val initialBalance = viewModel.uiState.value.balanceInfo.mainBalanceBdt
        val initialTxCount = viewModel.uiState.value.transactions.size

        val result = viewModel.sendGiftPack(
            packId = "p5",
            recipientNumber = "01711223344",
            giftNote = "Happy Birthday"
        )

        assertTrue(result.isSuccess)
        val state = viewModel.uiState.value
        assertEquals(initialBalance - 98.0, state.balanceInfo.mainBalanceBdt, 0.01)
        assertEquals(initialTxCount + 1, state.transactions.size)
        assertEquals(TransactionType.GIFT_SENT, state.transactions.first().type)
    }

    @Test
    fun testBalanceTransferValidatesAndUpdatesBalance() = runTest {
        testDispatcher.scheduler.advanceUntilIdle()
        val initialBalance = viewModel.uiState.value.balanceInfo.mainBalanceBdt

        val badResult = viewModel.transferBalance("1234", 50.0)
        assertTrue(badResult.isFailure)

        val okResult = viewModel.transferBalance("01711223344", 50.0)
        assertTrue(okResult.isSuccess)
        assertEquals(initialBalance - 50.0, viewModel.uiState.value.balanceInfo.mainBalanceBdt, 0.01)
    }

    @Test
    fun testRedeemGpPointsDeductsPointsAndAddsData() = runTest {
        testDispatcher.scheduler.advanceUntilIdle()
        val initialPoints = viewModel.uiState.value.user.gpPoints
        val initialDataMb = viewModel.uiState.value.balanceInfo.internetVolumeMb

        val result = viewModel.redeemGpPoints("r1")
        assertTrue(result.isSuccess)
        assertEquals(initialPoints - 450, viewModel.uiState.value.user.gpPoints)
        assertEquals(initialDataMb + 1024.0, viewModel.uiState.value.balanceInfo.internetVolumeMb, 0.01)
    }

    @Test
    fun testPurchaseFlexiplanForSelfAddsResources() = runTest {
        testDispatcher.scheduler.advanceUntilIdle()
        val initialData = viewModel.uiState.value.balanceInfo.internetVolumeMb
        val initialMins = viewModel.uiState.value.balanceInfo.minutesRemaining

        val result = viewModel.purchaseFlexiplan(
            dataMb = 1024,
            minutes = 50,
            sms = 50,
            validityDays = 7,
            priceBdt = 68.0,
            recipientNumber = null
        )

        assertTrue(result.isSuccess)
        assertEquals(initialData + 1024.0, viewModel.uiState.value.balanceInfo.internetVolumeMb, 0.01)
        assertEquals(initialMins + 50, viewModel.uiState.value.balanceInfo.minutesRemaining)
    }

    @Test
    fun testUpdateProfileSetupValidatesAndAwardsBonusPoints() = runTest {
        testDispatcher.scheduler.advanceUntilIdle()
        val initialPoints = viewModel.uiState.value.user.gpPoints

        val invalidEmailResult = viewModel.updateProfileSetup(
            name = "Arafat",
            email = "invalid-email",
            userType = "Prepaid",
            avatarColorIndex = 1,
            autoPayEnabled = true
        )
        assertTrue(invalidEmailResult.isFailure)

        val validResult = viewModel.updateProfileSetup(
            name = "Arafat Hossain",
            email = "arafat@mygp.com",
            userType = "Postpaid",
            avatarColorIndex = 2,
            autoPayEnabled = true
        )
        assertTrue(validResult.isSuccess)
        val updatedUser = viewModel.uiState.value.user
        assertEquals("arafat@mygp.com", updatedUser.email)
        assertEquals("Postpaid", updatedUser.userType)
        assertEquals(2, updatedUser.avatarColorIndex)
        assertTrue(updatedUser.autoPayEnabled)
        assertTrue(updatedUser.profileCompleted)
        assertEquals(initialPoints + 100, updatedUser.gpPoints)
    }
}
