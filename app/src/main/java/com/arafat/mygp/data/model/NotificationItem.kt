package com.arafat.mygp.data.model

import kotlinx.serialization.Serializable

@Serializable
data class NotificationItem(
    val id: String,
    val title: String,
    val message: String,
    val timeText: String,
    val category: String,
    val isRead: Boolean = false
)
