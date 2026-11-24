package com.arafat.mygp.data.model

import kotlinx.serialization.Serializable

@Serializable
data class BalanceInfo(
    val mainBalanceBdt: Double,
    val mainBalanceExpiry: String,
    val internetVolumeMb: Double,
    val internetVolumeFormatted: String,
    val internetExpiry: String,
    val minutesRemaining: Int,
    val minutesExpiry: String,
    val smsRemaining: Int,
    val smsExpiry: String,
    val emergencyBalanceBdt: Double = 0.0,
    val totalInternetMb: Double = 10240.0,
    val totalMinutes: Int = 300,
    val totalSms: Int = 500
)

