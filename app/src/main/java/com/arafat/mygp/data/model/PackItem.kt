package com.arafat.mygp.data.model

import kotlinx.serialization.Serializable

@Serializable
enum class PackCategory {
    INTERNET, MINUTE, BUNDLE, SPECIAL_OFFER
}

@Serializable
data class PackItem(
    val id: String,
    val title: String,
    val volumeText: String,
    val validityText: String,
    val priceBdt: Double,
    val originalPriceBdt: Double? = null,
    val category: PackCategory,
    val tagText: String? = null,
    val gpPointsEarned: Int = 10
)
