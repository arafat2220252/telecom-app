package com.arafat.mygp.data.model

import kotlinx.serialization.Serializable

@Serializable
data class RewardOffer(
    val id: String,
    val title: String,
    val description: String,
    val pointsCost: Int,
    val benefitText: String,
    val category: String,
    val bonusDataMb: Double = 0.0,
    val bonusMinutes: Int = 0
)
