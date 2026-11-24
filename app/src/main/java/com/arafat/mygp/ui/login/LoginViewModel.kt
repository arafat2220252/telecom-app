package com.arafat.mygp.ui.login

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.arafat.mygp.data.model.User
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch

class LoginViewModel : ViewModel() {

    private val _uiState = MutableStateFlow(LoginUiState())
    val uiState: StateFlow<LoginUiState> = _uiState.asStateFlow()

    fun onPhoneNumberChanged(newNumber: String) {
        val sanitized = newNumber.filter { it.isDigit() }.take(11)
        _uiState.update { it.copy(phoneNumber = sanitized, errorMessage = null) }
    }

    fun onOtpCodeChanged(newOtp: String) {
        val sanitized = newOtp.filter { it.isDigit() }.take(4)
        _uiState.update { it.copy(otpCode = sanitized, errorMessage = null) }
    }

    fun sendOtp() {
        val phone = _uiState.value.phoneNumber
        if (phone.length < 11) {
            _uiState.update { it.copy(errorMessage = "Please enter a valid 11-digit mobile number") }
            return
        }

        viewModelScope.launch {
            _uiState.update { it.copy(isLoading = true, errorMessage = null) }
            delay(800)
            _uiState.update {
                it.copy(
                    isLoading = false,
                    isOtpSent = true
                )
            }
        }
    }

    fun verifyOtp() {
        val otp = _uiState.value.otpCode
        if (otp.length < 4) {
            _uiState.update { it.copy(errorMessage = "Please enter 4-digit OTP code") }
            return
        }

        viewModelScope.launch {
            _uiState.update { it.copy(isLoading = true, errorMessage = null) }
            delay(800)
            if (otp == "1234" || otp.length == 4) {
                val dummyUser = User(
                    phoneNumber = _uiState.value.phoneNumber,
                    name = "GP Customer",
                    userType = "Prepaid",
                    starStatus = "Platinum Star",
                    gpPoints = 1250
                )
                _uiState.update {
                    it.copy(
                        isLoading = false,
                        isLoggedIn = true,
                        user = dummyUser
                    )
                }
            } else {
                _uiState.update {
                    it.copy(
                        isLoading = false,
                        errorMessage = "Invalid OTP code. Try 1234"
                    )
                }
            }
        }
    }

    fun quickLogin(phoneNumber: String) {
        _uiState.update { it.copy(phoneNumber = phoneNumber) }
        sendOtp()
    }

    fun resetState() {
        _uiState.update { LoginUiState() }
    }

    fun logout() {
        _uiState.update { LoginUiState() }
    }
}
