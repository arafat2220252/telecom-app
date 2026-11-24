package com.arafat.mygp.data.model

import kotlinx.serialization.Serializable

@Serializable
data class User(
    val phoneNumber: String,
    val name: String,
    val userType: String = "Prepaid",
    val starStatus: String = "Platinum Star",
    val gpPoints: Int = 1250,
    val isEmergencyBalanceAvailable: Boolean = true
)
