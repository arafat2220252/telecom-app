package com.arafat.mygp.ui.login

import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.test.StandardTestDispatcher
import kotlinx.coroutines.test.resetMain
import kotlinx.coroutines.test.runTest
import kotlinx.coroutines.test.setMain
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test

@OptIn(ExperimentalCoroutinesApi::class)
class LoginViewModelTest {

    private val testDispatcher = StandardTestDispatcher()
    private lateinit var viewModel: LoginViewModel

    @Before
    fun setUp() {
        Dispatchers.setMain(testDispatcher)
        viewModel = LoginViewModel()
    }

    @After
    fun tearDown() {
        Dispatchers.resetMain()
    }

    @Test
    fun `onPhoneNumberChanged sanitizes input to digits only up to 11 digits`() {
        viewModel.onPhoneNumberChanged("017-123-456789")
        assertEquals("01712345678", viewModel.uiState.value.phoneNumber)
    }

    @Test
    fun `onOtpCodeChanged sanitizes input to 4 digits`() {
        viewModel.onOtpCodeChanged("12345")
        assertEquals("1234", viewModel.uiState.value.otpCode)
    }

    @Test
    fun `sendOtp with valid number sets isOtpSent to true`() = runTest {
        viewModel.onPhoneNumberChanged("01712345678")
        viewModel.sendOtp()
        testDispatcher.scheduler.advanceUntilIdle()

        assertTrue(viewModel.uiState.value.isOtpSent)
        assertFalse(viewModel.uiState.value.isLoading)
    }

    @Test
    fun `sendOtp with short number sets error message`() = runTest {
        viewModel.onPhoneNumberChanged("017123")
        viewModel.sendOtp()

        assertFalse(viewModel.uiState.value.isOtpSent)
        assertNotNull(viewModel.uiState.value.errorMessage)
    }

    @Test
    fun `verifyOtp with valid 4-digit code logs user in`() = runTest {
        viewModel.onPhoneNumberChanged("01712345678")
        viewModel.sendOtp()
        testDispatcher.scheduler.advanceUntilIdle()

        viewModel.onOtpCodeChanged("1234")
        viewModel.verifyOtp()
        testDispatcher.scheduler.advanceUntilIdle()

        assertTrue(viewModel.uiState.value.isLoggedIn)
        assertNotNull(viewModel.uiState.value.user)
    }
}
