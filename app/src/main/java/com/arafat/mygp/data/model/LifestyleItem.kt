package com.arafat.mygp.data.model

import kotlinx.serialization.Serializable

@Serializable
data class LifestyleItem(
    val id: String,
    val title: String,
    val subtitle: String,
    val category: String,
    val badgeText: String? = null,
    val priceText: String = "Free",
    val isSubscribed: Boolean = false
)
