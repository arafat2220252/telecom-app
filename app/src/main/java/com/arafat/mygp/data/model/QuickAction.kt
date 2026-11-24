package com.arafat.mygp.data.model

import kotlinx.serialization.Serializable

@Serializable
data class QuickAction(
    val id: String,
    val title: String,
    val iconName: String,
    val badgeText: String? = null
)
