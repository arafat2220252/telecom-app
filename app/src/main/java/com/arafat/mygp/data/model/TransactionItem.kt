package com.arafat.mygp.data.model

import kotlinx.serialization.Serializable

@Serializable
enum class TransactionType {
    RECHARGE,
    PACK_PURCHASE,
    GIFT_SENT,
    BALANCE_TRANSFER,
    POINTS_REDEEM,
    EMERGENCY_LOAN,
    FLEXIPLAN
}

@Serializable
data class TransactionItem(
    val id: String,
    val title: String,
    val subtitle: String,
    val amountBdt: Double,
    val dateText: String,
    val type: TransactionType,
    val status: String = "Success",
    val recipientNumber: String? = null
)
